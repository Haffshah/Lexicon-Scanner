import 'dart:convert';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:firebase_ai/firebase_ai.dart'; // Official new non-deprecated package
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart'; // Clean non-deprecated modern Contacts SDK
import 'package:http/http.dart' as http;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase (Required for the standard modern vertex AI SDK)
  // Ensure you register your Android/iOS app inside your Firebase Console config.
  try {
    await Firebase.initializeApp();
  } catch (e) {
    print('Error in Firebase Initialization $e');
  }

  final cameras = await availableCameras();
  runApp(MyApp(cameras: cameras));
}

class MyApp extends StatelessWidget {
  final List<CameraDescription> cameras;

  const MyApp({super.key, this.cameras = const []});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lexicon Pro Scanner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF050505),
        primaryColor: const Color(0xFFD4AF37),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD4AF37),
          surface: Color(0xFF0A0A0B),
        ),
      ),
      home: BusinessCardScannerScreen(cameras: cameras),
    );
  }
}

class BusinessCardScannerScreen extends StatefulWidget {
  final List<CameraDescription> cameras;

  const BusinessCardScannerScreen({super.key, required this.cameras});

  @override
  State<BusinessCardScannerScreen> createState() => _BusinessCardScannerScreenState();
}

class _BusinessCardScannerScreenState extends State<BusinessCardScannerScreen> {
  CameraController? _cameraController;
  bool _isProcessing = false;
  String _statusMessage = 'Align card inside frame & shoot';
  final bool _useSecureProxyBackend = true; // Recommend proxy method to safeguard Gemini Keys from binary leaks

  // Scanned results
  Map<String, dynamic>? _extractedContact;

