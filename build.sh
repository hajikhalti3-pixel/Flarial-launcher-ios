#!/bin/bash
# Baut FlarialLite.dylib fuer iOS (arm64). Braucht einen Mac mit Xcode.
set -e

xcrun -sdk iphoneos clang \
  -dynamiclib \
  -arch arm64 \
  -miphoneos-version-min=14.0 \
  -fobjc-arc \
  -framework Foundation -framework UIKit -framework QuartzCore -framework Metal \
  -install_name @executable_path/Frameworks/FlarialLite.dylib \
  -o FlarialLite.dylib FlarialLite.m

# Ad-hoc signieren (Sideloadly / TrollStore signieren spaeter neu)
codesign -f -s - FlarialLite.dylib

echo "Fertig: FlarialLite.dylib"
