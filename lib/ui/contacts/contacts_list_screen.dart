import 'package:contact_scanner/framework/controller/contacts/contacts_controller.dart';
import 'package:contact_scanner/framework/dependency_injection/inject.dart';
import 'package:contact_scanner/framework/repository/contacts/model/contact_model.dart';
import 'package:contact_scanner/ui/contacts/contact_detail_screen.dart';
import 'package:contact_scanner/ui/utils/theme/app_colors.dart';
import 'package:contact_scanner/ui/utils/theme/app_sizes.dart';
import 'package:contact_scanner/ui/utils/theme/app_text_styles.dart';
import 'package:contact_scanner/ui/utils/widgets/empty_state_widget.dart';
import 'package:flutter/material.dart';

class ContactsListScreen extends StatefulWidget {
  final VoidCallback onStartScanning;

  const ContactsListScreen({super.key, required this.onStartScanning});

  @override
  State<ContactsListScreen> createState() => _ContactsListScreenState();
}

class _ContactsListScreenState extends State<ContactsListScreen> {
  final ContactsController _contactsController = getIt<ContactsController>();
  final TextEditingController _searchFieldController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load contacts on screen entry
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _contactsController.loadContacts();
    });
  }

  @override
  void dispose() {
    _searchFieldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: ListenableBuilder(
        listenable: _contactsController,
        builder: (context, child) {
          final state = _contactsController.contactsState;

          if (state.isLoading && _contactsController.contacts.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            );
          }

          final list = _contactsController.filteredContacts;

          return Column(
            children: [
              // Search Header
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSizes.s20, AppSizes.s16, AppSizes.s20, AppSizes.s8),
                child: TextField(
                  controller: _searchFieldController,
                  onChanged: (val) => _contactsController.search(val),
                  style: AppTextStyles.bodyMedium,
                  decoration: InputDecoration(
                    hintText: 'Search contacts or companies...',
                    prefixIcon: const Icon(Icons.search, color: AppColors.primary, size: AppSizes.iconSM),
                    suffixIcon: _searchFieldController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: AppColors.textSecondary, size: AppSizes.iconSM),
                            onPressed: () {
                              _searchFieldController.clear();
                              _contactsController.clearSearch();
                            },
                          )
                        : null,
                  ),
                ),
              ),

              // Contact count label
              if (list.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.s24, vertical: AppSizes.s8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${list.length} CONTACTS FOUND',
                      style: AppTextStyles.overline.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ),

              // Contacts List
              Expanded(
                child: list.isEmpty
                    ? EmptyStateWidget(
                        title: _searchFieldController.text.isNotEmpty ? 'No Results Found' : 'No Contacts Saved',
                        description: _searchFieldController.text.isNotEmpty
                            ? "We couldn't find any contact matching '${_searchFieldController.text}'"
                            : 'Scan business cards to automatically build your directory.',
                        icon: _searchFieldController.text.isNotEmpty ? Icons.search_off : Icons.import_contacts,
                        actionText: _searchFieldController.text.isNotEmpty ? null : 'Start Scanning',
                        onActionPressed: _searchFieldController.text.isNotEmpty ? null : widget.onStartScanning,
                      )
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: AppSizes.s20, vertical: AppSizes.s8),
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const SizedBox(height: AppSizes.s12),
                        itemBuilder: (context, index) {
                          final contact = list[index];
                          return _buildContactCard(contact);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContactCard(ContactModel contact) {
    // Generate initials for avatar
    final String initials = contact.name.trim().split(' ').map((p) => p.isEmpty ? '' : p[0]).take(2).join().toUpperCase();

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.radiusLG),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ContactDetailScreen(contactId: contact.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16, vertical: AppSizes.s14),
          child: Row(
            children: [
              // Avatar
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.bgSurface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                ),
                alignment: Alignment.center,
                child: Text(
                  initials.isEmpty ? '?' : initials,
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: AppTextStyles.fwBold,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.s16),

              // Detail
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contact.name,
                      style: AppTextStyles.bodyLarge.copyWith(fontWeight: AppTextStyles.fwSemiBold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    if (contact.jobTitle != null || contact.company != null)
                      Text(
                        [contact.jobTitle, contact.company].where((s) => s != null && s.isNotEmpty).join(' @ '),
                        style: AppTextStyles.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),

              const SizedBox(width: AppSizes.s8),
              // Arrow
              const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
                size: AppSizes.iconMD,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