  @override
  void initState() {
    super.initState();
    if (widget.cameras.isNotEmpty) {
      _cameraController = CameraController(
        widget.cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      _cameraController!.initialize().then((_) {
        if (!mounted) return;
        setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  /// Extracts structured details from the business card photo
  Future<void> _captureAndAnalyze() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized || _isProcessing) {
      return;
    }

    setState(() {
      _isProcessing = true;
      _statusMessage = 'Capturing frame...';
    });

    try {
      // Capture Photo
      final XFile photo = await _cameraController!.takePicture();
      final File file = File(photo.path);
      final bytes = await file.readAsBytes();

      setState(() {
        _statusMessage = 'Extracting fields with Gemini...';
      });

      String? responseText;

      if (_useSecureProxyBackend) {
        // METHOD A (Best Production Practice): Send image to our Express Backend Proxy API.
        // Prevents exposing your Gemini secret keys or Firebase Client options inside the phone app.
        final String base64Image = base64Encode(bytes);
        final response = await http.post(
          Uri.parse('https://YOUR_BACKEND_URL/api/scan-card'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'image': 'data:image/jpeg;base64,$base64Image', 'mimeType': 'image/jpeg'}),
        );

        if (response.statusCode == 200) {
          final resJson = json.decode(response.body);
          if (resJson['success'] == true && resJson['contact'] != null) {
            setState(() {
              _extractedContact = resJson['contact'];
              _isProcessing = false;
              _statusMessage = 'Extraction complete';
            });
            _showEditSaveDialog();
            return;
          }
        }
        throw Exception("Server Proxy returned code ${response.statusCode}: ${response.body}");
      } else {
        // METHOD B: Direct client integration via Firebase AI Logic (Gemini API)
        final model = FirebaseAI.googleAI().generativeModel(
          model: 'gemini-1.5-flash',
        );

        final content = [
          Content.multi([
            InlineDataPart('image/jpeg', bytes),
            const TextPart("You are an expert OCR and metadata extraction system. "
                "Analyze the physical business card shown in the image. "
                "Extract all available contact details and structure them into valid JSON: "
                "{\"name\": \"Full Name\", \"jobTitle\": \"Title\", \"company\": \"Company\", "
                "\"emails\": [\"email\"], \"phones\": [\"phone\"], \"websites\": [\"url\"], "
                "\"addresses\": [\"address\"], \"notes\": \"notes\"}"),
          ])
        ];

        final response = await model.generateContent(content);
        responseText = response.text;
      }

      if (responseText != null) {
        // Parse the JSON block cleanly between the first { and last }
        String cleanedJson = responseText;
        final int jsonStartIndex = cleanedJson.indexOf('{');
        final int jsonEndIndex = cleanedJson.lastIndexOf('}');
        if (jsonStartIndex != -1 && jsonEndIndex != -1) {
          cleanedJson = cleanedJson.substring(jsonStartIndex, jsonEndIndex + 1);
        }

        final Map<String, dynamic> parsedJson = json.decode(cleanedJson.trim());
        setState(() {
          _extractedContact = parsedJson;
          _isProcessing = false;
          _statusMessage = 'Extraction complete';
        });

        _showEditSaveDialog();
      } else {
        throw Exception("Empty response from Vertex AI engine");
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _statusMessage = 'Error: ${e.toString()}';
      });
    }
  }

  Future<void> _saveToPhoneContacts() async {
    if (_extractedContact == null) return;

    // Request permission using flutter_contacts API
    if (await FlutterContacts.requestPermission()) {
      try {
        final newContact = Contact();

        // Handle name
        String fullName = _extractedContact!['name'] ?? 'Scanned Contact';
        List<String> nameParts = fullName.split(' ');
        if (nameParts.length > 1) {
          newContact.name.first = nameParts.first;
          newContact.name.last = nameParts.sublist(1).join(' ');
        } else {
          newContact.name.first = fullName;
        }

        // Handle organization
        String company = _extractedContact!['company'] ?? '';
        String jobTitle = _extractedContact!['jobTitle'] ?? '';
        if (company.isNotEmpty || jobTitle.isNotEmpty) {
          newContact.organizations = [
            Organization()
              ..company = company
              ..title = jobTitle
          ];
        }

        // Handle phones
        if (_extractedContact!['phones'] != null) {
          newContact.phones = (_extractedContact!['phones'] as List).map((ph) {
            return Phone(ph.toString());
          }).toList();
        }

        // Handle emails
        if (_extractedContact!['emails'] != null) {
          newContact.emails = (_extractedContact!['emails'] as List).map((em) {
            return Email(em.toString());
          }).toList();
        }

        // Handle websites
        if (_extractedContact!['websites'] != null) {
          newContact.websites = (_extractedContact!['websites'] as List).map((web) {
            return Website(web.toString());
          }).toList();
        }

        // Handle addresses
        if (_extractedContact!['addresses'] != null) {
          newContact.addresses = (_extractedContact!['addresses'] as List).map((addr) {
            return Address(addr.toString());
          }).toList();
        }

        // Handle notes
        String notes = _extractedContact!['notes'] ?? 'Scanned via Lexicon Pro Scanner';
        newContact.notes = [Note(notes)];

        // Insert contact
        await newContact.insert();

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Successfully exported directly to iOS/Android Address Book!'),
          backgroundColor: Colors.green,
        ));
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed to save to device: ${e.toString()}')));
      }
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contacts permission denied.')));
    }
  }

  void _showEditSaveDialog() {
    if (_extractedContact == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0A0A0B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 24,
            left: 20,
            right: 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.psychology, color: Color(0xFFD4AF37)),
                    const SizedBox(width: 10),
                    const Text(
                      'Extracted Intelligence',
                      style: TextStyle(fontFamily: 'Georgia', fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    )
                  ],
                ),
                const Divider(color: Colors.white12),
                const SizedBox(height: 10),

                // Name Input
                TextFormField(
                  initialValue: _extractedContact!['name'],
                  onChanged: (val) => _extractedContact!['name'] = val,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    labelStyle: TextStyle(color: Color(0xFFD4AF37)),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                  ),
                ),
                const SizedBox(height: 15),

                // Job Title & Company
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        initialValue: _extractedContact!['jobTitle'],
                        onChanged: (val) => _extractedContact!['jobTitle'] = val,
                        decoration: const InputDecoration(labelText: 'Job Title'),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: TextFormField(
                        initialValue: _extractedContact!['company'],
                        onChanged: (val) => _extractedContact!['company'] = val,
                        decoration: const InputDecoration(labelText: 'Company'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),

                // First Email
                TextFormField(
                  initialValue:
                      (_extractedContact!['emails'] != null && (_extractedContact!['emails'] as List).isNotEmpty)
                          ? _extractedContact!['emails'][0]
                          : '',
                  onChanged: (val) {
                    if (_extractedContact!['emails'] == null) _extractedContact!['emails'] = [];
                    if ((_extractedContact!['emails'] as List).isEmpty) {
                      _extractedContact!['emails'].add(val);
                    } else {
                      _extractedContact!['emails'][0] = val;
                    }
                  },
                  decoration: const InputDecoration(labelText: 'Email Address'),
                ),
                const SizedBox(height: 15),

                // First Phone
                TextFormField(
                  initialValue:
                      (_extractedContact!['phones'] != null && (_extractedContact!['phones'] as List).isNotEmpty)
                          ? _extractedContact!['phones'][0]
                          : '',
                  onChanged: (val) {
                    if (_extractedContact!['phones'] == null) _extractedContact!['phones'] = [];
                    if ((_extractedContact!['phones'] as List).isEmpty) {
                      _extractedContact!['phones'].add(val);
                    } else {
                      _extractedContact!['phones'][0] = val;
                    }
                  },
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                ),
                const SizedBox(height: 30),

                // Export buttons
                ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.pop(context);
                    await _saveToPhoneContacts();
                  },
                  icon: const Icon(Icons.import_contacts_sharp, color: Colors.black),
                  label: const Text('Export to Native Contacts',
                      style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Save Internally'),
                ),
                const SizedBox(height: 25),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LEXICON PRO', style: TextStyle(letterSpacing: 4, fontWeight: FontWeight.w300)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_done, color: Color(0xFFD4AF37)),
            onPressed: () {},
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (_cameraController != null && _cameraController!.value.isInitialized)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CameraPreview(_cameraController!),
                    )
                  else
                    const Center(child: CircularProgressIndicator()),

                  // Scanning guideline box
                  Container(
                    width: 300,
                    height: 180,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFD4AF37), width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Status Box
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF0A0A0B),
            child: Column(
              children: [
                Text(
                  _statusMessage,
                  style: const TextStyle(fontSize: 14, color: Colors.white70, fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    FloatingActionButton(
                      onPressed: _isProcessing ? null : _captureAndAnalyze,
                      backgroundColor: const Color(0xFFD4AF37),
                      child: _isProcessing
                          ? const CircularProgressIndicator(color: Colors.black)
                          : const Icon(Icons.camera_alt, color: Colors.black),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
