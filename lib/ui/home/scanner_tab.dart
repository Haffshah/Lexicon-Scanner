import 'dart:io';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:contact_scanner/framework/controller/contacts/contacts_controller.dart';
import 'package:contact_scanner/framework/controller/scanner/scanner_controller.dart';
import 'package:contact_scanner/framework/dependency_injection/inject.dart';
import 'package:contact_scanner/framework/repository/contacts/model/contact_model.dart';
import 'package:contact_scanner/framework/utility/app_logger.dart';
import 'package:contact_scanner/ui/utils/theme/app_colors.dart';
import 'package:contact_scanner/ui/utils/theme/app_sizes.dart';
import 'package:contact_scanner/ui/utils/theme/app_text_styles.dart';
import 'package:contact_scanner/ui/utils/widgets/common_button.dart';
import 'package:contact_scanner/ui/utils/widgets/common_form_field.dart';
import 'package:contact_scanner/ui/utils/widgets/dialog_progressbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart' as fc;
import 'package:permission_handler/permission_handler.dart';

class ScannerTab extends StatefulWidget {
  final List<CameraDescription> cameras;

  const ScannerTab({super.key, required this.cameras});

  @override
  State<ScannerTab> createState() => _ScannerTabState();
}

class _ScannerTabState extends State<ScannerTab> with SingleTickerProviderStateMixin {
  final ScannerController _scannerController = getIt<ScannerController>();
  final ContactsController _contactsController = getIt<ContactsController>();
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  late AnimationController _laserController;

  @override
  void initState() {
    super.initState();
    _requestCameraPermission();
    _scannerController.addListener(_onScannerStateChanged);
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _laserController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _scannerController.removeListener(_onScannerStateChanged);
    _cameraController?.dispose();
    _laserController.dispose();
    super.dispose();
  }

