import 'package:camera/camera.dart';
import 'package:contact_scanner/ui/contacts/contacts_list_screen.dart';
import 'package:contact_scanner/ui/home/scanner_tab.dart';
import 'package:contact_scanner/ui/utils/theme/app_colors.dart';
import 'package:contact_scanner/ui/utils/theme/app_sizes.dart';
import 'package:contact_scanner/ui/utils/widgets/common_appbar.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<CameraDescription> _cameras = [];
  bool _loadingCameras = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {}); // Rebuild to update AppBar actions / icons
    });
    _loadCameras();
  }

  Future<void> _loadCameras() async {
    try {
      final cameras = await availableCameras();
      if (mounted) {
        setState(() {
          _cameras = cameras;
          _loadingCameras = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadingCameras = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: CommonAppBar(
        title: _tabController.index == 0 ? 'LEXICON SCANNER' : 'SAVED DIRECTORY',
        actions: _tabController.index == 1
            ? [
                IconButton(
                  icon: const Icon(Icons.add_a_photo, color: AppColors.primary),
                  onPressed: () {
                    _tabController.animateTo(0);
                  },
                ),
              ]
            : null,
      ),
      body: _loadingCameras
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            )
          : TabBarView(
              controller: _tabController,
              physics: const NeverScrollableScrollPhysics(), // Prevent swipe to keep camera preview stable
              children: [
                ScannerTab(cameras: _cameras),
                ContactsListScreen(
                  onStartScanning: () {
                    _tabController.animateTo(0);
                  },
                ),
              ],
            ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        ),
        child: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(
              icon: Icon(Icons.camera_alt),
              text: 'Scan Card',
            ),
            Tab(
              icon: Icon(Icons.contacts),
              text: 'Contacts',
            ),
          ],
        ),
      ),
    );
  }
}
