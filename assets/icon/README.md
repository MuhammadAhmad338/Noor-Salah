# App Icon Assets

This directory contains the app icon files for NoorSalah.

## Icon Design

The app icon should feature:
- **Background**: Forest green (#0C3328)
- **Foreground**: Golden mosque icon (#C6A035)
- **Style**: Clean, minimalist, modern

## Quick Start

For now, the app uses the default Flutter icon. To customize:

### Option 1: Use icon_placeholder.dart (Easiest)
1. Run: `flutter run -d macos assets/icon/icon_placeholder.dart`
2. Take a screenshot of the displayed icon
3. Crop to 1024x1024 pixels
4. Save as `icon.png` in this directory
5. Add `flutter_launcher_icons` to pubspec.yaml and run the generator

### Option 2: Using Online Tools
1. Visit https://appicon.co or https://icon.kitchen
2. Create a design with the colors specified above
3. Download the generated icon set
4. Replace the files in this directory

### Option 3: Manual Design
Create icons using design tools like:
- Figma
- Adobe Illustrator
- Canva
- GIMP

Ensure:
- PNG format
- 1024x1024 pixels for base icon
- Forest green background (#0C3328)
- Gold mosque symbol (#C6A035)

## Current Status
- `icon.png` is the source asset (forest green + gold mosque)
- Run `dart run flutter_launcher_icons` after changing `icon.png`
