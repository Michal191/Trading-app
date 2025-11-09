# Trading Bot Mobile Application

Kompletný systém pre správu trading botov s mobilnou Android aplikáciou a Python FastAPI backendom.

## 📱 Funkcie

### Mobilná Aplikácia (Flutter)
- ✅ Správa viacerých trading botov/účtov
- ✅ Prepínanie medzi rôznymi botmi
- ✅ Nastavenie štýlu obchodovania (Agresívny/Pasívny) s potvrdením
- ✅ Dynamické nastavenie limitu straty (%)
- ✅ Schvaľovanie obchodov cez mobilnú aplikáciu
- ✅ História ukončených obchodov
- ✅ Zobrazenie aktuálne otvorených pozícií
- ✅ Analytický dashboard (hodnota účtu, % profit/loss)
- ✅ Push notifikácie cez Firebase Cloud Messaging
- ✅ Podpora viacerých brokerov (Binance, Oanda, a iné)

### Backend API (Python FastAPI)
- ✅ RESTful API pre všetky operácie
- ✅ SQLite databáza
- ✅ CRUD operácie pre boty, obchody, pozície
- ✅ Systém schvaľovania obchodov
- ✅ Automatická kontrola loss limitu
- ✅ Push notifikácie support

## 🏗️ Štruktúra Projektu

```
Trading-app/
├── mobile_app/              # Flutter Android aplikácia
│   ├── lib/
│   │   ├── models/          # Dátové modely
│   │   ├── screens/         # UI obrazovky
│   │   ├── services/        # API a business logika
│   │   └── main.dart
│   ├── android/             # Android konfigurácia
│   └── pubspec.yaml
│
├── backend/                 # Python FastAPI backend
│   ├── app/
│   │   ├── api/            # API endpointy
│   │   ├── models/         # Database modely
│   │   ├── schemas/        # Pydantic schemas
│   │   ├── db/             # Database konfigurácia
│   │   └── main.py
│   └── requirements.txt
│
└── docs/                    # Dokumentácia
```

## 🚀 Inštalácia a Spustenie

### Backend Setup

1. **Nainštaluj Python závislosti:**
```bash
cd backend
pip install -r requirements.txt
```

2. **Spusti FastAPI server:**
```bash
cd backend
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

3. **API bude dostupné na:**
- Local: http://localhost:8000
- API Docs: http://localhost:8000/docs
- Health Check: http://localhost:8000/health

### Mobile App Setup

1. **Nainštaluj Flutter:**
- Stiahni a nainštaluj [Flutter SDK](https://flutter.dev/docs/get-started/install)
- Overeď inštaláciu: `flutter doctor`

2. **Nainštaluj závislosti:**
```bash
cd mobile_app
flutter pub get
```

3. **Vygeneruj JSON serialization kód:**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. **Konfiguruj Firebase:**
- Vytvor projekt na [Firebase Console](https://console.firebase.google.com/)
- Stiahni `google-services.json` a vlož ho do `mobile_app/android/app/`
- Povoľ Firebase Cloud Messaging v konzole

5. **Nastav Backend URL:**
V súbore `mobile_app/lib/services/api_service.dart`, zmeň `_baseUrl`:
```dart
// Pre emulátor:
String _baseUrl = 'http://10.0.2.2:8000/api';

// Pre reálne zariadenie (nahraď YOUR_IP):
String _baseUrl = 'http://YOUR_IP:8000/api';

// Pre cloud server:
String _baseUrl = 'https://your-domain.com/api';
```

6. **Spusti aplikáciu:**
```bash
flutter run
```

## 🔌 Integrácia s Tvojím Trading Botom

### 1. Vytvor Bot Account

Najprv musíš vytvoriť záznam o botovi v databáze:

```python
import requests

# Vytvor bot account
bot_data = {
    "name": "Moj BTC Bot",
    "broker": "binance",  # alebo "oanda", "other"
    "trading_style": "aggressive",  # alebo "passive"
    "loss_limit_percentage": 5.0,  # % kedy vyžaduje schválenie
    "account_balance": 10000.0,
    "initial_balance": 10000.0
}

response = requests.post("http://localhost:8000/api/bots", json=bot_data)
bot = response.json()
bot_id = bot["id"]
print(f"Bot ID: {bot_id}")
```

### 2. Kontrola Či Bot Potrebuje Schválenie

```python
# Získaj informácie o botovi
response = requests.get(f"http://localhost:8000/api/bots/{bot_id}")
bot = response.json()

