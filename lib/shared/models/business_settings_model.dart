import 'package:cloud_firestore/cloud_firestore.dart';

class BusinessSettings {
  final String legalName;
  final String gstin;
  final String address;
  final String state;
  final String invoicePrefix;
  final String? logoUrl;
  final double minOrderValue;

  const BusinessSettings({
    required this.legalName,
    required this.gstin,
    required this.address,
    required this.state,
    this.invoicePrefix = 'SW',
    this.logoUrl,
    this.minOrderValue = 0,
  });

  bool get hasMinOrder => minOrderValue > 0;

  BusinessSettings copyWith({
    String? legalName,
    String? gstin,
    String? address,
    String? state,
    String? invoicePrefix,
    String? logoUrl,
    double? minOrderValue,
  }) {
    return BusinessSettings(
      legalName: legalName ?? this.legalName,
      gstin: gstin ?? this.gstin,
      address: address ?? this.address,
      state: state ?? this.state,
      invoicePrefix: invoicePrefix ?? this.invoicePrefix,
      logoUrl: logoUrl ?? this.logoUrl,
      minOrderValue: minOrderValue ?? this.minOrderValue,
    );
  }

  factory BusinessSettings.fromJson(Map<String, dynamic> json) {
    return BusinessSettings(
      legalName: json['legalName'] as String? ?? '',
      gstin: json['gstin'] as String? ?? '',
      address: json['address'] as String? ?? '',
      state: json['state'] as String? ?? '',
      invoicePrefix: json['invoicePrefix'] as String? ?? 'SW',
      logoUrl: json['logoUrl'] as String?,
      minOrderValue: (json['minOrderValue'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'legalName': legalName,
      'gstin': gstin,
      'address': address,
      'state': state,
      'invoicePrefix': invoicePrefix,
      if (logoUrl != null) 'logoUrl': logoUrl,
      'minOrderValue': minOrderValue,
    };
  }

  factory BusinessSettings.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BusinessSettings.fromJson(data);
  }

  Map<String, dynamic> toFirestore() => toJson();
}
