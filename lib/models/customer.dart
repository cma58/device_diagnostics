/// Klantgegevens uit het innameformulier (Scherm 1).
class Customer {
  final String name;
  final String phone;
  final String deviceModel;
  final String imei;
  final String complaint;
  final String? devicePassword;
  final DateTime intakeDate;
  final String employeeName;

  const Customer({
    required this.name,
    required this.phone,
    required this.deviceModel,
    required this.imei,
    required this.complaint,
    this.devicePassword,
    required this.intakeDate,
    required this.employeeName,
  });

  Customer copyWith({
    String? name,
    String? phone,
    String? deviceModel,
    String? imei,
    String? complaint,
    String? devicePassword,
    DateTime? intakeDate,
    String? employeeName,
  }) {
    return Customer(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      deviceModel: deviceModel ?? this.deviceModel,
      imei: imei ?? this.imei,
      complaint: complaint ?? this.complaint,
      devicePassword: devicePassword ?? this.devicePassword,
      intakeDate: intakeDate ?? this.intakeDate,
      employeeName: employeeName ?? this.employeeName,
    );
  }
}
