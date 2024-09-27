import 'dart:convert';

class PartnerDetails {
  final String name;
  final String contactNo;
  final String imageUrl;
  final String signUrl;
  late DateTime dateTime;

  PartnerDetails({
    DateTime? dateTime,
    required this.name,
    required this.contactNo,
    required this.imageUrl,
    required this.signUrl,
  }) {
    this.dateTime = dateTime ?? DateTime.now();
  }

  factory PartnerDetails.fromMap(Map<String, dynamic> map) {
    return PartnerDetails(
      name: map['name'] ?? '',
      contactNo: map['contact_no'] ?? '',
      imageUrl: map['image_url'] ?? '',
      signUrl: map['sign_url'] ?? '',
      dateTime: DateTime.fromMillisecondsSinceEpoch(map['date_time'] ?? 0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'contact_no': contactNo,
      'image_url': imageUrl,
      'sign_url': signUrl,
      'date_time': dateTime.millisecondsSinceEpoch,
    };
  }

  String toJson() => json.encode(toMap());

  factory PartnerDetails.fromJson(String source) =>
      PartnerDetails.fromMap(json.decode(source));
}
