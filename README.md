# OwnWallet

**A clean, lightweight Personal Finance & Subscription Tracker built with Flutter, BLoC (Cubit), and Hive.**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![State Management](https://img.shields.io/badge/State-flutter__bloc%20(Cubit)-0066FF)](https://pub.dev/packages/flutter_bloc)
[![Local Storage](https://img.shields.io/badge/Storage-Hive%20Offline--First-FFA000)](https://pub.dev/packages/hive_flutter)

OwnWallet is an offline-first mobile finance app inspired by modern fintech experiences like **Revolut** and **Wise**. It combines daily expense/income tracking, a recurring subscription manager with 1-tap auto-expense syncing, interactive analytics charts, multi-currency conversion, and native CSV/PDF financial report exports.

---

## Features

- **Sleek Fintech Dashboard (Light & Dark Mode)**
  - `Plus Jakarta Sans` & `Inter` typography, rounded `20px` cards, soft diffused shadows, and pastel category accents.
  - Quick currency switcher pill (`AZN` / `USD` / `EUR`) that dynamically recalculates all balances, budgets, and charts.
  - Animated **Monthly Budget Progress Bar** tracking spent vs. limit, remaining balance, and over-budget warnings.
  - **Upcoming Renewals** horizontal carousel (next 7 days) with a 1-tap **Pay Now** button.
  - Date-grouped **Recent Transactions** with category filter chips, swipe-to-delete, and **Undo** snackbar.
  - Fast modal bottom sheet via FAB to log expenses or income with full validation.
- **Subscription Tracker & Auto-Expense Sync**
  - **Total Monthly Recurring Spend** & **Yearly Projection** summary card (automatically converts yearly plans to monthly equivalents).
  - Active & paused subscription cards with service avatar, billing cycle badge, countdown warning highlight (`<= 3 days`), and pause/resume toggle switch.
  - 1-tap **Quick Templates** (`Netflix`, `Spotify`, `iCloud`, `YouTube Premium`, `ChatGPT`, `Gym`) for effortless entry.
  - Clicking **Pay Now** automatically logs a matching expense in `FinanceCubit` and advances `nextBillingDate` (including end-of-month clamping like `Jan 31 -> Feb 28`).
- **Interactive Analytics & Native Exports**
  - **Interactive Donut Chart** (`fl_chart`) showing category spending breakdown (including active monthly subscriptions) with touch animations.
  - **Weekly Spending Bar Chart** (`fl_chart`) comparing `W1`–`W4` expenses for any selected month.
  - **CSV & Styled PDF Financial Reports** generated via `csv` and `pdf` packages and shared natively via `share_plus`.
- **Customizable Settings & Demo Mode**
  - Primary currency selection (`AZN`, `USD`, `EUR`), monthly budget limit editor, manual exchange-rate adjustment with reset, theme mode switcher (`System` / `Light` / `Dark`), and a 1-tap **Load Sample Data** button for instant testing.

---

## Architecture

OwnWallet follows a **Feature-First Clean Architecture** with strict layer separation (`data` stays pure Dart with zero Flutter UI imports):

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/        # Colors, design tokens, category visuals
│   ├── models/           # Finance enums (AppCurrency, TransactionCategory, BillingCycle) & BudgetSettings
│   ├── settings/         # SettingsCubit & SettingsState
│   ├── storage/          # LocalStorageService (Hive CRUD) & SampleDataService
│   ├── theme/            # Revolut/Wise-inspired AppTheme & OwnWalletThemeExtension
│   ├── utils/            # CurrencyFormatter, AppDateUtils, ColorUtils, HiveInitializer
│   └── widgets/          # OwnWalletCard, OwnBottomNavBar, BudgetLimitDialog, CategoryChipSelector, CurrencyDropdown
└── features/
    ├── transactions/
    │   ├── data/models/  # TransactionModel + manual Hive TypeAdapter
    │   ├── logic/        # FinanceCubit & FinanceState
    │   └── presentation/ # Home Dashboard, Budget Card, Renewals Carousel, Grouped List, Add Sheet
    ├── subscriptions/
    │   ├── data/models/  # SubscriptionModel + manual Hive TypeAdapter
    │   ├── logic/        # SubscriptionCubit & SubscriptionState
    │   └── presentation/ # SubscriptionsPage, Summary Card, Subscription Card, Templates & Add/Edit Sheet
    ├── analytics/
    │   ├── data/         # ExportHelper (CSV + PDF report generation & share_plus)
    │   └── presentation/ # AnalyticsPage, CategoryDonutChart, WeeklySpendingBarChart
    └── settings/
        └── presentation/ # SettingsPage (Currency, Budget, Theme, Exchange Rates, Demo Data)
```

---

## Tech Stack

| Layer | Technology |
| :--- | :--- |
| **Framework** | Flutter & Dart 3 |
| **State Management** | `flutter_bloc` (Cubit) + `equatable` |
| **Local Persistence** | `hive_flutter` (manual `TypeAdapter`s, zero codegen overhead) |
| **Data Visualization** | `fl_chart` (interactive Donut & Weekly Bar charts) |
| **Export & Sharing** | `csv`, `pdf`, `path_provider`, `share_plus` |
| **Typography & Formatting** | `google_fonts` (`Plus Jakarta Sans` & `Inter`), `intl` |

---

## Screenshots

| Home Dashboard (Light) | Home Dashboard (Dark) | Subscriptions | Analytics & Export |
| :---: | :---: | :---: | :---: |
| ![Dashboard Light](docs/screenshots/dashboard_light.png) | ![Dashboard Dark](docs/screenshots/dashboard_dark.png) | ![Subscriptions](docs/screenshots/subscriptions.png) | ![Analytics](docs/screenshots/analytics.png) |

> *Tip: Run the app, tap **Settings -> Load Sample Data**, and capture device screenshots into `docs/screenshots/` to populate the gallery above.*

---

## Getting Started

### Prerequisites
- Flutter SDK (3.x+)
- Dart SDK (3.x+)

### Setup & Run
```bash
# 1. Clone the repository
git clone https://github.com/MaharramovZiya/ownwallet.git
cd ownwallet

# 2. Install dependencies
flutter pub get

# 3. Run static analysis and tests
flutter analyze
flutter test

# 4. Run on a connected device or emulator
flutter run
```

### Build Release APK (Android)
```bash
flutter build apk --release
```

---

## License

This project is open-source and available under the [MIT License](LICENSE).
