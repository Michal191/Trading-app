# Rýchly Setup Guide

## Backend (5 minút)

1. **Nainštaluj závislosti:**
```bash
cd backend
pip install -r requirements.txt
```

2. **Spusti server:**
```bash
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

3. **Testuj API:**
Otvor http://localhost:8000/docs v prehliadači

## Mobilná Aplikácia (10 minút)

1. **Nainštaluj Flutter SDK:**
- Návod: https://flutter.dev/docs/get-started/install

2. **Nainštaluj závislosti:**
```bash
cd mobile_app
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

3. **Firebase Setup:**
- Vytvor projekt na https://console.firebase.google.com/
- Stiahnuť `google-services.json`
- Vlož do `mobile_app/android/app/`
- Povoľ Cloud Messaging

4. **Nastav Backend URL:**
V `mobile_app/lib/services/api_service.dart`:
```dart
// Pre Android emulátor
String _baseUrl = 'http://10.0.2.2:8000/api';

// Pre fyzické zariadenie (použi svoju IP)
String _baseUrl = 'http://192.168.1.XXX:8000/api';
```

5. **Spusti aplikáciu:**
```bash
flutter run
```

## Vytvorenie Prvého Bota

Použij API alebo vytvor cez curl:

```bash
curl -X POST http://localhost:8000/api/bots \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test Bot",
    "broker": "binance",
    "trading_style": "passive",
    "loss_limit_percentage": 5.0,
    "account_balance": 10000.0,
    "initial_balance": 10000.0
  }'
```

Ulož `id` z odpovede - potrebuješ ho pre integráciu s tvojim trading botom.

## Testovanie

1. Otvor mobilnú aplikáciu
2. Mal by si vidieť tvojho bota v dropdown menu
3. Skontroluj všetky záložky (Dashboard, Positions, History, Approvals, Settings)

## Ďalšie Kroky

1. Prečítaj si [README.md](README.md) pre detailnú dokumentáciu
2. Pozri si sekciu "Integrácia s Tvojím Trading Botom"
3. Implementuj prepojenie s tvojim Python trading botom
