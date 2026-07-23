import 'package:shared_preferences/shared_preferences.dart';

/// Lichte lokale opslag voor instellingen (medewerkerslijst, bedrijfsnaam).
/// Fase 1 houdt dit bewust minimaal; geen cloud, alles lokaal.
class StorageService {
  static const _kEmployees = 'employees';
  static const _kCompany = 'company_name';

  static const List<String> _defaultEmployees = [
    'Medewerker 1',
    'Medewerker 2',
  ];

  static Future<List<String>> employees() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kEmployees);
    if (list == null || list.isEmpty) return _defaultEmployees;
    return list;
  }

  static Future<void> setEmployees(List<String> employees) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kEmployees, employees);
  }

  static Future<String?> companyName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kCompany);
  }

  static Future<void> setCompanyName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kCompany, name);
  }
}
