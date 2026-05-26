import 'dart:convert';
import 'package:contact_scanner/framework/repository/contacts/contacts_repository.dart';
import 'package:contact_scanner/framework/repository/contacts/model/contact_model.dart';
import 'package:contact_scanner/framework/utility/api_result.dart';
import 'package:contact_scanner/framework/utility/app_logger.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ContactsRepositoryImpl implements ContactsRepository {
  static const String _keyLocalContacts = 'local_contacts_list';
  final SharedPreferences _prefs;

  ContactsRepositoryImpl({required SharedPreferences prefs}) : _prefs = prefs;

  @override
  Future<ApiResult<List<ContactModel>>> getAllContacts() async {
    try {
      final List<String> list = _prefs.getStringList(_keyLocalContacts) ?? [];
      final contacts = list.map((item) {
        return ContactModel.fromJson(json.decode(item) as Map<String, dynamic>);
      }).toList();

      // Sort by date added desc
      contacts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return ApiResult.success(contacts);
    } catch (e, stackTrace) {
      AppLogger.e('Failed to load contacts from prefs', error: e, stackTrace: stackTrace);
      return ApiResult.failure('Failed to load contacts: $e');
    }
  }

  @override
  Future<ApiResult<ContactModel?>> getContactById(String id) async {
    try {
      final result = await getAllContacts();
      return result.when(
        success: (contacts) {
          final contact = contacts.firstWhere((c) => c.id == id);
          return ApiResult.success(contact);
        },
        failure: (msg, code) => ApiResult.failure(msg, statusCode: code),
      );
    } catch (e) {
      return const ApiResult.success(null);
    }
  }

  @override
  Future<ApiResult<bool>> saveContact(ContactModel contact) async {
    try {
      // Sync create or update to native device contacts
      final String? nativeId = await _syncToNativeDevice(contact);
      final updatedContact = contact.copyWith(
        exportedToDevice: nativeId != null,
        nativeContactId: nativeId,
      );

      final result = await getAllContacts();
      return await result.when(
        success: (contacts) async {
          // If the contact already exists, replace it, otherwise add it.
          final index = contacts.indexWhere((c) => c.id == updatedContact.id);
          if (index != -1) {
            contacts[index] = updatedContact;
          } else {
            contacts.add(updatedContact);
          }
          final list = contacts.map((c) => json.encode(c.toJson())).toList();
          final ok = await _prefs.setStringList(_keyLocalContacts, list);
          return ApiResult.success(ok);
        },
        failure: (msg, code) => ApiResult.failure(msg, statusCode: code),
      );
    } catch (e, stackTrace) {
      AppLogger.e('Failed to save contact', error: e, stackTrace: stackTrace);
      return ApiResult.failure(e.toString());
    }
  }

  @override
  Future<ApiResult<bool>> updateContact(ContactModel contact) async {
    try {
      // Sync update to native device contacts
      final String? nativeId = await _syncToNativeDevice(contact);
      final updatedContact = contact.copyWith(
        exportedToDevice: nativeId != null,
        nativeContactId: nativeId,
      );

      final result = await getAllContacts();
      return await result.when(
        success: (contacts) async {
          final index = contacts.indexWhere((c) => c.id == updatedContact.id);
          if (index != -1) {
            contacts[index] = updatedContact;
            final list = contacts.map((c) => json.encode(c.toJson())).toList();
            final ok = await _prefs.setStringList(_keyLocalContacts, list);
            return ApiResult.success(ok);
          }
          return const ApiResult.success(false);
        },
        failure: (msg, code) => ApiResult.failure(msg, statusCode: code),
      );
    } catch (e, stackTrace) {
      AppLogger.e('Failed to update contact', error: e, stackTrace: stackTrace);
      return ApiResult.failure(e.toString());
    }
  }

  @override
  Future<ApiResult<bool>> deleteContact(String id) async {
    try {
      final result = await getAllContacts();
      return await result.when(
        success: (contacts) async {
          final index = contacts.indexWhere((c) => c.id == id);
          if (index != -1) {
            final contactToDelete = contacts[index];
            
            // Delete from native device contacts as well
            if (contactToDelete.nativeContactId != null) {
              await _deleteFromNativeDevice(contactToDelete.nativeContactId!);
            }

            contacts.removeAt(index);
            final list = contacts.map((c) => json.encode(c.toJson())).toList();
            final ok = await _prefs.setStringList(_keyLocalContacts, list);
            return ApiResult.success(ok);
          }
          return const ApiResult.success(false);
        },
        failure: (msg, code) => ApiResult.failure(msg, statusCode: code),
      );
    } catch (e, stackTrace) {
      AppLogger.e('Failed to delete contact', error: e, stackTrace: stackTrace);
      return ApiResult.failure(e.toString());
    }
  }

  // ─── Native Contacts CRUD Synchronization Helpers ───────────────────────────

  /// Syncs creation or update of a contact to the device's native address book.
  /// Returns the native contact ID if successful.
  Future<String?> _syncToNativeDevice(ContactModel contact) async {
    try {
      if (await FlutterContacts.requestPermission()) {
        Contact? fcContact;

        // 1. Try to load existing native contact if nativeContactId exists
        if (contact.nativeContactId != null) {
          fcContact = await FlutterContacts.getContact(contact.nativeContactId!, withAccounts: true);
        }

        // 2. Initialize new contact object if not found or not previously synced
        final bool isUpdate = fcContact != null;
        fcContact ??= Contact();

        // 3. Map ContactModel fields to FlutterContacts Contact fields
        final nameParts = contact.name.trim().split(' ');
        if (nameParts.length > 1) {
          fcContact.name.first = nameParts.first;
          fcContact.name.last = nameParts.sublist(1).join(' ');
        } else {
          fcContact.name.first = contact.name;
          fcContact.name.last = '';
        }

        if (contact.company != null || contact.jobTitle != null) {
          fcContact.organizations = [
            Organization()
              ..company = contact.company ?? ''
              ..title = contact.jobTitle ?? ''
          ];
        } else {
          fcContact.organizations = [];
        }

        fcContact.phones = contact.phones.map((p) => Phone(p)).toList();
        fcContact.emails = contact.emails.map((e) => Email(e)).toList();
        fcContact.websites = contact.websites.map((w) => Website(w)).toList();
        fcContact.addresses = contact.addresses.map((a) => Address(a)).toList();

        if (contact.notes != null && contact.notes!.isNotEmpty) {
          fcContact.notes = [Note(contact.notes!)];
        } else {
          fcContact.notes = [];
        }

        // 4. Save/update to native address book
        if (isUpdate) {
          await fcContact.update();
          AppLogger.i('Updated native device contact: ${contact.name} (${fcContact.id})');
        } else {
          Account? targetAccount;
          try {
            final existingContacts = await FlutterContacts.getContacts(withAccounts: true);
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

          if (targetAccount != null) {
            fcContact.accounts = [targetAccount];
            AppLogger.i('Saving native contact with account: ${targetAccount.name} (${targetAccount.type})');
            final inserted = await fcContact.insert();
            fcContact = inserted;
          } else {
            AppLogger.i('No native account found. Falling back to native contacts creator UI.');
            final inserted = await FlutterContacts.openExternalInsert(fcContact);
            if (inserted != null) {
              fcContact = inserted;
            } else {
              AppLogger.w('User cancelled native contact creation.');
              return null;
            }
          }
          AppLogger.i('Created new native device contact: ${contact.name} (${fcContact.id})');
        }

        return fcContact.id;
      } else {
        AppLogger.w('Contacts permission denied. Cannot sync contact to device.');
        return null;
      }
    } catch (e, stackTrace) {
      AppLogger.e('Failed to sync contact with native address book', error: e, stackTrace: stackTrace);
      return null;
    }
  }

  /// Deletes a contact from the device's native address book.
  Future<void> _deleteFromNativeDevice(String nativeId) async {
    try {
      if (await FlutterContacts.requestPermission()) {
        final fcContact = await FlutterContacts.getContact(nativeId);
        if (fcContact != null) {
          await fcContact.delete();
          AppLogger.i('Successfully deleted native device contact: $nativeId');
        }
      }
    } catch (e, stackTrace) {
      AppLogger.e('Failed to delete native device contact: $nativeId', error: e, stackTrace: stackTrace);
    }
  }
}