if bot["requires_approval"]:
    # Bot dosiahol loss limit, potrebuje schválenie!
    print("Bot potrebuje schválenie pre nové obchody")
```

### 3. Požiadaj o Schválenie Obchodu

Keď bot potrebuje schválenie:

```python
approval_data = {
    "bot_account_id": bot_id,
    "symbol": "BTCUSDT",
    "trade_type": "buy",  # alebo "sell"
    "price": 45000.50,
    "quantity": 0.1,
    "reason": "Strata dosiahla 5% limitu"
}

response = requests.post(
    "http://localhost:8000/api/approvals",
    json=approval_data
)
approval = response.json()
approval_id = approval["id"]
```

### 4. Čakaj na Schválenie

```python
import time

def wait_for_approval(approval_id, timeout=300):
    """Čaká na schválenie alebo zamietnutie obchodu"""
    start_time = time.time()

    while time.time() - start_time < timeout:
        response = requests.get(
            f"http://localhost:8000/api/approvals/{approval_id}"
        )
        approval = response.json()

        if approval["status"] == "approved":
            return True
        elif approval["status"] == "rejected":
            return False

        time.sleep(5)  # Kontroluj každých 5 sekúnd

    return False  # Timeout

# Použitie
if wait_for_approval(approval_id):
    print("Obchod schválený! Môžeš pokračovať.")
    # Vykonaj obchod...
else:
    print("Obchod zamietnutý alebo timeout.")
```

### 5. Zaznamenaj Otvorenú Pozíciu

Po otvorení pozície:

```python
position_data = {
    "bot_account_id": bot_id,
    "symbol": "BTCUSDT",
    "type": "long",  # alebo "short"
    "entry_price": 45000.50,
    "current_price": 45000.50,
    "quantity": 0.1,
    "open_time": "2024-11-09T10:30:00",
    "unrealized_profit_loss": 0.0,
    "unrealized_profit_loss_percentage": 0.0
}

response = requests.post(
    "http://localhost:8000/api/positions",
    json=position_data
)
position = response.json()
position_id = position["id"]
```

### 6. Aktualizuj Pozíciu

Pravidelne aktualizuj current_price a unrealized P/L:

```python
# Vypočítaj unrealized P/L
current_price = 46000.00
entry_price = 45000.50
quantity = 0.1

if position_type == "long":
    unrealized_pl = (current_price - entry_price) * quantity
else:  # short
    unrealized_pl = (entry_price - current_price) * quantity

unrealized_pl_pct = (unrealized_pl / (entry_price * quantity)) * 100

# Aktualizuj
update_data = {
    "current_price": current_price,
    "unrealized_profit_loss": unrealized_pl,
    "unrealized_profit_loss_percentage": unrealized_pl_pct
}

requests.put(
    f"http://localhost:8000/api/positions/{position_id}",
    json=update_data
)
```

### 7. Zaznamenaj Uzavretý Obchod

Po zatvorení pozície:

```python
# Vypočítaj profit/loss
close_price = 46500.00
profit_loss = (close_price - entry_price) * quantity
profit_loss_pct = ((close_price - entry_price) / entry_price) * 100

trade_data = {
    "bot_account_id": bot_id,
    "symbol": "BTCUSDT",
    "type": "buy",
    "open_price": 45000.50,
    "close_price": 46500.00,
    "quantity": 0.1,
    "open_time": "2024-11-09T10:30:00",
    "close_time": "2024-11-09T15:45:00",
    "profit_loss": profit_loss,
    "profit_loss_percentage": profit_loss_pct
}

# Vytvor trade záznam (automaticky aktualizuje bot balance)
response = requests.post("http://localhost:8000/api/trades", json=trade_data)

# Zmaž pozíciu
requests.delete(f"http://localhost:8000/api/positions/{position_id}")
```

### 8. Aktualizuj Bot Balance

```python
# Získaj aktuálny stav bota
response = requests.get(f"http://localhost:8000/api/bots/{bot_id}")
bot = response.json()

new_balance = bot["account_balance"] + profit_loss

update_data = {
    "account_balance": new_balance
}

