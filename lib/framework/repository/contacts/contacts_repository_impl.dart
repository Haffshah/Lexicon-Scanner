import 'dart:convert';

import 'package:contact_scanner/framework/repository/contacts/contacts_repository.dart';
import 'package:contact_scanner/framework/repository/contacts/model/contact_model.dart';
import 'package:contact_scanner/framework/utility/api_result.dart';
import 'package:contact_scanner/framework/utility/app_logger.dart';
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
      final result = await getAllContacts();
      return await result.when(
        success: (contacts) async {
          contacts.add(contact);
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
      final result = await getAllContacts();
      return await result.when(
        success: (contacts) async {
          final index = contacts.indexWhere((c) => c.id == contact.id);
          if (index != -1) {
            contacts[index] = contact;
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
          contacts.removeWhere((c) => c.id == id);
          final list = contacts.map((c) => json.encode(c.toJson())).toList();
          final ok = await _prefs.setStringList(_keyLocalContacts, list);
          return ApiResult.success(ok);
        },
        failure: (msg, code) => ApiResult.failure(msg, statusCode: code),
      );
    } catch (e, stackTrace) {
      AppLogger.e('Failed to delete contact', error: e, stackTrace: stackTrace);
      return ApiResult.failure(e.toString());
    }
  }
}
