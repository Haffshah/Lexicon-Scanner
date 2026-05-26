import 'package:contact_scanner/framework/controller/contacts/contacts_controller.dart';
import 'package:contact_scanner/framework/dependency_injection/inject.dart';
import 'package:contact_scanner/framework/repository/contacts/model/contact_model.dart';
import 'package:contact_scanner/ui/utils/theme/app_colors.dart';
import 'package:contact_scanner/ui/utils/theme/app_sizes.dart';
import 'package:contact_scanner/ui/utils/theme/app_text_styles.dart';
import 'package:contact_scanner/ui/utils/widgets/common_appbar.dart';
import 'package:contact_scanner/ui/utils/widgets/common_button.dart';
import 'package:contact_scanner/ui/utils/widgets/common_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_contacts/flutter_contacts.dart' as fc;
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../framework/utility/app_logger.dart';

class ContactDetailScreen extends StatefulWidget {
  final String contactId;

  const ContactDetailScreen({super.key, required this.contactId});

  @override
  State<ContactDetailScreen> createState() => _ContactDetailScreenState();
}

class _ContactDetailScreenState extends State<ContactDetailScreen> {
  final ContactsController _contactsController = getIt<ContactsController>();
  ContactModel? _contact;
  bool _isEditing = false;

  // Form keys and controllers
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _titleController;
  late TextEditingController _companyController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _websiteController;
  late TextEditingController _addressController;
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _loadContactData();
  }

  void _loadContactData() {
    final list = _contactsController.contacts;
    try {
      _contact = list.firstWhere((c) => c.id == widget.contactId);
    } catch (_) {
      _contact = null;
    }

    if (_contact != null) {
      _nameController = TextEditingController(text: _contact!.name);
      _titleController = TextEditingController(text: _contact!.jobTitle ?? '');
      _companyController = TextEditingController(text: _contact!.company ?? '');
      _emailController = TextEditingController(
        text: _contact!.emails.isNotEmpty ? _contact!.emails.first : '',
      );
      _phoneController = TextEditingController(
        text: _contact!.phones.isNotEmpty ? _contact!.phones.first : '',
      );
      _websiteController = TextEditingController(
        text: _contact!.websites.isNotEmpty ? _contact!.websites.first : '',
      );
      _addressController = TextEditingController(
        text: _contact!.addresses.isNotEmpty ? _contact!.addresses.first : '',
      );
      _notesController = TextEditingController(text: _contact!.notes ?? '');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _titleController.dispose();
    _companyController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _websiteController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _exportToNative() async {
    if (_contact == null) return;

    if (await fc.FlutterContacts.requestPermission()) {
      try {
        final fcContact = fc.Contact();

        // Split name
        final nameParts = _contact!.name.split(' ');
        if (nameParts.length > 1) {
          fcContact.name.first = nameParts.first;
          fcContact.name.last = nameParts.sublist(1).join(' ');
        } else {
          fcContact.name.first = _contact!.name;
        }

        // Job Title & Company
        if (_contact!.company != null || _contact!.jobTitle != null) {
          fcContact.organizations = [
            fc.Organization()
              ..company = _contact!.company ?? ''
              ..title = _contact!.jobTitle ?? ''
          ];
        }

        // Emails
        fcContact.emails = _contact!.emails.map((e) => fc.Email(e)).toList();

        // Phones
        fcContact.phones = _contact!.phones.map((p) => fc.Phone(p)).toList();

        // Websites & Addresses
        fcContact.websites = _contact!.websites.map((w) => fc.Website(w)).toList();
        fcContact.addresses = _contact!.addresses.map((a) => fc.Address(a)).toList();

        // Notes
        if (_contact!.notes != null) {
          fcContact.notes = [fc.Note(_contact!.notes!)];
        }

        fc.Account? targetAccount;
        try {
          final existingContacts = await fc.FlutterContacts.getContacts(withAccounts: true);
          for (final c in existingContacts) {
            if (c.accounts.isNotEmpty) {
              final cloudAcc = c.accounts.firstWhere(
                (acc) => acc.type.toLowerCase().contains('google') ||
                         acc.type.toLowerCase().contains('samsung') ||
                         acc.type.toLowerCase().contains('cloud') ||
                         acc.type.toLowerCase().contains('apple'),
                orElse: () => c.accounts.first,
              );
              targetAccount = cloudAcc;
              break;
            }
          }
        } catch (e) {
          AppLogger.w('Failed to query device accounts: $e');
        }

        bool saved = false;
        if (targetAccount != null) {
          fcContact.accounts = [targetAccount];
          await fcContact.insert();
          saved = true;
        } else {
          final inserted = await fc.FlutterContacts.openExternalInsert(fcContact);
          if (inserted != null) {
            saved = true;
          }
        }

        if (saved) {
          final updated = _contact!.copyWith(
            exportedToDevice: true,
            nativeContactId: fcContact.id.isNotEmpty ? fcContact.id : null,
          );
          await _contactsController.saveContact(updated);
          if (mounted) {
            setState(() {
              _contact = updated;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Successfully exported directly to Native Contacts!'),
                backgroundColor: AppColors.success,
              ),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Export to Native Contacts cancelled.'),
                backgroundColor: AppColors.warning,
              ),
            );
          }
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save to device: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Contacts permission denied.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _shareContact() {
    if (_contact == null) return;
    final vcard = 'BEGIN:VCARD\n'
        'VERSION:3.0\n'
        'FN:${_contact!.name}\n'
        'ORG:${_contact!.company ?? ''}\n'
        'TITLE:${_contact!.jobTitle ?? ''}\n'
        'TEL:${_contact!.phones.isNotEmpty ? _contact!.phones.first : ''}\n'
        'EMAIL:${_contact!.emails.isNotEmpty ? _contact!.emails.first : ''}\n'
        'NOTE:${_contact!.notes ?? ''}\n'
        'END:VCARD';
    Share.share(vcard, subject: 'Contact Info - ${_contact!.name}');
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

  void _copyToClipboard(String text, String fieldName) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$fieldName copied to clipboard'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
      if (!_isEditing) {
        _loadContactData(); // Reset form field values if editing cancelled
      }
    });
  }

  Future<void> _saveChanges() async {
    if (_contact == null || !_formKey.currentState!.validate()) return;

    if (!await fc.FlutterContacts.requestPermission()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Contacts permission is required to save and sync changes to your device.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final updated = _contact!.copyWith(
      name: _nameController.text,
      jobTitle: _titleController.text,
      company: _companyController.text,
      emails: [_emailController.text].where((e) => e.isNotEmpty).toList(),
      phones: [_phoneController.text].where((p) => p.isNotEmpty).toList(),
      websites: [_websiteController.text].where((w) => w.isNotEmpty).toList(),
      addresses: [_addressController.text].where((a) => a.isNotEmpty).toList(),
      notes: _notesController.text,
    );

    final success = await _contactsController.saveContact(updated);
    if (success) {
      setState(() {
        _contact = updated;
        _isEditing = false;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Contact updated successfully'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _deleteContact() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgSurface,
        title: const Text('Delete Contact'),
        content: const Text('Are you sure you want to permanently delete this contact?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _contactsController.deleteContact(widget.contactId);
      if (!mounted) return;
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_contact == null) {
      return const Scaffold(
        backgroundColor: AppColors.bgDark,
        appBar: CommonAppBar(title: 'Contact Details'),
        body: Center(child: Text('Contact not found.')),
      );
    }

    final initials = _contact!.name.trim().split(' ').map((p) => p.isEmpty ? '' : p[0]).take(2).join().toUpperCase();

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: CommonAppBar(
        title: _isEditing ? 'Edit Contact' : 'Details',
        actions: [
          if (!_isEditing) ...[
            IconButton(
              icon: const Icon(Icons.edit, color: AppColors.primary),
              onPressed: _toggleEdit,
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: AppColors.error),
              onPressed: _deleteContact,
            ),
          ] else ...[
            IconButton(
              icon: const Icon(Icons.close, color: AppColors.textSecondary),
              onPressed: _toggleEdit,
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.s20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Section
              if (!_isEditing) ...[
                Center(
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary.withAlpha(77), width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withAlpha(13),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initials.isEmpty ? '?' : initials,
                      style: AppTextStyles.displaySmall.copyWith(
                        color: AppColors.primary,
                        fontWeight: AppTextStyles.fwBold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.s20),
                Center(
                  child: Text(
                    _contact!.name,
                    style: AppTextStyles.headlineLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
                if (_contact!.jobTitle != null && _contact!.jobTitle!.isNotEmpty ||
                    _contact!.company != null && _contact!.company!.isNotEmpty) ...[
                  const SizedBox(height: AppSizes.s4),
                  Center(
                    child: Text(
                      [
                        _contact!.jobTitle,
                        _contact!.company,
                      ].where((s) => s != null && s.isNotEmpty).join(' @ '),
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                const SizedBox(height: AppSizes.s32),

                // Actions Section
                if (_phoneController.text.isNotEmpty) ...[
                  CommonButton(
                    text: 'Call ${_phoneController.text}',
                    icon: Icons.phone,
                    onPressed: () => _makeCall(_phoneController.text),
                  ),
                  const SizedBox(height: AppSizes.s12),
                ],
                CommonButton(
                  text: 'Share Contact',
                  icon: Icons.share,
                  isOutlined: true,
                  onPressed: _shareContact,
                ),
                const SizedBox(height: AppSizes.s12),
                CommonButton(
                  text: _contact!.exportedToDevice ? 'Resync to Phone Contacts' : 'Export to Phone Contacts',
                  icon: Icons.contact_phone,
                  isOutlined: true,
                  onPressed: _exportToNative,
                ),
                const SizedBox(height: AppSizes.s32),

                // Fields detail
                _buildDetailTile(Icons.phone, 'Phone Number', _phoneController.text),
                _buildDetailTile(Icons.email, 'Email Address', _emailController.text),
                _buildDetailTile(Icons.language, 'Website', _websiteController.text),
                _buildDetailTile(Icons.location_on, 'Address', _addressController.text),
                _buildDetailTile(Icons.notes, 'Notes', _notesController.text),
              ] else ...[
                // Edit fields
                CommonFormField(
                  label: 'Full Name',
                  controller: _nameController,
                  validator: (v) => v == null || v.trim().isEmpty ? 'Name is required' : null,
                  prefixIcon: Icons.person,
                ),
                const SizedBox(height: AppSizes.s16),
                CommonFormField(
                  label: 'Job Title',
                  controller: _titleController,
                  prefixIcon: Icons.work,
                ),
                const SizedBox(height: AppSizes.s16),
                CommonFormField(
                  label: 'Company',
                  controller: _companyController,
                  prefixIcon: Icons.business,
                ),
                const SizedBox(height: AppSizes.s16),
                CommonFormField(
                  label: 'Phone Number',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.phone,
                ),
                const SizedBox(height: AppSizes.s16),
                CommonFormField(
                  label: 'Email Address',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email,
                ),
                const SizedBox(height: AppSizes.s16),
                CommonFormField(
                  label: 'Website',
                  controller: _websiteController,
                  keyboardType: TextInputType.url,
                  prefixIcon: Icons.language,
                ),
                const SizedBox(height: AppSizes.s16),
                CommonFormField(
                  label: 'Address',
                  controller: _addressController,
                  prefixIcon: Icons.location_on,
                ),
                const SizedBox(height: AppSizes.s16),
                CommonFormField(
                  label: 'Notes',
                  controller: _notesController,
                  prefixIcon: Icons.notes,
                ),
                const SizedBox(height: AppSizes.s32),

                CommonButton(
                  text: 'Save Changes',
                  onPressed: _saveChanges,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailTile(IconData icon, String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.s20),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.radiusMD),
        onTap: () => _copyToClipboard(value, label),
        child: Ink(
          padding: const EdgeInsets.all(AppSizes.s16),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(AppSizes.radiusMD),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(icon, size: AppSizes.iconMD, color: AppColors.primary),
              const SizedBox(width: AppSizes.s16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label.toUpperCase(),
                      style: AppTextStyles.overline.copyWith(color: AppColors.textDisabled),
                    ),
                    const SizedBox(height: AppSizes.s4),
                    Text(
                      value,
                      style: AppTextStyles.bodyMedium,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.copy,
                size: AppSizes.iconXS,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
