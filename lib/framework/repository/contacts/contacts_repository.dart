import 'package:contact_scanner/framework/repository/contacts/model/contact_model.dart';
import 'package:contact_scanner/framework/utility/api_result.dart';

/// Abstract interface for the contacts data source.
abstract class ContactsRepository {
  Future<ApiResult<List<ContactModel>>> getAllContacts();
  Future<ApiResult<ContactModel?>> getContactById(String id);
  Future<ApiResult<bool>> saveContact(ContactModel contact);
  Future<ApiResult<bool>> updateContact(ContactModel contact);
  Future<ApiResult<bool>> deleteContact(String id);
}
