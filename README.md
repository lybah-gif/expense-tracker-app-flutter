# Penny Bloom 🌸

[![Flutter](https://img.shields.io/badge/Flutter-v3.10.7-blue.svg)](https://flutter.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-Backend-orange.svg)](https://firebase.google.com/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

**Penny Bloom** is a modern, intuitive, and psychology-driven personal finance management application built with Flutter and Firebase. It empowers users to track their income, manage expenses, set budgets, and achieve savings goals with a beautiful, peach-and-cream aesthetic designed to reduce financial stress.

---

## ✨ Features

### 💰 Transaction Management
- **Psychology-Driven Entry**: Dedicated Income and Expense logging buttons for intuitive tracking.
- **Full CRUD Support**: Add, view, edit, and delete transactions.
- **PKR Currency Support**: Default support for Pakistan Rupees (Rs).
- **Categorization**: Organize spending into predefined categories like Food, Transport, Shopping, etc.

### 📊 Dashboard & Analytics
- **Financial Summary**: 2x2 grid displaying Total Balance, Monthly Income, Expenses, and total Savings.
- **Spending Analysis**: Interactive donut charts providing category-wise breakdowns.
- **Monthly Filtering**: Calendar integration to analyze data for specific time periods.

### 🎯 Budgeting & Goals
- **Budget Tracking**: Set and monitor monthly spending limits for various categories.
- **Savings Goals**: Create visual goals (e.g., "Emergency Fund", "Vacation") and track progress in real-time.

### 📈 Financial Reports
- **Visual Insights**: Detailed pie charts and bar graphs for comprehensive spending pattern analysis.
- **Flexible Filtering**: View reports for specific weeks, months, or custom ranges.

### 🔐 Security & User Management
- **Firebase Authentication**: Secure sign-up/login flow.
- **Profile Customization**: Manage personal details and profile information.
- **Data Persistence**: Real-time synchronization with Cloud Firestore.

---

## 🏗️ Project Architecture

The project follows the **MVVM (Model-View-ViewModel)** architectural pattern to ensure separation of concerns, scalability, and maintainability.

- **Models**: Data classes representing Transactions, Users, Budgets, and Goals.
- **Views (Screens)**: UI components built with Jetpack Compose-like declarative Flutter widgets.
- **ViewModels**: Business logic and state management using the **Provider** package.
- **Services**: Abstracted data handling for Firebase and local storage.

### Folder Structure
```text
lib/
├── models/         # Data models
├── screens/        # UI Screens (organized by feature)
├── services/       # Firebase and other external services
├── viewmodels/     # State management logic (Provider)
├── utils/          # Constants, themes, and helper functions
├── widgets/        # Reusable UI components
└── main.dart       # Application entry point
```

---

## 🛠️ Tech Stack

- **Frontend**: [Flutter](https://flutter.dev/) (Dart)
- **Backend**: [Firebase Auth](https://firebase.google.com/products/auth), [Cloud Firestore](https://firebase.google.com/products/firestore)
- **State Management**: [Provider](https://pub.dev/packages/provider)
- **Data Visualization**: [fl_chart](https://pub.dev/packages/fl_chart)
- **Utils**: `intl`, `image_picker`, `firebase_core`

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed.
- Android Studio / VS Code with Flutter extensions.
- A Firebase project created in the [Firebase Console](https://console.firebase.google.com/).

### Installation
1. **Clone the repository**:
   ```bash
   git clone https://github.com/yourusername/penny_bloom2.git
   cd penny_bloom2
   ```

2. **Setup Firebase**:
   - Download `google-services.json` from Firebase and place it in `android/app/`.
   - Download `GoogleService-Info.plist` and place it in `ios/Runner/`.

3. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

4. **Run the Application**:
   ```bash
   flutter run
   ```

---

## 🎨 Design System
The UI focuses on soft pastel colors (Peach, Mint, Rose) to create a calming environment for financial planning. Theme constants can be found in `lib/utils/app_theme.dart`.

## 📄 License
This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
