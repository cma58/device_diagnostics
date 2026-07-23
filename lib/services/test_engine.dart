/// Statische definitie van de 14 QuickScan-tests, in volgorde.
class TestDef {
  final String id;
  final String name;
  final String instruction;

  const TestDef({
    required this.id,
    required this.name,
    required this.instruction,
  });
}

class TestEngine {
  static const List<TestDef> tests = [
    TestDef(
      id: 'touch',
      name: 'Touchscreen',
      instruction:
          'Veeg met je vinger over het hele scherm zodat elk vlak groen wordt.',
    ),
    TestDef(
      id: 'display',
      name: 'Display kleuren',
      instruction:
          'Bekijk elke kleur volledig. Zie je dode pixels of vlekken?',
    ),
    TestDef(
      id: 'camera_front',
      name: 'Camera voor',
      instruction: 'Controleer de preview en maak een foto met de voorcamera.',
    ),
    TestDef(
      id: 'camera_back',
      name: 'Camera achter',
      instruction: 'Controleer de preview en maak een foto met de achtercamera.',
    ),
    TestDef(
      id: 'speaker',
      name: 'Speaker',
      instruction: 'Druk op afspelen. Hoor je de toon?',
    ),
    TestDef(
      id: 'microphone',
      name: 'Microfoon',
      instruction: 'Neem 3 seconden op en luister. Hoor je je eigen stem?',
    ),
    TestDef(
      id: 'vibration',
      name: 'Vibratie',
      instruction: 'Het toestel trilt. Voel je de trilling?',
    ),
    TestDef(
      id: 'sensors',
      name: 'Sensoren',
      instruction: 'Beweeg het toestel. De sensoren worden uitgelezen.',
    ),
    TestDef(
      id: 'battery',
      name: 'Batterij',
      instruction: 'De batterijstatus wordt uitgelezen.',
    ),
    TestDef(
      id: 'wifi',
      name: 'WiFi',
      instruction: 'De WiFi-status wordt gecontroleerd.',
    ),
    TestDef(
      id: 'bluetooth',
      name: 'Bluetooth',
      instruction: 'De Bluetooth-status wordt gecontroleerd.',
    ),
    TestDef(
      id: 'gps',
      name: 'GPS',
      instruction: 'Er wordt een GPS-fix gezocht (max 15s).',
    ),
    TestDef(
      id: 'buttons',
      name: 'Knoppen',
      instruction: 'Druk op volume omhoog, volume omlaag en de aan/uit-knop.',
    ),
    TestDef(
      id: 'charging',
      name: 'Opladen',
      instruction: 'Sluit de lader aan. Komt er stroom binnen?',
    ),
  ];

  static int get total => tests.length;
}
