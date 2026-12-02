# The Daily Decider 🚀

A 3-in-1 utility mobile application built with Flutter.

## Features
- **Should I Buy This?**: Monthly salary-based purchase calculator.
- **Is It Raining?**: Real-time binary weather checker using OpenWeatherMap API.
- **Decision Coin**: 3D-animated 50/50 randomizer with haptic feedback.

## Tech Stack
- **Framework**: Flutter
- **State Management**: StatefulWidget
- **Theme**: Custom brand colors (#0A0630, #412ECE, #F9EFE8)
- **Deployment**: Optimized for Vercel

## Local Setup

### 1. API Configuration
Since the API key is hidden for security, you need to create a `config.json` file in the root directory:
```json
{
  "WEATHER_API_KEY": "your_api_key_here"
}
```

### 2. Run the App
Run with the following command to inject the API key:
```bash
flutter run --dart-define-from-file=config.json
```

## Vercel Deployment
The app is served at `https://sxopelabs.com.ng/decider/`, so it is built with `--base-href /decider/`.
Note: the weather key is compiled into the web app and is visible to anyone who opens it, so use a free-tier key and restrict it in the OpenWeatherMap dashboard.

To deploy this project to Vercel:
1. Set an environment variable in Vercel: `WEATHER_API_KEY`.
2. Override the **Build Command** in Vercel settings:
   ```bash
   flutter build web --release --no-web-resources-cdn --base-href /decider/ --dart-define=WEATHER_API_KEY=$WEATHER_API_KEY
   ```

---
Built by **Sxope Labs**
