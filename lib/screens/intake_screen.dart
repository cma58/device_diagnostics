import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../models/customer.dart';
import '../services/device_info_service.dart';
import '../services/storage_service.dart';
import '../state/session_providers.dart';
import '../theme.dart';

class IntakeScreen extends ConsumerStatefulWidget {
  const IntakeScreen({super.key});

  @override
  ConsumerState<IntakeScreen> createState() => _IntakeScreenState();
}

class _IntakeScreenState extends ConsumerState<IntakeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _model = TextEditingController();
  final _imei = TextEditingController();
  final _complaint = TextEditingController();
  final _password = TextEditingController();

  DateTime _intakeDate = DateTime.now();
  List<String> _employees = const [];
  String? _employee;
  bool _imeiAutoDetected = false;

  @override
  void initState() {
    super.initState();
    _autofill();
  }

  Future<void> _autofill() async {
    final model = await DeviceInfoService.detectModel();
    final imei = await DeviceInfoService.detectImei();
    final employees = await StorageService.employees();
    if (!mounted) return;
    setState(() {
      if (model.isNotEmpty) _model.text = model;
      if (imei != null && imei.isNotEmpty) {
        _imei.text = imei;
        _imeiAutoDetected = true;
      }
      _employees = employees;
      _employee = employees.isNotEmpty ? employees.first : null;
    });
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _model, _imei, _complaint, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validateName(String? v) =>
      (v == null || v.trim().length < 2) ? 'Minimaal 2 karakters' : null;

  String? _validatePhone(String? v) {
    final digits = (v ?? '').replaceAll(RegExp(r'[\s\-\.()]'), '');
    if (digits.isEmpty) return 'Verplicht';
    // Belgisch/Nederlands: +32/+31/0 gevolgd door 8-9 cijfers.
    final ok = RegExp(r'^(\+?(31|32))?0?\d{8,9}$').hasMatch(digits);
    return ok ? null : 'Ongeldig telefoonnummer (BE/NL)';
  }

  String? _validateImei(String? v) {
    final digits = (v ?? '').trim();
    if (digits.isEmpty) return 'Verplicht (15 cijfers)';
    if (!RegExp(r'^\d{15}$').hasMatch(digits)) return 'Precies 15 cijfers';
    return null;
  }

  String? _validateComplaint(String? v) =>
      (v == null || v.trim().length < 5) ? 'Minimaal 5 karakters' : null;

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _intakeDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_intakeDate),
    );
    if (!mounted) return;
    setState(() {
      _intakeDate = DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? _intakeDate.hour,
        time?.minute ?? _intakeDate.minute,
      );
    });
  }

  void _start() {
    if (!_formKey.currentState!.validate()) return;
    if (_employee == null) return;
    final customer = Customer(
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      deviceModel: _model.text.trim(),
      imei: _imei.text.trim(),
      complaint: _complaint.text.trim(),
      devicePassword:
          _password.text.trim().isEmpty ? null : _password.text.trim(),
      intakeDate: _intakeDate,
      employeeName: _employee!,
    );
    ref.read(sessionProvider.notifier).setCustomer(customer);
    context.go('/tests');
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd/MM/yyyy HH:mm').format(_intakeDate);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Innameformulier'),
        bottom: const _StepBar(step: 1, total: 4),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field(
              controller: _name,
              label: 'Naam klant',
              validator: _validateName,
              textCapitalization: TextCapitalization.words,
            ),
            _field(
              controller: _phone,
              label: 'Telefoonnummer klant',
              validator: _validatePhone,
              keyboardType: TextInputType.phone,
            ),
            _field(
              controller: _model,
              label: 'Toestel merk/model (auto)',
              helper: 'Automatisch gedetecteerd — pas aan indien nodig',
            ),
            _field(
              controller: _imei,
              label: 'IMEI',
              validator: _validateImei,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(15),
              ],
              helper: _imeiAutoDetected
                  ? 'Automatisch gedetecteerd'
                  : 'Kon niet automatisch worden gelezen (Android 10+). Handmatig invoeren.',
            ),
            _field(
              controller: _complaint,
              label: 'Klacht (door klant)',
              validator: _validateComplaint,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            _field(
              controller: _password,
              label: 'Wachtwoord/patroon toestel (optioneel)',
              obscure: false,
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.event),
                title: const Text('Datum & tijd inname'),
                subtitle: Text(dateStr),
                trailing: const Icon(Icons.edit),
                onTap: _pickDateTime,
              ),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: DropdownButtonFormField<String>(
                  initialValue: _employee,
                  decoration: const InputDecoration(
                    labelText: 'Medewerker',
                    border: InputBorder.none,
                  ),
                  items: _employees
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _employee = v),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 60,
              child: ElevatedButton.icon(
                onPressed: _start,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.play_arrow, size: 28),
                label: const Text(
                  'Start diagnose',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 56,
              child: OutlinedButton.icon(
                onPressed: () => context.go('/autoscan'),
                icon: const Icon(Icons.bolt),
                label: const Text(
                  '⚡ Auto-scan (kapot scherm)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Werkt zonder touch: sla het formulier over en draai automatisch '
                'alle tests die geen bediening nodig hebben. '
                'Tip: navigeer met de volumeknoppen (omlaag = volgende, '
                'omhoog = kiezen).',
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
    bool obscure = false,
    String? helper,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLines: maxLines,
          obscureText: obscure,
          textCapitalization: textCapitalization,
          decoration: InputDecoration(
            labelText: label,
            helperText: helper,
            helperMaxLines: 2,
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }
}

class _StepBar extends StatelessWidget implements PreferredSizeWidget {
  final int step;
  final int total;
  const _StepBar({required this.step, required this.total});

  @override
  Size get preferredSize => const Size.fromHeight(6);

  @override
  Widget build(BuildContext context) {
    return LinearProgressIndicator(
      value: step / total,
      minHeight: 6,
      backgroundColor: const Color(0xFFE0E0E0),
    );
  }
}
