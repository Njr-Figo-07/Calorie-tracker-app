# FitTrack — Calorie & Protein Tracker

A clean, offline-first Flutter app for tracking your daily calorie and protein intake. Built for simplicity, no account required, no internet connection needed, all your data stays on your device.

---

## Features

### Today's Dashboard
- Visual calorie ring showing calories eaten, remaining, and goal at a glance
- Turns red automatically when you go over your daily goal
- Protein progress bar with real-time totals
- Meals organized into **Breakfast**, **Lunch**, **Dinner**, and **Snacks** sections
- Swipe left on any entry to delete it
- Pull to refresh

### Meal Library
- Create a personal library of meals with custom name, calories, protein, and serving unit
- Search meals instantly by name
- Edit or delete meals at any time (past log entries are preserved)
- Reuse meals every day without re-entering data

### Logging
- Log any meal from your library with a custom serving size
- Supports fractional servings (e.g. 0.5, 1.5)

### History
- 30-day history with per-day calorie and protein breakdowns
- Recent average summary card (average calories and protein per day)
- Visual progress bars for each day against your goals
- Over-goal days highlighted in red

### Goals
- Set a custom daily calorie and protein goal at any time
- Goals persist across sessions

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Material 3) |
| State management | Provider |
| Local database | SQLite via `sqflite` |
| Preferences | `shared_preferences` |
| Date formatting | `intl` |

---

## Project Structure

```
lib/
├── database/
│   └── db_helper.dart        # SQLite setup, all queries
├── models/
│   ├── meal.dart             # Meal data model
│   └── log_entry.dart        # Log entry data model
├── providers/
│   └── tracker_provider.dart # App state & business logic
├── screens/
│   ├── home_screen.dart      # Today's dashboard
│   ├── meals_screen.dart     # Meal library
│   ├── add_edit_meal_screen.dart
│   ├── log_meal_screen.dart
│   └── history_screen.dart   # 30-day history
├── theme.dart                # App-wide colors and theme
└── main.dart
```

---

## Data & Privacy

All data is stored **locally on your device** using SQLite. Nothing is sent to any server. No account, no cloud, no tracking.

- Meal library → `meals` table
- Daily food logs → `log_entries` table
- Daily goals → `shared_preferences`

---

## Getting Started

### Prerequisites
- Flutter SDK `^3.10.0`
- Dart SDK `^3.0.0`

### Run locally

```bash
# Clone the repo
git clone https://github.com/YOUR_USERNAME/calorie-tracker.git
cd calorie-tracker

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### Build for Android

```bash
flutter build apk --release
```

---

## Screenshots

> Coming soon

---

## License

This project is open source and available under the [MIT License](LICENSE).