  Future<void> _requestCameraPermission() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      _initCamera();
    } else {
      AppLogger.w('Camera permission denied.');
    }
  }

  void _initCamera() {
    if (widget.cameras.isNotEmpty) {
      _cameraController = CameraController(
        widget.cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );

      _cameraController!.initialize().then((_) {
        if (!mounted) return;
        setState(() {
          _isCameraInitialized = true;
        });
      }).catchError((e) {
        AppLogger.e('Failed to initialize camera', error: e);
      });
    }
  }

  void _onScannerStateChanged() {
    if (_scannerController.scanState.isLoading) {
      DialogProgressBar.show(context, _scannerController.statusMessage);
    } else {
      // Dismiss progress bar if it's currently open
      if (ModalRoute.of(context)?.isCurrent == false) {
        DialogProgressBar.dismiss(context);
      }

      if (_scannerController.scanState.isSuccess && _scannerController.scanState.data != null) {
        final extracted = _scannerController.scanState.data!;
        _showEditSaveBottomSheet(extracted.toJson());
      } else if (_scannerController.scanState.isError) {
        // Suppress showing error on screen
        AppLogger.w('Card analysis failed: ${_scannerController.scanState.errorMessage}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_scannerController.scanState.errorMessage ?? 'Card analysis failed.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _captureAndAnalyze() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized || _scannerController.isProcessing) {
      return;
    }

    try {
      final XFile photo = await _cameraController!.takePicture();
      final File file = File(photo.path);
      final bytes = await file.readAsBytes();

      await _scannerController.analyzeBusinessCard(bytes);
    } catch (e) {
      AppLogger.e('Failed to capture frame', error: e);
    }
  }

  Future<void> _pickFromGallery() async {
    if (_scannerController.isProcessing) return;

    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      
      if (image != null) {
        final bytes = await image.readAsBytes();
        await _scannerController.analyzeBusinessCard(bytes);
      }
    } catch (e) {
      AppLogger.e('Failed to pick image from gallery', error: e);
    }
  }

  Future<void> _makeCall(String phoneNumber) async {
    if (phoneNumber.isEmpty) return;
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        AppLogger.e('Could not launch calling app for: $phoneNumber');
      }
    } catch (e) {
      AppLogger.e('Error launching call', error: e);
    }
  }

  void _showEditSaveBottomSheet(Map<String, dynamic> contactJson) {
    // Local copy of scanned contact to edit
    final Map<String, dynamic> editableContact = Map.from(contactJson);

    // Initialize temporary fields
    final String name = editableContact['name'] ?? '';
    final String jobTitle = editableContact['jobTitle'] ?? '';
    final String company = editableContact['company'] ?? '';
    final String email = (editableContact['emails'] != null && (editableContact['emails'] as List).isNotEmpty)
        ? editableContact['emails'].first
        : '';
    final String phone = (editableContact['phones'] != null && (editableContact['phones'] as List).isNotEmpty)
        ? editableContact['phones'].first
        : '';
    final String website = (editableContact['websites'] != null && (editableContact['websites'] as List).isNotEmpty)
        ? editableContact['websites'].first
        : '';
    final String address = (editableContact['addresses'] != null && (editableContact['addresses'] as List).isNotEmpty)
        ? editableContact['addresses'].first
        : '';
    final String notes = editableContact['notes'] ?? '';

    final nameController = TextEditingController(text: name);
    final titleController = TextEditingController(text: jobTitle);
    final companyController = TextEditingController(text: company);
    final emailController = TextEditingController(text: email);
    final phoneController = TextEditingController(text: phone);
    final websiteController = TextEditingController(text: website);
    final addressController = TextEditingController(text: address);
    final notesController = TextEditingController(text: notes);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusXL)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            top: AppSizes.s24,
            left: AppSizes.s20,
            right: AppSizes.s20,
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.psychology, color: AppColors.primary, size: AppSizes.iconMD),
                    const SizedBox(width: AppSizes.s10),
                    Text(
                      'Extracted Intelligence',
                      style: AppTextStyles.headlineSmall.copyWith(fontWeight: AppTextStyles.fwBold),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textSecondary),
                      onPressed: () => Navigator.pop(ctx),
                    )
                  ],
                ),
                const Divider(),
                const SizedBox(height: AppSizes.s16),

                CommonFormField(
                  label: 'Full Name',
                  controller: nameController,
                  prefixIcon: Icons.person,
                ),
                const SizedBox(height: AppSizes.s16),
                Row(
                  children: [
                    Expanded(
                      child: CommonFormField(
                        label: 'Job Title',
                        controller: titleController,
                      ),
                    ),
                    const SizedBox(width: AppSizes.s16),
                    Expanded(
                      child: CommonFormField(
                        label: 'Company',
                        controller: companyController,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.s16),
                CommonFormField(
                  label: 'Email Address',
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email,
                ),
                const SizedBox(height: AppSizes.s16),
                CommonFormField(
                  label: 'Phone Number',
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.phone,
                ),
                const SizedBox(height: AppSizes.s16),
                CommonFormField(
                  label: 'Website',
                  controller: websiteController,
                  keyboardType: TextInputType.url,
                  prefixIcon: Icons.language,
                ),
                const SizedBox(height: AppSizes.s16),
                CommonFormField(
                  label: 'Address',
                  controller: addressController,
                  prefixIcon: Icons.location_on,
                ),
                const SizedBox(height: AppSizes.s16),
                CommonFormField(
                  label: 'Notes / Extraction Metadata',
                  controller: notesController,
                  prefixIcon: Icons.notes,
                ),
                const SizedBox(height: AppSizes.s20),

                // Call Option (Only if phone number is available)
                ListenableBuilder(
                  listenable: phoneController,
                  builder: (context, _) {
                    if (phoneController.text.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CommonButton(
                          text: 'Call ${phoneController.text}',
                          icon: Icons.phone,
                          onPressed: () => _makeCall(phoneController.text),
                        ),
                        const SizedBox(height: AppSizes.s12),
                      ],
                    );
                  },
                ),

                // Save options
                CommonButton(
                  text: 'Save Contact',
                  icon: Icons.save,
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await _saveContact(
                      nameController.text,
                      titleController.text,
                      companyController.text,
                      emailController.text,
                      phoneController.text,
                      websiteController.text,
                      addressController.text,
                      notesController.text,
                    );
                  },
                ),
                const SizedBox(height: AppSizes.s24),
              ],
            ),
          ),
        );
      },
    ).then((_) {
      // Clear scanner result when bottom sheet closes
      _scannerController.resetScan();
    });
  }

  Future<void> _saveContact(
    String name,
    String title,
    String company,
    String email,
    String phone,
    String website,
    String address,
    String notes,
  ) async {
    // Explicitly request native contact permission before proceeding to save/sync
    if (!await fc.FlutterContacts.requestPermission()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Contacts permission is required to save and sync to your device.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final contact = ContactModel.create(
      name: name,
      jobTitle: title,
      company: company,
      emails: email.isNotEmpty ? [email] : [],
      phones: phone.isNotEmpty ? [phone] : [],
      websites: website.isNotEmpty ? [website] : [],
      addresses: address.isNotEmpty ? [address] : [],
      notes: notes,
    );

    final saved = await _contactsController.saveContact(contact);

    if (saved) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Contact saved and synced successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Column(
        children: [
          // Camera Preview Window
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.s20),
                child: AspectRatio(
                  aspectRatio: AppSizes.scanFrameWidth / AppSizes.scanFrameHeight,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppSizes.radiusLG),
                    child: Container(
                      color: AppColors.bgCard,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (_isCameraInitialized && _cameraController != null)
                            SizedBox.expand(
                              child: FittedBox(
                                fit: BoxFit.cover,
                                child: SizedBox(
                                  width: 100,
                                  height: 100 * _cameraController!.value.aspectRatio,
                                  child: CameraPreview(_cameraController!),
                                ),
                              ),
                            )
                          else
                            const Center(
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                              ),
                            ),

                          // Glowing Frame Border directly on the preview window
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.primary, width: 2),
                              borderRadius: BorderRadius.circular(AppSizes.radiusLG),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.12),
                                  blurRadius: 15,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),

                          // Scanning laser line moving across the entire preview
                          LayoutBuilder(
                            builder: (context, constraints) {
                              return AnimatedBuilder(
                                animation: _laserController,
                                builder: (context, child) {
                                  final double topOffset = (constraints.maxHeight - 4) * _laserController.value;
                                  return Positioned(
                                    top: topOffset,
                                    left: 6,
                                    right: 6,
                                    child: Container(
                                      height: 3,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.primary.withOpacity(0.85),
                                            blurRadius: 10,
                                            spreadRadius: 1.5,
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Status & Capture Control Panel
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.s24, vertical: AppSizes.s20),
            decoration: const BoxDecoration(
              color: AppColors.bgSurface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusLG)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _scannerController.statusMessage,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontStyle: FontStyle.italic,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSizes.s20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Pick from Gallery Button
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.photo_library,
                          color: AppColors.primary,
                          size: AppSizes.iconMD,
                        ),
                        onPressed: _pickFromGallery,
                        tooltip: 'Pick from Gallery',
                      ),
                    ),
                    const SizedBox(width: AppSizes.s24),
                    // Capture Button
                    GestureDetector(
                      onTap: _captureAndAnalyze,
                      child: Container(
                        width: AppSizes.fabSize,
                        height: AppSizes.fabSize,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary,
                              blurRadius: 15,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.camera_alt,
                          color: AppColors.black,
                          size: AppSizes.iconLG,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.s24),
                    // Balanced placeholder space to keep the Capture button centered
                    const SizedBox(width: 48),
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
