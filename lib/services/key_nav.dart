import 'dart:async';

import 'package:flutter/material.dart';

import 'device_info_service.dart';

/// Bediening zonder touch: de fysieke volumeknoppen sturen de UI aan.
///
/// - **Volume omlaag** = volgende (verplaats de focus/markering naar de
///   volgende knop; wrapt naar de eerste aan het einde).
/// - **Volume omhoog** = activeer de gemarkeerde knop.
///
/// Leunt op Flutters ingebouwde focus-systeem, dus elke standaardknop
/// (`ElevatedButton`/`OutlinedButton`/`TextButton`) doet automatisch mee.
class KeyNav {
  KeyNav._();
  static final KeyNav instance = KeyNav._();

  Timer? _timer;
  bool _started = false;
  bool _suspended = false;

  /// Start de navigatie en zet native knop-consumptie aan.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    _suspended = false;
    await DeviceInfoService.setKeyNavMode(true);
    _timer ??= Timer.periodic(
      const Duration(milliseconds: 150),
      (_) => _tick(),
    );
  }

  /// Tijdelijk pauzeren (bv. tijdens de knoppen-test, die rúwe volumedrukken
  /// wil zien). Zet ook native knop-consumptie uit.
  Future<void> suspend() async {
    _suspended = true;
    await DeviceInfoService.setKeyNavMode(false);
  }

  Future<void> resume() async {
    _suspended = false;
    await DeviceInfoService.setKeyNavMode(true);
  }

  Future<void> _tick() async {
    if (_suspended) return;
    final keys = await DeviceInfoService.pollPressedButtons();
    for (final k in keys) {
      if (k == 'volume_down') {
        _next();
      } else if (k == 'volume_up') {
        _activate();
      }
    }
  }

  void _next() {
    final primary =
        FocusManager.instance.primaryFocus ?? FocusManager.instance.rootScope;
    final moved = primary.nextFocus();
    if (!moved) {
      // Einde bereikt → wrap naar de eerste focusbare in dezelfde scope.
      primary.nearestScope?.nextFocus();
    }
  }

  void _activate() {
    final ctx = FocusManager.instance.primaryFocus?.context;
    if (ctx == null) return;
    Actions.maybeInvoke<ActivateIntent>(ctx, const ActivateIntent());
  }
}

/// Installeert [KeyNav] rond de app en groepeert alles in één
/// focus-traversalgroep met leesvolgorde (boven→onder).
class HardwareKeyNavigator extends StatefulWidget {
  final Widget child;
  const HardwareKeyNavigator({super.key, required this.child});

  @override
  State<HardwareKeyNavigator> createState() => _HardwareKeyNavigatorState();
}

class _HardwareKeyNavigatorState extends State<HardwareKeyNavigator> {
  @override
  void initState() {
    super.initState();
    KeyNav.instance.start();
  }

  @override
  Widget build(BuildContext context) {
    return FocusTraversalGroup(
      policy: ReadingOrderTraversalPolicy(),
      child: widget.child,
    );
  }
}
