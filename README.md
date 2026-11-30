<div align="center">

<br>

 <img src="assets/screenshots/main.png" width="140"/>

# Cal AI

**AI-Powered Calorie Tracker for Android & iOS**

Track what you eat. Understand your nutrition. Powered by AI.

<br>

![Flutter](https://img.shields.io/badge/Flutter-3.0+-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?style=flat-square&logo=dart&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-10B981?style=flat-square)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey?style=flat-square)

<br>

</div>

---

## Overview

Cal AI is a Flutter mobile app that uses artificial intelligence to make calorie tracking effortless. Photograph your meal, and Cal AI instantly estimates nutritional information — no manual logging required.

---

## Screenshots

<table>
  <tr>
    <th align="center">Onboarding</th>
    <th align="center">Calorie Log & Tracking</th>
  </tr>
  <tr>
    <td align="center">
      <img src="assets/screenshots/o1.png" width="140"/>
      <img src="assets/screenshots/o2.png" width="140"/>
      <img src="assets/screenshots/o3.png" width="140"/>
      <br/>
      <img src="assets/screenshots/o4.png" width="140"/>
      <img src="assets/screenshots/o5.png" width="140"/>
      <img src="assets/screenshots/o6.png" width="140"/>
    </td>
    <td align="center">
      <img src="assets/screenshots/h1.png" width="140"/>
      <img src="assets/screenshots/h2.png" width="140"/>
      <br/>
      <img src="assets/screenshots/h3.png" width="140"/>
      <img src="assets/screenshots/h4.png" width="140"/>
    </td>
  </tr>
</table>

---

## Features

| Feature                     | Description                                                                                 |
| --------------------------- | ------------------------------------------------------------------------------------------- |
| **AI Meal Recognition**     | Snap a photo of your food — Cal AI identifies the item and estimates calories automatically |
| **Daily Calorie Dashboard** | Clean summary of your daily intake vs your personal calorie goal                            |
| **Macro Breakdown**         | Track proteins, carbohydrates, and fats alongside total calories                            |
| **Meal History Log**        | Full history of logged meals with timestamps and nutritional details                        |
| **Personalized Goals**      | Set custom calorie and macro targets based on your health goals                             |
| **Nutritional Insights**    | AI-generated tips based on your eating patterns                                             |
| **Lightweight & Fast**      | Smooth, native experience on both Android and iOS                                           |

---

## Tech Stack

| Layer            | Technology         |
| ---------------- | ------------------ |
| Framework        | Flutter (Dart)     |
| AI / NLP         | Vietnamese food model (on-device, in progress) |
| State Management | Cubit              |
| Local Storage    | Shared Preferences |
| UI Components    | Material Design 3  |

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) v3.0 or higher
- [Dart](https://dart.dev/get-dart) — bundled with Flutter

### Installation

**1. Clone the repository**

```bash
git clone https://github.com/junaidjamel/cal_scanner
```

**2. Install dependencies**

```bash
flutter pub get
```

**4. Run the app**

```bash
flutter run
```

---

## Project Structure

```
cal-ai/
├── lib/
│   ├── main.dart           # App entry point
│   ├── screens/            # UI screens
│   ├── widgets/            # Reusable UI components
│   ├── models/             # Data models
│   ├── services/           # API & AI services
│   └── utils/              # Helper functions
├── assets/
│   └── images/             # App images & icons
├── test/                   # Unit & widget tests
├── pubspec.yaml            # Dependencies
└── README.md
```

---

## Contributing

Contributions are welcome. To get started:

1. Fork the repository
2. Create a new branch — `git checkout -b feature/your-feature-name`
3. Commit your changes — `git commit -m 'Add some feature'`
4. Push to the branch — `git push origin feature/your-feature-name`
5. Open a Pull Request

---

## License

This project is licensed under the [MIT License](LICENSE).

---

## Author

**Junaid Jamel**

- Email: junaidsupercoder@gmail.com
- LinkedIn: [linkedin.com/in/junaid-jamel](https://www.linkedin.com/in/junaid-jamel/)
  
- If you liked the repo then kindly support it by giving it a star ⭐!



---

<div align="center">
<sub>Built with Flutter &mdash; Cal AI &copy; Junaid Jamel</sub>
</div>


## Vietnamese Food AI (offline)

The `viet-hoa` branch is moving to an on-device Vietnamese food classifier.
Training code and the Cloudflare R2 model-distribution Worker are in `ml/` and
`cloudflare/worker/`. No provider API key is required or embedded in the APK.

The first training baseline uses the HoagMin Vietnamese Street Food dataset
(CC BY 4.0, attribution required). The model is not yet published; until a
validated model is trained and uploaded, food scanning displays a clear
"model not yet released" message rather than calling a paid AI API.

See [ml/README.md](ml/README.md) and [Cloudflare Worker setup](cloudflare/worker/README.md).
