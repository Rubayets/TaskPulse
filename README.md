# TaskPulse 🚀

A beautifully crafted, distraction-free habit tracker, Pomodoro timer, and daily reflection journal built with Flutter. 

TaskPulse is designed to help you build momentum. It combines the power of visual streaks (heatmaps) with focused time-blocking (Pomodoros) and daily mindfulness (journaling), all protected by a secure offline PIN lock.

## ✨ Features

*   ✅ **Habit Tracking:** Set daily or weekly habits, track your target completions, and build satisfying streaks.
*   🍅 **Integrated Focus Timer:** Launch a distraction-free Pomodoro timer directly from any habit card. Fully customizable focus durations.
*   🔥 **Activity Heatmap:** Visualize your productivity over time with a beautiful calendar heatmap in your Overview tab.
*   📖 **Daily Reflection Journal:** A built-in daily diary with a smart 150-word limit to keep your reflections concise and meaningful. Includes a chronological history feed.
*   🔒 **Secure App Lock:** Protect your personal data with a custom-built 4-digit PIN lock screen that automatically intercepts app launches.
*   🎨 **Premium Dark UI:** A gorgeous deep violet and vibrant pink gradient aesthetic.
*   💾 **100% Offline:** Total privacy. All habits, journals, and settings are persisted locally on your device.

## 🛠 Tech Stack

*   **Framework:** [Flutter](https://flutter.dev/)
*   **Language:** Dart
*   **State Management:** `provider`
*   **Local Storage:** `shared_preferences`
*   **UI Components:** `flutter_heatmap_calendar`, `google_fonts`

## 🚀 Getting Started

### Prerequisites
*   Flutter SDK (v3.0.0 or higher)
*   Dart SDK

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/task_pulse.git
   ```
2. Navigate to the project directory:
   ```bash
   cd task_pulse
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run the app:
   ```bash
   flutter run
   ```

## 📂 Project Structure

*   `lib/models/` - Core data structures (e.g., Habit definitions)
*   `lib/providers/` - State management logic (`HabitProvider`, `JournalProvider`)
*   `lib/screens/` - App pages (Dashboard, Focus Timer, Journal, Settings, PIN Lock)
*   `lib/services/` - Local persistence layer (`StorageService`)
*   `lib/widgets/` - Reusable UI components (HabitCard, Custom Keypad, etc.)

## 🤝 Contributing
Pull requests are welcome! If you'd like to add a feature or fix a bug, please fork the repository and create a descriptive PR.

## 📄 License
This project is open-source and available under the [MIT License](LICENSE).

## Screenshots

![Daily Tasks](./assets/Tasks.png)

![Adding or Edit Task](./assets/EditTask.png)

![Settings](./assets/Settings.png)

![Focus Timer](./assets/Focus.png)

![Daily Journal and Viewing](./assets/DailyJournal.png)

![Overview monthly](./assets/OverviewMonthly.png)

![Summary daily](./assets/DailySummary.png)

![Disabling Password](./assets/PasswordDisable.png)



https://github.com/user-attachments/assets/b811f6b4-ece3-4822-a260-38722709f036













