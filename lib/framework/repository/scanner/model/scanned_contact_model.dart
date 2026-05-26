import 'package:uuid/uuid.dart';

/// Model representing a contact extracted from a business card.
class ScannedContactModel {
  final String id;
  final String name;
  final String? jobTitle;
  final String? company;
  final List<String> emails;
  final List<String> phones;
  final List<String> websites;
  final List<String> addresses;
  final String? notes;
  final DateTime scannedAt;

  const ScannedContactModel({
    required this.id,
    required this.name,
    this.jobTitle,
    this.company,
    this.emails = const [],
    this.phones = const [],
    this.websites = const [],
    this.addresses = const [],
    this.notes,
    required this.scannedAt,
  });

  factory ScannedContactModel.fromJson(Map<String, dynamic> json) {
    return ScannedContactModel(
      id: const Uuid().v4(),
      name: json['name'] as String? ?? 'Unknown',
      jobTitle: json['jobTitle'] as String?,
      company: json['company'] as String?,
      emails: List<String>.from(json['emails'] as List? ?? []),
      phones: List<String>.from(json['phones'] as List? ?? []),
      websites: List<String>.from(json['websites'] as List? ?? []),
      addresses: List<String>.from(json['addresses'] as List? ?? []),
      notes: json['notes'] as String?,
      scannedAt: DateTime.now(),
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
    'scannedAt': scannedAt.toIso8601String(),
  };

  ScannedContactModel copyWith({
    String? name,
    String? jobTitle,
    String? company,
    List<String>? emails,
    List<String>? phones,
    List<String>? websites,
    List<String>? addresses,
    String? notes,
  }) {
    return ScannedContactModel(
      id: id,
      name: name ?? this.name,
      jobTitle: jobTitle ?? this.jobTitle,
      company: company ?? this.company,
      emails: emails ?? this.emails,
      phones: phones ?? this.phones,
      websites: websites ?? this.websites,
      addresses: addresses ?? this.addresses,
      notes: notes ?? this.notes,
      scannedAt: scannedAt,
    );
  }
}
