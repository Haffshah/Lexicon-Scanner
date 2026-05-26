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
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 70,
          margin: const EdgeInsets.fromLTRB(AppSizes.s20, 0, AppSizes.s20, AppSizes.s16),
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(35),
            border: Border.all(color: AppColors.border, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(35),
            child: TabBar(
              controller: _tabController,
              indicatorColor: AppColors.transparent, // Remove line indicator
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
              tabs: const [
                Tab(
                  icon: Icon(Icons.camera_alt, size: 22),
                  text: 'Scan Card',
                ),
                Tab(
                  icon: Icon(Icons.import_contacts, size: 22),
                  text: 'Contacts',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
