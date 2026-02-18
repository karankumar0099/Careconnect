# MongoDB Setup Instructions

## 1. Update Connection String
Open `lib/core/services/mongo_service.dart` and locate the following line:

```dart
static const String _connString = "mongodb+srv://careconnect:<db_password>@cluster0.fpsv2nz.mongodb.net/careconnect?retryWrites=true&w=majority";
```

**Replace `<db_password>` with your actual MongoDB database password.**

## 2. Whitelist IP Address
To verify your connection, ensure your IP address is whitelisted in MongoDB Atlas:
1. Go to **MongoDB Atlas Dashboard** > **Network Access**.
2. Click **Add IP Address**.
3. Select **Allow Access from Anywhere** (0.0.0.0/0) for testing, or add your current IP.

## 3. Run the App
Run the following command in your terminal:

```bash
flutter run -d windows
```
