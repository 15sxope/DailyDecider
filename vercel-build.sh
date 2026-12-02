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
# Served at https://sxopelabs.com.ng/decider/ (the Sxope Labs website proxies /decider/* to this
# project with the prefix removed), so it is built with --base-href /decider/.
flutter build web --release --no-web-resources-cdn --base-href /decider/ --dart-define=WEATHER_API_KEY=$WEATHER_API_KEY

# 5. Move build files to root for Vercel to see them
mkdir -p public
cp -r build/web/* public/
