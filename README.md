# AI-Powered Digital Twin for Preventive Health (Flutter)

A minimal, fully-working Flutter sample showing a privacy-first "digital twin" that computes a lightweight preventive health risk score from vitals and profile data (on-device, no networking).

## Features
- Profile with BMI calculation
- Log vitals: steps, sleep, blood pressure, etc.
- On-device risk scoring + personalised recommendations (no internet required)
- Insights dashboard with trend cards and a risk gauge
- Consent & privacy screen (data stored with SharedPreferences)

> This is a demo. It is **not** medical advice.

## Getting started
```bash
flutter pub get
flutter run
```

## Structure
- `lib/models`: core data models
- `lib/services/ai_service.dart`: interpretable rules for risk & recommendations
- `lib/state/app_state.dart`: app-wide state with Provider
- `lib/screens`: UI pages
- `lib/widgets`: custom gauge and mini chart
