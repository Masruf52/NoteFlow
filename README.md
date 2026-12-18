# 📝 Flutter Note App

A feature-rich, modern cross-platform Note Application built with **Flutter**, **Provider**, and **Firebase** (with built-in offline/mock fallback capabilities).

---

## ✨ Features

### 🔐 Authentication
- **Email & Password Authentication**: Secure Sign-In and Sign-Up flows with form validation and password visibility toggles.
- **Sign in with Google**: One-tap Google authentication integrated with Firebase Auth.
- **Session Persistence**: Automatic routing gateway keeping users logged in across sessions.

### 📝 Note Management (CRUD)
- **Create & Edit**: Rich note creation with titles, multiline content, and custom pastel background colors.
- **Read & View**: Toggle between responsive 2-column Grid view and List view.
- **Delete & Trash Bin**: Soft-delete notes into a Recycle Bin with instant undo snackbars, note restoration, and permanent empty trash option.
- **Archive System**: Hide completed or inactive notes under Archived Notes.

### 📌 Organization & Discovery
- **Pinning**: Pin critical notes to top of the dashboard under the `PINNED` section.
- **Favorites**: Star favorite notes for fast access via the Favorites drawer tab.
- **Category Tags**: Tag notes with `General`, `Personal`, `Work`, `Ideas`, or `Study`.
- **Search & Filters**: Real-time search filtering across title & content, plus category chip filters and color palette filters.
- **Multi-Criteria Sorting**: Sort notes by:
  - Date Updated (Newest First)
  - Date Updated (Oldest First)
  - Title (A - Z)
  - Title (Z - A)

### 📊 Editor & Customization
- **Writing Statistics**: Real-time word count and character count statistics displayed in the editor toolbar.
- **Theme Support**: Seamless Dark Mode and Light Mode switching powered by Material 3.

---

## 🏗️ Project Architecture

```text
lib/
├── models/
│   ├── note.dart                # Note data model with JSON serialization
│   └── user_model.dart          # User authentication data model
├── services/
│   ├── auth_service.dart        # Authentication service (Firebase Auth & Google Sign-In)
│   └── notes_service.dart       # Firestore database CRUD service with fallback
├── providers/
│   ├── auth_provider.dart       # Auth session & user state management
│   ├── notes_provider.dart      # Notes state, filtering, sorting, & CRUD dispatching
│   └── theme_provider.dart      # Dark/Light theme mode state management
├── widgets/
│   ├── custom_text_field.dart   # Reusable input field with validation
│   ├── google_sign_in_button.dart # Custom Google Sign-In action button
│   └── note_card.dart           # Responsive note card with categories & action buttons
├── screens/
│   ├── login_screen.dart        # Email & Google Sign-In screen
│   ├── signup_screen.dart       # Account creation screen
│   ├── notes_list_screen.dart   # Dashboard with search, drawer, grid/list, & filters
│   └── note_detail_screen.dart # Note editor screen with color palette & stats
└── main.dart                    # App initialization, Providers scope, & routing
```

---

## 🛠️ Tech Stack & Packages

- **Framework**: [Flutter](https://flutter.dev/) (Dart)
- **State Management**: [Provider](https://pub.dev/packages/provider)
- **Authentication**: `firebase_auth`, `google_sign_in`
- **Database**: `cloud_firestore`
- **Formatting**: `intl`
- **Design System**: Material 3

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.13.0 or higher)
- [Dart SDK](https://dart.dev/get-dart)
- Android Studio / VS Code

### Installation

1. **Clone the repository**:
   ```bash
   git clone https://github.com/your-username/note_app.git
   cd note_app
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run the app**:
   ```bash
   flutter run
   ```

---

## ⚙️ Firebase Setup (Optional)

The app includes an automatic fallback service so it runs out-of-the-box in developer mode. To link your own live Firebase backend:

1. Create a Firebase Project at [Firebase Console](https://console.firebase.google.com/).
2. Add an Android app (`com.masruf.note_app`) and download `google-services.json` to `android/app/`.
3. Enable **Authentication** (Email/Password & Google) and **Cloud Firestore Database**.
4. Run `flutter run`.

---

## 📄 License

This project is licensed under the MIT License.
