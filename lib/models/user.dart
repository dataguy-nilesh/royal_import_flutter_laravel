import 'package:app/constants/enums.dart';

class User {
  String uid;
  String username;
  String email;
  String contactNo;
  late Status status;
  late EmpType type;

  // Add other relevant fields

  User({
    required this.uid,
    required this.username,
    required this.email,
    required this.contactNo,
    Status? status,
    EmpType? type,
  }) {
    this.status = status ?? Status.active;
    this.type = type ?? EmpType.importer;
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'username': username,
      'email': email,
      'contact_no': contactNo,
      'status': status.getStringValue(),
      'type': type.getStringValue(),
    };
  }

  factory User.fromJson(Map<String, dynamic> map) {
    return User(
      uid: map['uid'] ?? '',
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      contactNo: map['contact_no'] ?? '',
      status: getStatusFromString(map['status'] ?? ''),
      type: getEmpTypeFromString(map['type'] ?? ''),
    );
  }

  User copyWith({
    String? uid,
    String? username,
    String? email,
    String? contactNo,
    Status? status,
    EmpType? type,
  }) {
    return User(
      uid: uid ?? this.uid,
      username: username ?? this.username,
      email: email ?? this.email,
      contactNo: contactNo ?? this.contactNo,
      status: status ?? this.status,
      type: type ?? this.type,
    );
  }
}