requests.put(f"http://localhost:8000/api/bots/{bot_id}", json=update_data)
```

## 📊 API Endpointy

### Bots
- `GET /api/bots` - Získaj všetky boty
- `GET /api/bots/{bot_id}` - Získaj konkrétneho bota
- `POST /api/bots` - Vytvor nového bota
- `PUT /api/bots/{bot_id}` - Aktualizuj bota
- `PUT /api/bots/{bot_id}/trading-style` - Zmeň trading style
- `PUT /api/bots/{bot_id}/loss-limit` - Zmeň loss limit
- `DELETE /api/bots/{bot_id}` - Zmaž bota

### Trades (História)
- `GET /api/bots/{bot_id}/trades/closed` - Získaj ukončené obchody
- `POST /api/trades` - Zaznamenaj ukončený obchod

### Positions (Otvorené pozície)
- `GET /api/bots/{bot_id}/positions/open` - Získaj otvorené pozície
- `POST /api/positions` - Vytvor novú pozíciu
- `PUT /api/positions/{position_id}` - Aktualizuj pozíciu
- `DELETE /api/positions/{position_id}` - Zmaž pozíciu

### Approvals (Schvaľovanie)
- `GET /api/bots/{bot_id}/approvals/pending` - Získaj čakajúce schválenia
- `POST /api/approvals` - Vytvor žiadosť o schválenie
- `POST /api/approvals/{approval_id}/approve` - Schváľ obchod
- `POST /api/approvals/{approval_id}/reject` - Zamietni obchod

### Notifications
- `POST /api/notifications/register` - Registruj FCM token

## 🔔 Push Notifikácie

Pre push notifikácie musíš integrovať Firebase Cloud Messaging:

1. Aplikácia automaticky registruje FCM token pri spustení
2. Token je uložený v databáze
3. Keď bot vytvorí žiadosť o schválenie, pošli notifikáciu:

```python
import firebase_admin
from firebase_admin import credentials, messaging

# Inicializuj Firebase
cred = credentials.Certificate("path/to/serviceAccountKey.json")
firebase_admin.initialize_app(cred)

# Získaj FCM tokeny
response = requests.get("http://localhost:8000/api/notifications/tokens")
tokens = response.json()["tokens"]

# Pošli notifikáciu
message = messaging.MulticastMessage(
    notification=messaging.Notification(
        title="Potrebné schválenie obchodu",
        body=f"Bot potrebuje schválenie pre {symbol} obchod"
    ),
    tokens=tokens
)

messaging.send_multicast(message)
```

## 🛠️ Použitie v Produkčnom Prostredí

### Backend na Cloud Serveri

1. **Nahraj backend na server (VPS, AWS, atď.)**

2. **Nainštaluj závislosti a spusti s gunicorn:**
```bash
pip install gunicorn
gunicorn app.main:app -w 4 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000
```

3. **Použi nginx ako reverse proxy**

4. **Zabezpeč HTTPS certifikátom (Let's Encrypt)**

### Databáza

Pre produkciu zmeň SQLite na PostgreSQL alebo MySQL:

```python
# V backend/app/db/database.py
SQLALCHEMY_DATABASE_URL = "postgresql://user:password@localhost/dbname"
```

## 📝 Príklad Kompletného Trading Bot Kódu

```python
import requests
import time
from datetime import datetime

