#!/usr/bin/env python3
"""
App Icon Generator for Heartspace
This script helps generate app icons in the required sizes.
"""

import os
import subprocess
import json

def create_icon_sizes():
    """Create the required icon sizes for iOS app"""
    
    # Required icon sizes for iOS
    icon_sizes = [
        {"size": "20x20", "scale": "1x", "filename": "Icon-20@1x.png"},
        {"size": "20x20", "scale": "2x", "filename": "Icon-20@2x.png"},
        {"size": "20x20", "scale": "3x", "filename": "Icon-20@3x.png"},
        {"size": "29x29", "scale": "1x", "filename": "Icon-29@1x.png"},
        {"size": "29x29", "scale": "2x", "filename": "Icon-29@2x.png"},
        {"size": "29x29", "scale": "3x", "filename": "Icon-29@3x.png"},
        {"size": "40x40", "scale": "1x", "filename": "Icon-40@1x.png"},
        {"size": "40x40", "scale": "2x", "filename": "Icon-40@2x.png"},
        {"size": "40x40", "scale": "3x", "filename": "Icon-40@3x.png"},
        {"size": "60x60", "scale": "2x", "filename": "Icon-60@2x.png"},
        {"size": "60x60", "scale": "3x", "filename": "Icon-60@3x.png"},
        {"size": "76x76", "scale": "1x", "filename": "Icon-76@1x.png"},
        {"size": "76x76", "scale": "2x", "filename": "Icon-76@2x.png"},
        {"size": "83.5x83.5", "scale": "2x", "filename": "Icon-83.5@2x.png"},
        {"size": "1024x1024", "scale": "1x", "filename": "Icon-1024@1x.png"}
    ]
    
    print("iOS App Icon Sizes Required:")
    print("=" * 40)
    for icon in icon_sizes:
        print(f"{icon['size']} ({icon['scale']}) -> {icon['filename']}")
    
    print("\nTo generate these icons:")
    print("1. Open the app in Xcode simulator")
    print("2. Navigate to AppIcon.swift in the preview")
    print("3. Take screenshots at each required size")
    print("4. Use an online icon generator (like appicon.co)")
    print("5. Place the generated files in Assets.xcassets/AppIcon.appiconset/")
    
    return icon_sizes

def update_contents_json():
    """Update the Contents.json file with all required icon sizes"""
    
    contents = {
        "images": [
            {
                "filename": "Icon-20@1x.png",
                "idiom": "iphone",
                "scale": "1x",
                "size": "20x20"
            },
            {
                "filename": "Icon-20@2x.png",
                "idiom": "iphone",
                "scale": "2x",
                "size": "20x20"
            },
            {
                "filename": "Icon-20@3x.png",
                "idiom": "iphone",
                "scale": "3x",
                "size": "20x20"
            },
            {
                "filename": "Icon-29@1x.png",
                "idiom": "iphone",
                "scale": "1x",
                "size": "29x29"
            },
            {
                "filename": "Icon-29@2x.png",
                "idiom": "iphone",
                "scale": "2x",
                "size": "29x29"
            },
            {
                "filename": "Icon-29@3x.png",
                "idiom": "iphone",
                "scale": "3x",
                "size": "29x29"
            },
            {
                "filename": "Icon-40@1x.png",
                "idiom": "iphone",
                "scale": "1x",
                "size": "40x40"
            },
            {
                "filename": "Icon-40@2x.png",
                "idiom": "iphone",
                "scale": "2x",
                "size": "40x40"
            },
            {
                "filename": "Icon-40@3x.png",
                "idiom": "iphone",
                "scale": "3x",
                "size": "40x40"
            },
            {
                "filename": "Icon-60@2x.png",
                "idiom": "iphone",
                "scale": "2x",
                "size": "60x60"
            },
            {
                "filename": "Icon-60@3x.png",
                "idiom": "iphone",
                "scale": "3x",
                "size": "60x60"
            },
            {
                "filename": "Icon-76@1x.png",
                "idiom": "ipad",
                "scale": "1x",
                "size": "76x76"
            },
            {
                "filename": "Icon-76@2x.png",
                "idiom": "ipad",
                "scale": "2x",
                "size": "76x76"
            },
            {
                "filename": "Icon-83.5@2x.png",
                "idiom": "ipad",
                "scale": "2x",
                "size": "83.5x83.5"
            },
            {
                "filename": "Icon-1024@1x.png",
                "idiom": "ios-marketing",
                "scale": "1x",
                "size": "1024x1024"
            }
        ],
        "info": {
            "author": "xcode",
            "version": 1
        }
    }
    
    # Write the updated Contents.json
    with open("Assets.xcassets/AppIcon.appiconset/Contents.json", "w") as f:
        json.dump(contents, f, indent=2)
    
    print("\nUpdated Contents.json with all required icon sizes!")
    return contents

if __name__ == "__main__":
    print("Heartspace App Icon Generator")
    print("=" * 30)
    
    # Show required sizes
    create_icon_sizes()
    
    # Ask if user wants to update Contents.json
    response = input("\nDo you want to update Contents.json with all icon sizes? (y/n): ")
    if response.lower() == 'y':
        update_contents_json()
        print("Contents.json updated successfully!")
    else:
        print("Contents.json not updated. You can run this script again later.")
