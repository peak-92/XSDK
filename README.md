# XSDK Auth Overlay Plugin

This repository contains a cross-platform Unity native plugin that provides a login overlay matching the provided design mock. The plugin ships with platform-specific UI implementations (Swift on iOS and Java on Android) and a Unity C# bridge for easy integration.


## Features

- Semi-transparent overlay that anchors to the top of the game view while leaving the Unity scene visible underneath.
- Phone number and verification input fields that automatically adjust when the keyboard is shown to avoid being obscured.
- Easily extensible social login row; configure any number of buttons and customize their icons per platform.
- Ready-to-use Unity C# wrapper with JSON-based payloads for configuring social providers at runtime.

## Repository Layout

```
Assets/
  Plugins/
    Android/
      src/main/java/com/example/unityauth/   # Java sources for the Android dialog fragment
      src/main/res/                          # Layout, drawable, and string resources
    iOS/
      UnityAuthOverlay.swift                 # Swift implementation exported with @_cdecl bindings
  Scripts/
    AuthOverlayBridge.cs                     # Unity-side bridge for both platforms
```

## Unity Usage

1. Copy the `Assets` directory into your Unity project (or merge the contents into the existing `Assets` folder).
2. Call the bridge from your gameplay code:

```csharp
using XSDK.Auth;

// Show the overlay with default social buttons
AuthOverlayBridge.Show();

// Customize buttons at runtime (IDs are mirrored on both platforms)
var buttons = new[]
{
    new SocialButton { id = "apple", title = "Apple", iconSystemName = "apple.logo", androidIcon = "ic_auth_apple" },
    new SocialButton { id = "wechat", title = "微信", iconSystemName = "message.fill", androidIcon = "ic_auth_wechat" },
    new SocialButton { id = "qq", title = "QQ", iconSystemName = "bubble.left.fill", androidIcon = "ic_auth_qq" }
};
AuthOverlayBridge.Show(buttons);

// Update the social row later if needed
AuthOverlayBridge.UpdateSocialButtons(buttons);

// Hide the overlay
AuthOverlayBridge.Dismiss();
```

## iOS Integration Notes

- The plugin is implemented entirely in Swift and exports native functions with `@_cdecl`, so no Objective-C bridging file is required.
- Unity will automatically add Swift support when a Swift file is present in `Assets/Plugins/iOS`. Ensure your Unity iOS player build target uses the "Main.mm" entry point (Unity default).
- The overlay uses SF Symbols when `iconSystemName` is provided; alternatively, provide asset catalog names via `iconAssetName` and include matching images in the generated Xcode project.
- Keyboard handling adjusts the scroll view insets to keep the focused text field visible.

## Android Integration Notes

- The plugin is packaged using the Unity Gradle-style `Assets/Plugins/Android` structure, so Unity will merge the Java sources and resources into the generated Android project automatically.
- The dialog fragment relies on vector drawables (`ic_auth_*`) included under `res/drawable`. Replace or extend these drawables as needed to match your branding.
- To add more social providers at runtime, simply include additional `SocialButton` entries. The Java fragment dynamically rebuilds the button row and evenly distributes the available space.
- The layout uses `SOFT_INPUT_ADJUST_RESIZE` to ensure the text fields stay visible when the keyboard appears.

## Extending the Social Login Row

The social buttons are described via JSON that is constructed by the C# bridge. Each entry supports the following fields:

| Field             | Platform | Description |
|-------------------|----------|-------------|
| `id`              | Both     | Logical identifier passed back through events (extendable) |
| `title`           | Both     | Optional text label fallback |
| `iconSystemName`  | iOS      | SF Symbols name (iOS 13+) |
| `iconAssetName`   | iOS      | Name of an image asset bundled with the Xcode project |
| `icon`            | Android  | Drawable resource name under `res/drawable`

Provide additional drawables/SF Symbols and include new `SocialButton` instances to customize the row.

## Event Hook Points

The Swift implementation posts a `Notification.Name.unityAuthSocialButtonTap` notification whenever a social button is tapped. Subscribe to this notification within native iOS code or expose it to Unity by registering a listener in a native bridge if needed. Android stubs can be extended similarly inside `AuthOverlayDialogFragment`.

## Building

No additional build steps are required beyond Unity's standard platform exports. Both Swift and Java sources compile as part of the generated Xcode and Gradle projects respectively.
