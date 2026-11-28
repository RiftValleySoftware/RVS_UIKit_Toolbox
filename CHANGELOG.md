**1.7.8** *November 28, 2026*

Tweaked the privacy manifest for userdefaults.

**1.7.7** *November 26, 2026*

Just fixed a couple of issues, when importing for WatchOS.

**1.7.6** *October 20, 2026*

- Updated the privacy manifest, and ensure its inclusion in the package.

*Version 1.7.5* **September 13, 2026**

- Fixed a Watch compatibility issue.

*Version 1.7.4* **September 13, 2026**

- Raised the minimum supported iOS version to iOS 15 in the Swift package and Xcode targets.
- Documented the reproduced iOS 27 Liquid Glass limitation in tab bar coloring: selected colors render, while requested background and normal icon/title colors are ignored. Added the Apple feedback reference and the limits of public-API workarounds to DocC and Quick Help.
- Fixed a crash when formatting wide-gamut colors as hex. Components are now clamped and rounded to the nearest eight-bit value.
- Made hex parsing reject malformed or partially valid strings. Corrected monochrome detection to use saturation and transparency detection to use alpha.
- Replaced deprecated image contexts with standard-range image renderers. Invalid, subpixel, nonfinite, and excessive output sizes now return nil. Rendering is limited to 16,777,216 output pixels (64 MiB of raw RGBA pixels).
- Reworked pixel sampling to use an owned, explicitly formatted four-byte buffer, correct premultiplied alpha, honor image orientation, and use nearest-neighbor sampling in point coordinates. Included alpha-only image formats in alpha detection.
- Fixed previousViewController to use the receiver's position in the navigation stack. Responder searches visit each view once, and controller responder helpers no longer load an unloaded view.
- Made assigning nil to borderColor clear the layer color, and rejected nonfinite aspect ratios.
- Updated placeholder visibility after plain and attributed text assignments and user edits. Placeholder layout now follows fonts, alignment, text-container insets, and line-fragment padding, with one notification registration per text view. Custom placeholder colors are preserved.
- Made biometricType report the type supplied by Local Authentication even when enrollment or lockout prevents policy evaluation. It remains a capability check, not authentication.
- Scoped app-icon lookup to the receiving bundle, honored iPad-specific icon metadata, and skipped missing declared icon files.
- Defined NaN color-interpolation input to return the receiver.
- Rewrote public symbol documentation for DocC and Xcode Quick Help, including examples, defaults, side effects, failure cases, and security boundaries. Corrected point/pixel units, the height-to-width layout ratio, and the legacy isHSL parameter's actual HSB behavior. Replaced legacy reference links with DocC symbol navigation.
- Added a Swift package regression test target covering the corrected behavior.

*Version 1.7.3* **August 14, 2026**

- Increased the contrast on the placeholder, in the RVS_PlaceholderTextView class.

*Version 1.7.2* **February 8, 2026**
- Updated the tools.
- Fixed a minor documentation issue. No API or functional changes.

*Version 1.7.1* **February 26, 2024**
- Oops. Forgot to make it public.

*Version 1.7.0* **February 26, 2024**
- This adds a Bundle extension for fetching the app icon.

*Version 1.6.3* **February 8, 2024**
- I also had to mask out a bunch of UIKit stuff.

*Version 1.6.2* **February 8, 2024**
- Mask out Core Haptics.

*Version 1.6.1* **April 26, 2024**
- Made sure that the label can not be wider than the text entry field.

*Version 1.6.0* **April 26, 2024**
- Made the placeholder label for the `RVS_PlaceholderTextView` publicly accessible, so it can be modified at runtime.
- If the corner radius of a view is over 0, then we force clipsToBounds to be true.

*Version 1.5.4* **April 11, 2024**
- Made the placeholder label in the `RVS_PlaceholderTextView` class multiline.

*Version 1.5.3* **January 6, 2024**
- Added a standard Apple privacy manifest (in addition to the markdown file).
- Added the ability to switch the font for the placeholder text label.

*Version 1.5.2* **January 5, 2024**
- Re-added the `RVS_PlaceholderTextView` class (It was PEBCAK).
- Updated to the latest generic toolbox dependency.

*Version 1.5.1* **January 5, 2024**
- Removed the `RVS_PlaceholderTextView` class (It was too problematic).

*Version 1.5.0* **January 5, 2024**
- Added the `RVS_PlaceholderTextView` class.
- Added a privacy manifest.

*Version 1.4.4* **November 23, 2023**
- Tweaked the biometric type computed property, to be a bit more robust.

*Version 1.4.2* **August 6, 2023**
- Fixed an issue with the new UIImage(color:) extension. It wasn't rendering at the correct size.
- Added tests for the new UIImage extension into the test harness (the first tab actually tests it).

*Version 1.4.2* **August 4, 2023**
- Documentation fixes.

*Version 1.4.1* **August 4, 2023**
- Documentation updates.

*Version 1.4.0* **August 4, 2023**
- Added a color image generator to the UIImage extension.

*Version 1.3.4* **October 6, 2022**
- Updated the test harness dependency. No API changes.

*Version 1.3.3* **September 16, 2022**
- Updated to the latest tools. No API changes.

*Version 1.3.2* **July 21, 2022**
- Documentation fixes only. No API or code changes.

*Version 1.3.1* **July 21, 2022**
- Fixed an issue with the new class/instance property. It really needs to live in the view controller; not the view.

*Version 1.3.0* **July 21, 2022**
- The `screenAspect` computed property was problematic. I changed it to use the main screen. This also gives us a class property.

*Version 1.2.2* **July 21, 2022**
- Updated the docs. No API or code changes.

*Version 1.2.1* **July 21, 2022**
- Updated the docs. No API or code changes.

*Version 1.2.0* **July 20, 2022**
- Added the `isICloudAvailable` computed property.

*Version 1.1.5* **July 12, 2022**
- Documentation updates only. No API changes.

*Version 1.1.4* **July 9, 2022**
- Updated the Generic Swift Toolbox Package.

*Version 1.1.3* **July 9, 2022**
- Documentation improvements. No code or API changes.

*Version 1.1.2* **July 8, 2022**
- Forgot to change it in the package file, too.

*Version 1.1.1* **July 8, 2022**
- Dropped the minimum version to iOS 13.
- Updated the Generic Swift Toolbox dependency.

*Version 1.1.0* **July 7, 2022**
- Fixed a bug in the hex extraction computed property.
- Added an RGBA extraction computed property.
- Greatly improved the color tab of the test harness.

*Version 1.0.0* **July 7, 2022**
- Initial Release.
