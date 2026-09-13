# ``RVS_UIKit_Toolbox``

UIKit helpers for view layout, placeholder text, image rendering, and color inspection.

## Overview

RVS_UIKit_Toolbox extends UIKit classes and adds ``RVS_PlaceholderTextView``. The package supports iOS 15 and later. Version 1.7.4 preserves the existing helper signatures and corrects input validation, color conversion, image sampling, navigation lookup, and placeholder updates.

Use view and controller APIs on the main thread. Most settings properties return a snapshot; they do not subscribe to changes.

### Add the package

Add [RVS_UIKit_Toolbox](https://github.com/RiftValleySoftware/RVS_UIKit_Toolbox) as a Swift package dependency, select the `RVS_UIKit_Toolbox` library product, and import it where needed:

```swift
import UIKit
import RVS_UIKit_Toolbox
```

The implementation is also available as a single Swift source file for direct integration. With direct integration, import UIKit and omit the package import.

### Common tasks

| Task | API |
| --- | --- |
| Set tab bar colors | ``UIKit/UITabBarController/setColorsTo(normal:selected:background:)`` |
| Find the preceding navigation controller entry | ``UIKit/UIViewController/previousViewController`` |
| Locate the focused view | ``UIKit/UIView/currentFirstResponder`` |
| Fill a container with a subview | ``UIKit/UIView/addContainedView(_:underThis:andGiveMeABottomHook:)`` |
| Constrain a view's aspect ratio | ``UIKit/UIView/autoLayoutAspectConstraint(aspectRatio:)`` |
| Display placeholder text in an editor | ``RVS_PlaceholderTextView`` |
| Make a solid-color image | ``UIKit/UIImage/init(color:size:)`` |
| Create a thumbnail | ``UIKit/UIImage/resized(toMaximumSize:)`` |
| Read a displayed image sample | ``UIKit/UIImage/getRGBColorOfThePixel(at:)`` |
| Parse or format a hex color | ``UIKit/UIColor/init(hex:)``, ``UIKit/UIColor/hexValue`` |
| Load a bundle's primary icon | ``Foundation/Bundle/appIcon`` |

### Tab bar colors on iOS 27

``UIKit/UITabBarController/setColorsTo(normal:selected:background:)`` configures the standard and scroll-edge appearance objects. In a reproduction built with Xcode 27.0 (27A266a) and run on iOS 27.0 (24A434), the native Liquid Glass tab bar honors the selected color but ignores the requested background and normal icon/title colors. The values remain readable from the appearance objects; that does not establish that UIKit renders them.

Apple has acknowledged the unselected-color issue in [FB23525548](https://developer.apple.com/forums/thread/836635). A separate reproduction on iOS 27 also confirmed that `unselectedItemTintColor`, `barTintColor`, and a custom background image do not restore the requested appearance. Precolored images affect icons but leave the normal labels unchanged. Setting the tab bar view's `backgroundColor` paints behind the floating bar rather than recoloring the glass material. The helper does not use those incomplete workarounds.

A `.clear` background request does not remove Liquid Glass. Apps built with the Xcode 27 SDK also cannot use `UIDesignRequiresCompatibility` to opt out of the new design, even with an earlier deployment target; see [Apple's clarification](https://developer.apple.com/forums/thread/838637). Verify the rendered result on the SDK and operating-system release your app uses.

### Add a placeholder

```swift
let editor = RVS_PlaceholderTextView(frame: .zero, textContainer: nil)
editor.font = .preferredFont(forTextStyle: .body)
editor.useSystemFont = false
editor.placeholder = "Add a note"
editor.accessibilityLabel = "Note"
container.addContainedView(editor)
```

The placeholder follows plain and attributed text assignments, user edits, font changes, and the text container's insets. Its label is not entered text. Give the text view an accessibility label independently. You can customize the placeholder color through ``RVS_PlaceholderTextView/placeholderLabel``.

### Keep layout ratios and image units explicit

``UIKit/UIView/autoLayoutAspectConstraint(aspectRatio:)`` takes **height divided by width**. A 16:9 landscape view uses `9.0 / 16.0`:

```swift
imageView.autoLayoutAspectConstraint(aspectRatio: 9.0 / 16.0)?.isActive = true
```

The constraint is initially inactive. Supply a separate size constraint to determine the view's size.

The controller's `screenAspect` property instead returns **width divided by height** for the main screen. It does not describe a particular window's size in multitasking or on an external display.

Image creation and resizing use **points**. The output uses the default renderer display scale. A width of 100 points can produce a 300-pixel bitmap at scale 3. Supplying one resize dimension preserves aspect ratio; supplying both can stretch the image.

```swift
let thumbnail = photo.resized(toMaximumSize: 120)
let stretched = photo.resized(toNewWidth: 120, toNewHeight: 80)
```

Rendering returns a static image in the standard color range. It preserves the rendering mode and draws the image's orientation into the pixels; animation frames, cap insets, and source metadata are not preserved.

### Handle invalid input and conversion limits

Image creation and resizing return `nil` for invalid dimensions, dimensions smaller than one output pixel, or outputs exceeding **16,777,216 pixels** at the renderer's display scale. The limit bounds the raw four-byte output buffer to 64 MiB; source decoding and UIKit rendering can require additional memory. Apply appropriate input limits when accepting externally supplied images.

Pixel sampling uses a one-pixel, eight-bit sRGB output buffer, honors orientation, and returns unpremultiplied RGB components. It uses point coordinates and nearest-neighbor sampling rather than directly indexing the source image's backing pixels. Fully transparent samples return `.clear`. For repeated sampling, render into a reusable buffer instead of calling this helper for every pixel.

``UIKit/UIColor/init(hex:)`` accepts exactly `#RRGGBB` or `#RRGGBBAA`, with alpha last. Invalid characters cause initialization to fail. ``UIKit/UIColor/hexValue`` rounds and clamps RGB components into the eight-bit range; formatting wide-gamut colors is therefore lossy. Colors that cannot convert to RGB produce an empty string.

The legacy `isHSL` argument of ``UIKit/UIColor/intermediateColor(otherColor:samplePoint:isHSL:)`` selects **HSB/HSV**, not HSL. Hue interpolation is linear, not the shortest path around the hue circle. Dynamic colors resolve against the current trait environment when inspected; resolve them explicitly for another trait collection.

### Treat biometric type as a capability

The controller's `biometricType` property reports hardware type after a Local Authentication policy check. Hardware may be present while biometrics are unenrolled or locked out. The property does not authenticate anyone or guarantee readiness.

Use an `LAContext` to evaluate a policy and handle success or failure before granting access. Include `NSFaceIDUsageDescription` for apps using Face ID. See Apple's [Local Authentication guidance](https://developer.apple.com/documentation/localauthentication/logging-a-user-into-your-app-with-face-id-or-touch-id).

### Browse documentation and run tests

In Xcode, select a symbol to read its summary, parameters, return value, and caveats in the Quick Help inspector, or Option-click it for the popover. Choose **Product > Build Documentation** to open the full DocC reference. The descriptions on individual symbols are also used by Quick Help.

The package's `RVS_UIKit_ToolboxTests` target provides regression tests for color parsing and conversion, navigation, responders, layout, placeholder updates, image validation, pixel sampling, and bundle icon lookup. Open `Package.swift`, choose an iOS Simulator destination, and run **Product > Test**. The separate [test harness app](https://github.com/RiftValleySoftware/RVS_UIKit_Toolbox/tree/master/Tests/RVS_UIKit_Toolbox_TestHarness) supports interactive checks of UIKit appearance and hardware-dependent behavior.

### License

© Copyright 2022-2026, [The Great Rift Valley Software Company](https://riftvalleysoftware.com)

[MIT License](https://opensource.org/licenses/MIT)

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation
files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy,
modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the
Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES
OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF
CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

## Topics

### Placeholder text

- ``RVS_PlaceholderTextView``

### UIKit extensions

- ``UIKit``

### Foundation extensions

- ``Foundation``
