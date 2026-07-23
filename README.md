# 📱 QuickScan — Reparatie Diagnose App

Android-app voor smartphone-reparatiebedrijven. Voert in 2–3 minuten een
hardware-diagnose uit, vult een innameformulier in en (in Fase 2) genereert een
ondertekend PDF-rapport dat juridisch beschermt tegen claims over schade die al
vóór de reparatie bestond.

De app is bedoeld om **gesideload** te worden (niet via de Play Store) op elk
toestel dat binnenkomt. Alles draait **lokaal en offline** — geen cloud, geen
account, geen internet vereist.

> Fork/afgeleide van [`kalkidevs/device_diagnostics`](https://github.com/kalkidevs/device_diagnostics).

---

## Status — Fase 1 ✅

Deze codebase levert **Fase 1** van de [MASTER PROMPT](#):

| Onderdeel | Status |
|-----------|--------|
| Innameformulier (met auto model/IMEI-detectie + validatie) | ✅ |
| Volledige testflow — 14 hardware-tests | ✅ |
| Datamodellen (`Customer`, `TestResult`, `DiagnosticReport`) | ✅ |
| Navigatie (go_router) + state (Riverpod) | ✅ |
| Rapportscherm met samenvatting | ✅ |
| **Handtekening + PDF-generatie** | 🔜 Fase 2 |

De knop **"Klant laat tekenen →"** op het rapportscherm is bewust uitgeschakeld
tot Fase 2.

### De 14 tests

1. Touchscreen (dekkingsraster, dode zones) · 2. Display-kleuren (RGB + wit/zwart) ·
3. Camera voor · 4. Camera achter (+ flitser) · 5. Speaker (1kHz-toon) ·
6. Microfoon (opname + terugspelen) · 7. Vibratie · 8. Sensoren (accel/gyro/magneto) ·
9. Batterij (niveau/temp/gezondheid) · 10. WiFi · 11. Bluetooth · 12. GPS ·
13. Knoppen (volume ↑/↓ + aan/uit) · 14. Opladen.

Elke test geeft **PASS / DEFECT / WAARSCHUWING / NVT** terug, met details, die op
het eindrapport worden samengevat.

---

## Architectuur

```
lib/
├── main.dart               # ProviderScope + MaterialApp.router
├── app_router.dart         # go_router: / → /tests → /report
├── theme.dart              # Bedrijfsnaam + thema
├── models/                 # customer, test_result, diagnostic_report
├── state/                  # Riverpod sessie-provider
├── services/               # device_info (native brug), test_engine, storage
├── screens/
│   ├── intake_screen.dart
│   ├── test_menu_screen.dart   # Runner voor de 14 tests
│   ├── report_screen.dart
│   └── tests/                  # Eén scherm per test
└── widgets/                # pass_fail_bar, test_scaffold
android/app/src/main/kotlin/.../MainActivity.kt  # IMEI, batterijdetails, Bluetooth, knoppen
```

Info die Flutter-plugins niet betrouwbaar leveren (IMEI, batterij-temp/gezondheid,
Bluetooth-status, fysieke knop-events) komt via een native `MethodChannel`
(`quickscan/native`).

> **IMEI op Android 10+**: het OS blokkeert IMEI-toegang voor niet-systeem-apps.
> De app detecteert dit netjes en laat de IMEI dan handmatig invoeren.

---

## APK bouwen

### Optie A — via GitHub Actions (aanbevolen)

Elke push draait de workflow **Build APK** (`.github/workflows/build-apk.yml`):
`flutter pub get` → `flutter analyze` → `flutter build apk --release`. De
kant-en-klare `app-release.apk` staat daarna als **artifact** onder de
Actions-run (tab *Actions* → run → *Artifacts* → `app-release-apk`).

### Optie B — lokaal

```bash
flutter pub get
flutter build apk --release
# resultaat: build/app/outputs/flutter-apk/app-release.apk
```

Vereist Flutter (stable, Dart ≥ 3.7) en Android SDK. Doel: **min Android 8.0 (API 26)**.

---

## Installeren op een toestel (sideload via ADB)

```bash
adb install -r app-release.apk
```

Of kopieer de APK naar het toestel en installeer via de bestandsbeheerder
(sta "installeren uit onbekende bronnen" toe).

Bij het eerste gebruik vraagt de app toestemming voor camera, microfoon en
locatie — nodig voor de betreffende tests.

---

## Instellingen

- **Bedrijfsnaam**: pas `AppConfig.companyName` aan in `lib/theme.dart`.
- **Medewerkerslijst**: standaardwaarden in `lib/services/storage_service.dart`
  (lokaal opgeslagen via `shared_preferences`).

---

## Fase 2 (nog te bouwen)

Handtekening-canvas, PDF-generatie met juridische verklaring, opslag in
`/Documents/QuickScan/` en deelopties (WhatsApp/Email/Bluetooth).
