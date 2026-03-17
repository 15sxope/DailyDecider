#!/bin/bash

# 1. Download Flutter SDK
if [ ! -d "flutter" ]; then
  git clone https://github.com/flutter/flutter.git -b stable
fi

# 2. Add Flutter to PATH
export PATH="$PATH:`pwd`/flutter/bin"

# 3. Pre-download Flutter dependencies
flutter doctor

# 4. Build the project
flutter build web --release --dart-define=WEATHER_API_KEY=$WEATHER_API_KEY

# 5. Move build files to root for Vercel to see them
mkdir -p public
cp -r build/web/* public/