class TradingBotIntegration:
    def __init__(self, api_url, bot_id):
        self.api_url = api_url
        self.bot_id = bot_id

    def check_if_needs_approval(self):
        """Skontroluj či bot potrebuje schválenie"""
        response = requests.get(f"{self.api_url}/bots/{self.bot_id}")
        bot = response.json()
        return bot["requires_approval"]

    def request_trade_approval(self, symbol, trade_type, price, quantity):
        """Požiadaj o schválenie obchodu"""
        data = {
            "bot_account_id": self.bot_id,
            "symbol": symbol,
            "trade_type": trade_type,
            "price": price,
            "quantity": quantity,
            "reason": "Bot dosiahol loss limit"
        }
        response = requests.post(f"{self.api_url}/approvals", json=data)
        return response.json()["id"]

    def wait_for_approval(self, approval_id, timeout=300):
        """Čakaj na schválenie"""
        start_time = time.time()
        while time.time() - start_time < timeout:
            response = requests.get(f"{self.api_url}/approvals/{approval_id}")
            approval = response.json()

            if approval["status"] == "approved":
                return True
            elif approval["status"] == "rejected":
                return False

            time.sleep(5)
        return False

    def open_position(self, symbol, position_type, entry_price, quantity):
        """Zaznamenaj otvorenú pozíciu"""
        data = {
            "bot_account_id": self.bot_id,
            "symbol": symbol,
            "type": position_type,
            "entry_price": entry_price,
            "current_price": entry_price,
            "quantity": quantity,
            "open_time": datetime.utcnow().isoformat(),
            "unrealized_profit_loss": 0.0,
            "unrealized_profit_loss_percentage": 0.0
        }
        response = requests.post(f"{self.api_url}/positions", json=data)
        return response.json()["id"]

    def update_position(self, position_id, current_price, unrealized_pl, unrealized_pl_pct):
        """Aktualizuj pozíciu"""
        data = {
            "current_price": current_price,
            "unrealized_profit_loss": unrealized_pl,
            "unrealized_profit_loss_percentage": unrealized_pl_pct
        }
        requests.put(f"{self.api_url}/positions/{position_id}", json=data)

    def close_position(self, position_id, symbol, trade_type, open_price,
                      close_price, quantity, open_time):
        """Zatvor pozíciu a zaznamenaj obchod"""
        profit_loss = (close_price - open_price) * quantity
        profit_loss_pct = ((close_price - open_price) / open_price) * 100

        trade_data = {
            "bot_account_id": self.bot_id,
            "symbol": symbol,
            "type": trade_type,
            "open_price": open_price,
            "close_price": close_price,
            "quantity": quantity,
            "open_time": open_time,
            "close_time": datetime.utcnow().isoformat(),
            "profit_loss": profit_loss,
            "profit_loss_percentage": profit_loss_pct
        }

        # Zaznamenaj trade
        requests.post(f"{self.api_url}/trades", json=trade_data)

        # Zmaž pozíciu
        requests.delete(f"{self.api_url}/positions/{position_id}")

# Použitie
bot = TradingBotIntegration("http://localhost:8000/api", "your-bot-id")

# Pred otvorením obchodu skontroluj schválenie
if bot.check_if_needs_approval():
    approval_id = bot.request_trade_approval("BTCUSDT", "buy", 45000, 0.1)
    if not bot.wait_for_approval(approval_id):
        print("Obchod zamietnutý")
        exit()

# Otvor pozíciu
position_id = bot.open_position("BTCUSDT", "long", 45000, 0.1)
print(f"Pozícia otvorená: {position_id}")

# Neskôr... aktualizuj alebo zatvor
```

## 🎨 Customizácia

### Zmena Vzhľadu Aplikácie

V `mobile_app/lib/main.dart` môžeš zmeniť tému:

```dart
theme: ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.blue,  // Zmeň farbu
    brightness: Brightness.dark,  // alebo Brightness.light
  ),
  useMaterial3: true,
),
```

### Pridanie Nového Brokera

1. V `mobile_app/lib/models/bot_account.dart`:
```dart
enum BrokerType {
  binance,
  oanda,
  kraken,  // nový
  other,
}
```

2. V `backend/app/models/models.py`:
```python
class BrokerType(str, enum.Enum):
    BINANCE = "binance"
    OANDA = "oanda"
    KRAKEN = "kraken"  # nový
    OTHER = "other"
```

## 🐛 Riešenie Problémov

### Backend sa nespustí
```bash
# Overeň že máš nainštalované všetky závislosti
pip install -r requirements.txt

# Overeď Python verziu (>=3.8)
python --version
```

### Flutter build zlyháva
```bash
# Vyčisti build cache
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Aplikácia sa nepripojí k backendu
- Skontroluj či backend beží na správnej adrese
- Pre Android emulátor použi `10.0.2.2` namiesto `localhost`
- Pre reálne zariadenie použi IP adresu počítača v rovnakej sieti

### Push notifikácie nefungujú
- Overeň že máš `google-services.json` v správnom adresári
- Skontroluj či je FCM povolené vo Firebase Console
- Overeď že aplikácia má povolenie pre notifikácie

## 📚 Ďalšie Zdroje

- [Flutter Documentation](https://flutter.dev/docs)
- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [Firebase Cloud Messaging](https://firebase.google.com/docs/cloud-messaging)
- [SQLAlchemy Documentation](https://docs.sqlalchemy.org/)

## 📄 Licencia

MIT License - Môžeš používať, upravovať a distribuovať ako chceš.

## 💬 Poznámky

- Backend používa SQLite pre jednoduchosť, pre produkciu zvážte PostgreSQL
- Firebase konfigurácia musí byť nastavená manuálne
- Pre produkciu pridaj autentifikáciu a autorizáciu
- Nezabudni zabezpečiť API endpoints v produkcii

---

Vytvorené s ❤️ pre automatizovaný trading
