enum EmpType { admin, importer, driver, restaurant, retailShop, wholesaler }

EmpType getEmpTypeFromString(String value) {
  return EmpType.values.firstWhere(
    (type) => type.toString().split('.').last == value.toLowerCase(),
    orElse: () => EmpType.values.first,
  );
}

extension EmpTypeExtension on EmpType {
  String getStringValue() {
    return toString().split('.').last;
  }
}

enum Status { in_verification, active, inactive, rejected }

Status getStatusFromString(String value) {
  return Status.values.firstWhere(
    (status) => status.toString().split('.').last == value.toLowerCase(),
    orElse: () => Status.values.first,
  );
}

extension StatusExtension on Status {
  String getStringValue() {
    return toString().split('.').last;
  }
}

enum JobType {
  daily,
  monthly,
  weekly,
  biWeekly,
  onCall,
  fortnite,
  oneOff,
}

JobType getJobTypeString(String value) {
  return JobType.values.firstWhere(
    (type) => type.toString().split('.').last == value.toLowerCase(),
    orElse: () => JobType.values.first,
  );
}

extension JobTypeExtension on JobType {
  String getStringValue() {
    return toString().split('.').last;
  }
}
