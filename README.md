# 📇 Lexicon Pro — Business Card Scanner & Contact Sync

A sophisticated Flutter application that uses **Google Vertex AI** (via Firebase AI Logic) to instantly scan physical business cards, extract structured contact data using OCR intelligence, and export directly to the native iOS/Android address book.

---

## 📲 Download Release APK
Get the latest pre-compiled Android release: [Download Lexicon Pro APK](https://drive.google.com/file/d/14GHMXOmrovO1GLeqyj786C1f4p3PnyAw/view?usp=sharing)

---

## 💡 Why Lexicon Pro?

Manually entering contact information from physical business cards is time-consuming, tedious, and prone to human error. **Lexicon Pro** was introduced to solve this bottleneck by combining advanced AI-powered text recognition with seamless native mobile integration:
* **Automated Data Capture:** Instantly extracts all key metadata (Name, Job Title, Company, Emails, Phones, Websites, Addresses, and Notes) from a single photo.
* **Intelligent Structure Mapping:** Leverages Google Vertex AI to parse unstructured text into highly accurate JSON objects.
* **Direct Sync:** Connects to native iOS and Android address books with formatting validations, allowing users to save card contacts directly to their phone directories in one tap.
* **Enterprise Security:** Supports a secure backend proxy flow to protect cloud keys, ensuring sensitive credentials are never stored in the compiled mobile binary.

---

## 🎬 Working Demos
Watch the app in action:
* [Demo Video 1](https://drive.google.com/file/d/1rOzXZX9onRH-oOe3HH2GlP-4QhZmhsdg/view?usp=sharing)
* [Demo Video 2](https://drive.google.com/file/d/1Hy-fuTkE260ss_6Va-c2QMozCAxtpXZZ/view?usp=sharing)

---

## ✨ Features

- 📸 **Live Camera Preview** — Real-time camera feed with a golden alignment guide frame
- 🤖 **AI Extraction** — Powered by Vertex AI for fast, accurate OCR parsing
- 🔐 **Secure Proxy Mode** — Route AI calls through your own backend to protect API keys
- ✏️ **Edit Before Saving** — Review and correct extracted fields in an inline bottom sheet
- 📱 **Native Contact Export** — Saves directly to the device's address book (iOS & Android)
- 🌐 **Cross-Platform** — Supports Android, iOS, macOS, Linux, Windows & Web

---

## 🛠️ Tech Stack

| Layer            | Technology                          |
|------------------|-------------------------------------|
| Framework        | Flutter 3.x (Dart ≥3.0)            |
| AI / OCR         | Firebase AI Logic (`firebase_ai`)   |
| Camera           | `camera` plugin                     |
| Contacts         | `flutter_contacts`                  |
| Permissions      | `permission_handler`                |
| Networking       | `http` (for secure proxy mode)      |
| Backend Proxy    | Node.js / Express (self-hosted)     |

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) ≥ 3.0.0
- A Firebase project with **Firebase AI Logic** (Vertex AI) enabled
- Android Studio / Xcode for running on device/emulator

### 1. Clone the Repository

```bash
git clone https://github.com/your-username/contact_scanner.git
cd contact_scanner
```

### 2. Firebase Setup

1. Go to the [Firebase Console](https://console.firebase.google.com/) and create a project.
2. Enable **Firebase AI Logic** (Vertex AI API) in your project.
3. Register your Android and/or iOS app inside the Firebase console.
4. Download the generated config files:
   - Android: `google-services.json` → place in `android/app/`
   - iOS: `GoogleService-Info.plist` → place in `ios/Runner/`

> ⚠️ **Never commit** `google-services.json` or `GoogleService-Info.plist` to version control. They are already excluded by `.gitignore`.

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Configure the Scan Mode

Open `lib/main.dart` and choose your preferred method:

```dart
// Set to true for production (recommended — keeps API keys off the device)
final bool _useSecureProxyBackend = true;
```

**Mode A — Secure Proxy (Recommended for Production):**

Set `_useSecureProxyBackend = true` and update the backend URL:

```dart
Uri.parse('https://YOUR_BACKEND_URL/api/scan-card'),
```

Deploy a simple Express proxy that forwards the image to the AI backend. This prevents your API key from being extracted from the app binary.

**Mode B — Direct Firebase AI (Great for Development):**

Set `_useSecureProxyBackend = false`. The app calls the AI model directly using Firebase AI Logic. Ensure Firebase is fully configured before using this mode.

### 5. Platform Permissions

#### Android
Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_CONTACTS" />
<uses-permission android:name="android.permission.WRITE_CONTACTS" />
<uses-permission android:name="android.permission.INTERNET" />
```

#### iOS
Add to `ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>Used to scan business cards</string>
<key>NSContactsUsageDescription</key>
<string>Used to save scanned contacts to your address book</string>
```

### 6. Run the App

```bash
flutter run
```

---

## 📐 Architecture

```
lib/
119: └── main.dart           # App entry point, Firebase init, camera setup
120:     ├── MyApp           # MaterialApp with dark gold theme
121:     └── BusinessCardScannerScreen
122:         ├── _captureAndAnalyze()     # Captures image & calls AI backend
123:         ├── _saveToPhoneContacts()   # Exports to native address book
124:         └── _showEditSaveDialog()    # Review/edit bottom sheet
```

---

## 🔒 Security Best Practices

- **Use Proxy Mode in production** (`_useSecureProxyBackend = true`) to avoid embedding Firebase credentials in the app binary.
- Keep `google-services.json` and `GoogleService-Info.plist` out of version control (handled by `.gitignore`).
- Rotate Firebase API keys regularly and apply App Check for additional protection.

---

## 📦 Dependencies

```yaml
camera: ^0.10.5+5
firebase_core: ^4.9.0
firebase_ai: ^3.12.1
flutter_contacts: ^1.1.9
permission_handler: ^11.0.1
share_plus: ^7.2.1
path_provider: ^2.1.1
uuid: ^4.3.3
intl: ^0.19.0
http: ^1.2.1
```

---

## 🤝 Contributing

Pull requests are welcome! For major changes, please open an issue first to discuss what you'd like to change.

---

## 📄 License

This project is licensed under the **MIT License**. See the [LICENSE](LICENSE) file for details.
