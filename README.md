# Penny Bloom 🌸

Penny Bloom is a modern, intuitive, and psychology-driven personal finance management application built with Flutter and Firebase. It empowers users to track their income, manage expenses, set budgets, and achieve savings goals with a beautiful, peach-and-cream aesthetic.

## ✨ Features

### 💰 Transaction Management
- **Psychology-Driven Entry**: Separate Green (+) and Red (-) buttons for intuitive Income and Expense logging.
- **Full CRUD Support**: Add, Edit, and Delete transactions with ease.
- **PKR Currency**: All financial data is displayed in Pakistan Rupees (Rs).
- **Categorization**: Group your spending into categories like Food, Transport, Shopping, and more.

### 📊 Dashboard & Analytics
- **At-a-Glance Summary**: View your Total Balance, Monthly Income, Expenses, and total Savings in a 2x2 grid.
- **Spending Analysis**: Interactive donut chart with category-wise breakdown and percentage indicators.
- **Monthly Filtering**: Integrated calendar to view and analyze financial data for specific months.

### 🎯 Budgeting & Goals
- **Category Budgets**: Set and edit monthly spending limits for different categories.
- **Savings Goals**: Create goals (e.g., "Vacation", "New Car") and track progress with visual progress bars.
- **Savings Tracking**: Manually add savings to specific goals to see your progress update in real-time.

### 📈 Financial Reports
- **Visual Insights**: Detailed pie charts for spending patterns and bar graphs for Income vs. Expense comparisons.
- **Time-Based Filtering**: Filter reports by "This Week" or "This Month".

### 🔐 Security & Profile
- **Firebase Authentication**: Secure login and sign-up flow.
- **Persistent Login**: Stay logged in even after closing the app.
- **User Profile**: Customize your profile with your name and phone number.

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev/)
- **Backend**: [Firebase](https://firebase.google.com/) (Authentication & Cloud Firestore)
- **State Management**: [Provider](https://pub.dev/packages/provider)
- **Charts**: [fl_chart](https://pub.dev/packages/fl_chart)
- **Utilities**: `intl`, `image_picker`

## 🚀 Getting Started

### Prerequisites
- Flutter SDK installed.
- Android Studio / VS Code.
- A Firebase project set up.

### Setup
1. **Clone the repository**:
   ```bash
   git clone https://github.com/yourusername/penny_bloom2.git
   ```
2. **Install dependencies**:
   ```bash
   flutter pub get
   ```
3. **Firebase Configuration**:
   - Place your `google-services.json` in `android/app/`.
   - Ensure Firestore rules are set to allow authenticated users access to their own data:
     ```javascript
     match /users/{userId}/{document=**} {
       allow read, write: if request.auth != null && request.auth.uid == userId;
     }
     ```
4. **Run the app**:
   ```bash
   flutter run
   ```

## 🎨 Design Inspiration
The UI is inspired by modern fintech aesthetics, focusing on soft pastel colors (Peach, Mint, Rose) to reduce financial stress and provide a delightful user experience.

## 📄 License
This project is licensed under the MIT License - see the LICENSE file for details.
