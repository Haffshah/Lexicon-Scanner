import 'package:uuid/uuid.dart';

/// Flat local contact model stored in the app database / SharedPreferences.
class ContactModel {
  final String id;
  final String name;
  final String? jobTitle;
  final String? company;
  final List<String> emails;
  final List<String> phones;
  final List<String> websites;
  final List<String> addresses;
  final String? notes;
  final DateTime createdAt;
  final bool exportedToDevice;
  final String? nativeContactId; // References the contact ID in the native device address book

  const ContactModel({
    required this.id,
    required this.name,
    this.jobTitle,
    this.company,
    this.emails = const [],
    this.phones = const [],
    this.websites = const [],
    this.addresses = const [],
    this.notes,
    required this.createdAt,
    this.exportedToDevice = false,
    this.nativeContactId,
  });

  factory ContactModel.create({
    required String name,
    String? jobTitle,
    String? company,
    List<String> emails = const [],
    List<String> phones = const [],
    List<String> websites = const [],
    List<String> addresses = const [],
    String? notes,
    String? nativeContactId,
  }) {
    return ContactModel(
      id: const Uuid().v4(),
      name: name,
      jobTitle: jobTitle,
      company: company,
      emails: emails,
      phones: phones,
      websites: websites,
      addresses: addresses,
      notes: notes,
      createdAt: DateTime.now(),
      nativeContactId: nativeContactId,
    );
  }

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      id: json['id'] as String,
      name: json['name'] as String,
      jobTitle: json['jobTitle'] as String?,
      company: json['company'] as String?,
      emails: List<String>.from(json['emails'] as List? ?? []),
      phones: List<String>.from(json['phones'] as List? ?? []),
      websites: List<String>.from(json['websites'] as List? ?? []),
      addresses: List<String>.from(json['addresses'] as List? ?? []),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      exportedToDevice: json['exportedToDevice'] as bool? ?? false,
      nativeContactId: json['nativeContactId'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'jobTitle': jobTitle,
    'company': company,
    'emails': emails,
    'phones': phones,
    'websites': websites,
    'addresses': addresses,
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
    'exportedToDevice': exportedToDevice,
    'nativeContactId': nativeContactId,
  };

  ContactModel copyWith({
    String? name,
    String? jobTitle,
    String? company,
    List<String>? emails,
    List<String>? phones,
    List<String>? websites,
    List<String>? addresses,
    String? notes,
    bool? exportedToDevice,
    String? nativeContactId,
  }) {
    return ContactModel(
      id: id,
      name: name ?? this.name,
      jobTitle: jobTitle ?? this.jobTitle,
      company: company ?? this.company,
      emails: emails ?? this.emails,
      phones: phones ?? this.phones,
      websites: websites ?? this.websites,
      addresses: addresses ?? this.addresses,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      exportedToDevice: exportedToDevice ?? this.exportedToDevice,
      nativeContactId: nativeContactId ?? this.nativeContactId,
    );
  }
}
