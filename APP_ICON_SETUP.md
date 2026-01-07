# SnapLog App Icon Setup Guide

## Quick Setup

I've configured the app to use custom icons. Follow these steps to add your icon:

### Step 1: Create Your Icon Image

You need to create **1024x1024 pixels PNG** image for your app icon. The icon should represent SnapLog (worklog/camera/assignment theme).

**Recommended design:**
- A camera or assignment icon
- Blue/Green color scheme (matching app theme: #4355F6)
- Simple, clear design that works at small sizes
- PNG format with transparent background

### Step 2: Add Icon Files

Place your icon files in the `assets/icon/` directory:

1. **Main Icon** (`app_icon.png`): 1024x1024 px
   - This will be used for iOS and standard Android icons
   
2. **Adaptive Icon Foreground** (`app_icon_foreground.png`): 1024x1024 px
   - For Android 8.0+ adaptive icons
   - Should be the icon design only (no background)
   - Transparent PNG recommended
   - Keep important content in the center (safe zone: ~66% of image)

**You can use the same image for both if you want a simple setup.**

### Step 3: Install Dependencies

Run this command in the terminal:

```bash
flutter pub get
```

### Step 4: Generate Icon Files

Run this command to automatically generate all required icon sizes:

```bash
flutter pub run flutter_launcher_icons
```

This will create:
- iOS icons in `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
- Android icons in `android/app/src/main/res/mipmap-*/`
- Adaptive icons for Android 8.0+

### Step 5: Verify and Build

1. Check that icons were generated successfully
2. Run your app: `flutter run`
3. Check the app icon on your home screen

## Quick Icon Creation Options

### Option 1: Use Online Tools
- **Canva**: Create a 1024x1024 design with free templates
- **Figma**: Design your icon professionally
- **Icon generators**: Search "app icon generator" online

### Option 2: Use AI Tools
Ask an AI image generator to create:
- "Create a modern app icon for a worklog tracking app, blue and green colors, minimalist design, 1024x1024"

### Option 3: Simple Design
Use a simple colored square with a white icon:
- Background: #4355F6 (app blue)
- Icon: White assignment/camera/check icon in center

## Icon Design Tips

1. **Keep it simple**: Icons should be recognizable at small sizes
2. **High contrast**: Make sure icon stands out
3. **Avoid text**: Text becomes unreadable at small sizes
4. **Test at different sizes**: View your design at 48px, 72px, 96px
5. **Safe zone**: Keep important elements in center 66% for adaptive icons

## Current Configuration

The pubspec.yaml is configured with:
- **Background color**: #4355F6 (SnapLog blue)
- **Icon paths**: assets/icon/app_icon.png and app_icon_foreground.png
- **Platforms**: Both Android and iOS enabled

## Need Help?

If you need a quick placeholder icon, you can:
1. Take a screenshot of the app's logo from the home screen
2. Use any blue/green square with a white camera icon
3. Or let me know and I can guide you to create one!
