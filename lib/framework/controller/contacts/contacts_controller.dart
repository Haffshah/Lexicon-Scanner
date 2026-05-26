import 'package:contact_scanner/framework/repository/contacts/model/contact_model.dart';
import 'package:contact_scanner/framework/repository/contacts/contacts_repository.dart';
import 'package:contact_scanner/framework/utility/api_result.dart';
import 'package:contact_scanner/framework/utility/app_logger.dart';
import 'package:contact_scanner/framework/utility/ui_state.dart';
import 'package:flutter/material.dart';

class ContactsController extends ChangeNotifier {
  final ContactsRepository _repository;

  ContactsController({required ContactsRepository repository})
      : _repository = repository;

  // ─── State ────────────────────────────────────────────────────────────────────
  UIState<List<ContactModel>> _contactsState = const UIState();
  UIState<List<ContactModel>> get contactsState => _contactsState;

  List<ContactModel> _contacts = [];
  List<ContactModel> get contacts => List.unmodifiable(_contacts);

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  List<ContactModel> get filteredContacts => _searchQuery.isEmpty
      ? _contacts
      : _contacts.where((c) =>
            c.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (c.company?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false),
        ).toList();

  // ─── Actions ──────────────────────────────────────────────────────────────────

  /// Loads all locally scanned contacts.
  Future<void> loadContacts() async {
    _contactsState = _contactsState.loading;
    notifyListeners();

    final ApiResult<List<ContactModel>> result = await _repository.getAllContacts();
    result.when(
      success: (data) {
        _contacts = data;
        _contactsState = _contactsState.success(data);
      },
      failure: (message, _) {
        _contactsState = _contactsState.failure(message);
        AppLogger.e('loadContacts failed', error: message);
      },
    );
    notifyListeners();
  }

  /// Saves a new contact to local storage and device address book.
  Future<bool> saveContact(ContactModel contact) async {
    final ApiResult<bool> result = await _repository.saveContact(contact);
    return result.when(
      success: (ok) {
        if (ok) _contacts.insert(0, contact);
        notifyListeners();
        return ok;
      },
      failure: (message, _) {
        AppLogger.e('saveContact failed', error: message);
        return false;
      },
    );
  }

  /// Deletes a contact by ID.
  Future<void> deleteContact(String id) async {
    final ApiResult<bool> result = await _repository.deleteContact(id);
    result.whenOrNull(
      success: (_) {
        _contacts.removeWhere((c) => c.id == id);
        notifyListeners();
      },
    );
  }

  /// Updates the search filter.
  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() => search('');
}
