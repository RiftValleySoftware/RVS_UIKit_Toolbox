/**
© Copyright 2022-2026, The Great Rift Valley Software Company

LICENSE:

MIT License

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation
files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy,
modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the
Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES
OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF
CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

The Great Rift Valley Software Company: https://riftvalleysoftware.com

Version: 1.7.7
*/

import UIKit
#if os(watchOS)
    import WatchKit
#endif
import LocalAuthentication
#if canImport(CoreHaptics)
    import CoreHaptics
#endif

#if os(iOS) // We don't want this around, if we will be using it in non-IOS contexts.
/* ###################################################################################################################################### */
// MARK: - UITabBarController Extension -
/* ###################################################################################################################################### */
/**
 Customize tab bar item and background colors using UIKit appearance objects.
 */
public extension UITabBarController {
    /* ################################################################## */
    /**
     Configures the tab bar's requested background and item colors.

     Sets icon and title colors for stacked, inline, and compact inline layouts,
     and configures both `standardAppearance` and `scrollEdgeAppearance`. Each
     call creates a new appearance with an opaque background configuration;
     omitted colors use UIKit defaults rather than preserving a previous custom
     appearance. Call this method on the main thread.

     - Important: The native Liquid Glass tab bar in iOS 27.0 build 24A434
       ignores the requested background and unselected icon/title colors, while
       honoring the selected color. These values are stored in the appearance
       object but may not be rendered. Apple has acknowledged the unselected-color
       issue in [FB23525548](https://developer.apple.com/forums/thread/836635).
       Setting `unselectedItemTintColor`, `barTintColor`, or a background image
       does not restore the expected rendering in that release. A clear background
       color does not remove the system's glass material.

     - Parameters:
       - inNormalColor: The requested unselected item color, or `nil` for the default.
         Currently ignored by the native iOS 27 Liquid Glass renderer.
       - inSelectedColor: The selected item color, or `nil` for the default.
       - inBackgroundColor: The requested background color, or `nil` for the default.
         Currently ignored by the native iOS 27 Liquid Glass renderer.
     */
    func setColorsTo(normal inNormalColor: UIColor? = nil,
                     selected inSelectedColor: UIColor? = nil,
                     background inBackgroundColor: UIColor? = nil) {

        let appearance = UITabBarAppearance()

        appearance.configureWithOpaqueBackground()

        if let backgroundColor = inBackgroundColor {
            appearance.backgroundColor = backgroundColor
        }

        if let normalColor = inNormalColor {
            appearance.stackedLayoutAppearance.normal.iconColor = normalColor
            appearance.inlineLayoutAppearance.normal.iconColor = normalColor
            appearance.compactInlineLayoutAppearance.normal.iconColor = normalColor
            let normalTextAttributes: [NSAttributedString.Key: Any] = [NSAttributedString.Key.foregroundColor: normalColor]
            appearance.stackedLayoutAppearance.normal.titleTextAttributes = normalTextAttributes
            appearance.inlineLayoutAppearance.normal.titleTextAttributes = normalTextAttributes
            appearance.compactInlineLayoutAppearance.normal.titleTextAttributes = normalTextAttributes
        }

        if let selectedColor = inSelectedColor {
            appearance.stackedLayoutAppearance.selected.iconColor = selectedColor
            appearance.inlineLayoutAppearance.selected.iconColor = selectedColor
            appearance.compactInlineLayoutAppearance.selected.iconColor = selectedColor
            let selectedTextAttributes: [NSAttributedString.Key: Any] = [NSAttributedString.Key.foregroundColor: selectedColor]
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = selectedTextAttributes
            appearance.inlineLayoutAppearance.selected.titleTextAttributes = selectedTextAttributes
            appearance.compactInlineLayoutAppearance.selected.titleTextAttributes = selectedTextAttributes
        }

        tabBar.standardAppearance = appearance

        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }

        tabBar.setNeedsLayout() // This is required, because otherwise, the items don't refresh.
    }
}

/* ###################################################################################################################################### */
// MARK: - UIViewController Extension -
/* ###################################################################################################################################### */
/**
 Inspect device settings, navigation history, and first responders from a view controller.

 Access UIKit view and controller helpers on the main thread. System-state
 properties are snapshots; read them again when the relevant settings change.
 */
public extension UIViewController {
    // MARK: Class Computed Properties
    /* ################################################################## */
    /**
     The device's biometric hardware type, as reported by Local Authentication.

     Creates an `LAContext` and checks a biometric policy before reading its
     `biometryType`. The type can be available even when biometrics are not enrolled
     or are locked out. A `.none` result means no supported type was reported.

     - Important: This property does not authenticate the user or establish that
       authentication can succeed. Use `LAContext.evaluatePolicy(_:localizedReason:reply:)`
       and its result before granting access. Apps using Face ID must provide
       `NSFaceIDUsageDescription` in their Info.plist.
     */
    class var biometricType: LABiometryType {
        let context = LAContext()
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
        return context.biometryType
    }

    /* ################################################################## */
    /**
     Whether the user has enabled Increase Contrast.

     Reads `UIAccessibility.isDarkerSystemColorsEnabled`. This is a snapshot; observe
     `UIAccessibility.darkerSystemColorsStatusDidChangeNotification` to update a UI
     when the setting changes.
     */
    class var isHighContrastMode: Bool { UIAccessibility.isDarkerSystemColorsEnabled }

    /* ################################################################## */
    /**
     Whether the user has enabled Reduce Transparency.

     Reads `UIAccessibility.isReduceTransparencyEnabled`. Observe
     `UIAccessibility.reduceTransparencyStatusDidChangeNotification` to respond to changes.
     */
    class var isReducedTransparencyMode: Bool { UIAccessibility.isReduceTransparencyEnabled }

    /* ################################################################## */
    /**
     Whether VoiceOver is currently running.

     Observe `UIAccessibility.voiceOverStatusDidChangeNotification` to respond to changes.
     */
    class var isVoiceOverRunning: Bool { UIAccessibility.isVoiceOverRunning }

    /* ################################################################## */
    /**
     Whether File Manager currently provides an iCloud ubiquity identity token.

     A `true` value indicates an available iCloud identity for ubiquity services.
     It does not guarantee network connectivity, container access, or successful
     CloudKit requests. Observe `NSUbiquityIdentityDidChange` for identity changes.
     */
    class var isICloudAvailable: Bool { nil != FileManager.default.ubiquityIdentityToken }

    /* ################################################################## */
    /**
     The main screen's width divided by its height, measured in points.

     Values below one indicate portrait bounds; values above one indicate landscape
     bounds. This uses `UIScreen.main`, including on a controller instance. For a
     particular window, external display, or multitasking layout, calculate the ratio
     from that window's bounds instead.
     */
    class var screenAspect: CGFloat { UIScreen.main.bounds.size.width / UIScreen.main.bounds.size.height }

    // MARK: System State Flag Instance Computed Properties
    /* ################################################################## */
    /**
     The device's biometric hardware type, as reported by Local Authentication.

     Creates an `LAContext` and checks a biometric policy before reading its
     `biometryType`. The type can be available even when biometrics are not enrolled
     or are locked out. A `.none` result means no supported type was reported.

     - Important: This property does not authenticate the user or establish that
       authentication can succeed. Use `LAContext.evaluatePolicy(_:localizedReason:reply:)`
       and its result before granting access. Apps using Face ID must provide
       `NSFaceIDUsageDescription` in their Info.plist.
     */
    var biometricType: LABiometryType { Self.biometricType }

    /* ################################################################## */
    /**
     Whether the user has enabled Increase Contrast.

     Reads `UIAccessibility.isDarkerSystemColorsEnabled`. This is a snapshot; observe
     `UIAccessibility.darkerSystemColorsStatusDidChangeNotification` to update a UI
     when the setting changes.
     */
    var isHighContrastMode: Bool { Self.isHighContrastMode }

    /* ################################################################## */
    /**
     Whether the user has enabled Reduce Transparency.

     Reads `UIAccessibility.isReduceTransparencyEnabled`. Observe
     `UIAccessibility.reduceTransparencyStatusDidChangeNotification` to respond to changes.
     */
    var isReducedTransparencyMode: Bool { Self.isReducedTransparencyMode }

    /* ################################################################## */
    /**
     Whether VoiceOver is currently running.

     Observe `UIAccessibility.voiceOverStatusDidChangeNotification` to respond to changes.
     */
    var isVoiceOverRunning: Bool { Self.isVoiceOverRunning }

    /* ################################################################## */
    /**
     Whether File Manager currently provides an iCloud ubiquity identity token.

     A `true` value indicates an available iCloud identity for ubiquity services.
     It does not guarantee network connectivity, container access, or successful
     CloudKit requests. Observe `NSUbiquityIdentityDidChange` for identity changes.
     */
    var isICloudAvailable: Bool { Self.isICloudAvailable }

    // MARK: These are only available in instances
    /* ################################################################## */
    /**
     Whether this controller's current trait collection uses the dark interface style.

     Uses the controller's traits, including any interface-style override. This is
     `false` for `.light` and `.unspecified`; it does not observe later trait changes.
     */
    var isDarkMode: Bool { .dark == traitCollection.userInterfaceStyle }

    #if canImport(CoreHaptics)
        /* ############################################################## */
        /**
         Whether the current hardware supports Core Haptics playback.

         This is a hardware capability check. A `true` value does not guarantee that a
         haptic engine can start or play in the current app state.
         */
        var hapticsAreAvailable: Bool { CHHapticEngine.capabilitiesForHardware().supportsHaptics }
    #endif

    // MARK: Device Instance Computed Properties
    /* ################################################################## */
    /**
     The main screen's width divided by its height, measured in points.

     Values below one indicate portrait bounds; values above one indicate landscape
     bounds. This uses `UIScreen.main`, including on a controller instance. For a
     particular window, external display, or multitasking layout, calculate the ratio
     from that window's bounds instead.
     */
    var screenAspect: CGFloat { Self.screenAspect }

    // MARK: View Hierarchy Instance Computed Properties
    /* ################################################################## */
    /**
     The controller immediately before this controller in its navigation stack.

     Returns `nil` at the root, outside a navigation controller, or when this
     controller is not in the stack. The receiver need not be the top controller.
     */
    var previousViewController: UIViewController? {
        guard let viewControllers = navigationController?.viewControllers,
              let index = viewControllers.firstIndex(where: { $0 === self }),
              index > 0 else { return nil }

        return viewControllers[index - 1]
    }

    // MARK: Responder Stuff
    /* ################################################################## */
    /**
     The first responder in the controller's loaded view hierarchy, or `nil`.

     Includes the root view and its descendants. Does not load the view or search
     other windows, presented controllers, or non-view responders.
     */
    var currentFirstResponder: UIResponder? { viewIfLoaded?.currentFirstResponder }

    /* ################################################################## */
    /**
     Asks the loaded view hierarchy to resign first responder and forces editing to end.

     Calls `endEditing(true)` after requesting resignation. This normally dismisses
     the keyboard for this controller's view hierarchy. Does not load an unloaded
     view or dismiss input belonging to a different hierarchy. Call on the main thread.
     */
    func resignAllFirstResponders() {
        viewIfLoaded?.resignAllFirstResponders()
        viewIfLoaded?.endEditing(true)
    }
}

/* ###################################################################################################################################### */
// MARK: - UIView Extension -
/* ###################################################################################################################################### */
/**
 Inspect first responders, customize layer borders, and create layout constraints.

 Use these view helpers on the main thread. Dimensions are in points.
 */
public extension UIView {
    // MARK: IBInspectable Computed Instance Properties
    /* ################################################################## */
    /**
     The layer's corner radius, in points.

     Setting a positive radius also sets `clipsToBounds` to `true`, which clips
     subviews and may hide shadows. Setting the radius back to zero does not restore
     the previous clipping behavior. Use a nonnegative value.
     */
    @IBInspectable var cornerRadius: CGFloat {
        get { layer.cornerRadius }
        set {
            layer.cornerRadius = newValue
            if 0 < newValue {
                clipsToBounds = true
            }
            setNeedsDisplay()
        }
    }

    /* ################################################################## */
    /**
     The layer's border width, in points.

     Use zero to hide the border and a nonnegative value to set its width. Set
     ``borderColor`` to customize its color.
     */
    @IBInspectable var borderWidth: CGFloat {
        get { layer.borderWidth }
        set {
            layer.borderWidth = newValue
            setNeedsDisplay()
        }
    }

    /* ################################################################## */
    /**
     The layer's border color, or `nil` when no explicit color is set.

     Assigning `nil` clears the layer color. A dynamic color is resolved against the
     view's current traits when assigned; assign it again after a relevant trait
     change. Reading this property returns the resolved color. A visible border also
     requires a positive ``borderWidth``.
     */
    @IBInspectable var borderColor: UIColor? {
        get {
            guard let color = layer.borderColor else { return nil }
            return UIColor(cgColor: color)
        }
        set {
            layer.borderColor = newValue?.resolvedColor(with: traitCollection).cgColor
            setNeedsDisplay()
        }
    }

    // MARK: Responder Stuff
    /* ################################################################## */
    /**
     The first responder in this view or its descendants, or `nil` if none is found.

     Checks the receiver first, then searches subviews depth first in their array
     order. Each visited view is inspected once. Does not search the entire responder
     chain or other windows.
     */
    var currentFirstResponder: UIResponder? {
        if isFirstResponder { return self }
        for subview in subviews {
            if let responder = subview.currentFirstResponder { return responder }
        }
        return nil
    }

    /* ################################################################## */
    /**
     Requests that the first responder in this view hierarchy resign.

     Resignation can be refused. To force text editing to end, use `endEditing(true)`
     or the view-controller helper. This method only searches this view's descendants
     and the receiver; call it on the main thread.
     */
    func resignAllFirstResponders() {
        currentFirstResponder?.resignFirstResponder()
    }

    // MARK: Auto Layout Instance Methods
    /* ################################################################## */
    /**
     Adds a subview and activates constraints that attach it to this view's edges.

     Disables `translatesAutoresizingMaskIntoConstraints` on the subview. Leading and
     trailing edges always attach to the receiver; top and bottom attachment are
     configurable. These are view edges, not safe-area or layout-margin edges. Use
     this once per containment setup; existing constraints are not removed.

     ```swift
     let content = UIView()
     container.addContainedView(content)
     ```

     - Parameters:
       - inSubView: The view to add. Must not be the receiver or one of its ancestors.
       - inUpperConstraint: An optional anchor for the subview's top edge. Its owner
         must share a common ancestor with the subview after insertion. Defaults to
         the receiver's top anchor.
       - inBottomLoose: If `true`, leaves the bottom edge unconstrained and returns
         its anchor. The caller must provide enough constraints or intrinsic sizing
         to determine the height. Defaults to `false`.
     - Returns: The subview's bottom anchor if `inBottomLoose` is `true`; otherwise
       `nil`, after attaching the bottom edge to the receiver's bottom edge.
     */
    @discardableResult
    func addContainedView(_ inSubView: UIView, underThis inUpperConstraint: NSLayoutYAxisAnchor? = nil, andGiveMeABottomHook inBottomLoose: Bool = false) -> NSLayoutYAxisAnchor? {
        addSubview(inSubView)

        inSubView.translatesAutoresizingMaskIntoConstraints = false
        if let underConstraint = inUpperConstraint {
            inSubView.topAnchor.constraint(equalTo: underConstraint, constant: 0).isActive = true
        } else {
            inSubView.topAnchor.constraint(equalTo: topAnchor, constant: 0).isActive = true
        }
        inSubView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: 0).isActive = true
        inSubView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 0).isActive = true

        if inBottomLoose {
            return inSubView.bottomAnchor
        } else {
            inSubView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: 0).isActive = true
        }

        return nil
    }

    /* ################################################################## */
    /**
     Creates an inactive constraint expressing height as a multiple of width.

     The equation is `height = width * inAspect`. For a 16:9 landscape view, pass
     `9.0 / 16.0`. This height-to-width convention differs from `screenAspect` on
     `UIViewController`, which returns width divided by height.

     ```swift
     imageView.autoLayoutAspectConstraint(aspectRatio: 9.0 / 16.0)?.isActive = true
     ```

     - Parameter inAspect: A finite, positive height-to-width ratio. Values below
       one make the view wider than it is tall.
     - Returns: A required-priority, inactive constraint, or `nil` for zero,
       negative, NaN, or infinite ratios. Supply a separate size constraint as needed.
     */
    func autoLayoutAspectConstraint(aspectRatio inAspect: CGFloat) -> NSLayoutConstraint? {
        guard inAspect.isFinite, 0.0 < inAspect else { return nil }

        return NSLayoutConstraint(item: self, attribute: .height, relatedBy: .equal, toItem: self, attribute: .width, multiplier: inAspect, constant: 0)
    }
}

/* ###################################################################################################################################### */
// MARK: - Text View Class With Placeholder -
/* ###################################################################################################################################### */
/**
 A text view that displays a multiline placeholder while its text is empty.

 Set ``placeholder`` in code or Interface Builder. The label updates after user
 edits, plain or attributed text assignments, and layout changes. Use
 ``useSystemFont`` to choose how its font is derived, and ``placeholderLabel``
 to customize its color. All access belongs on the main thread.

 ```swift
 let editor = RVS_PlaceholderTextView(frame: .zero, textContainer: nil)
 editor.font = .preferredFont(forTextStyle: .body)
 editor.useSystemFont = false
 editor.placeholder = "Add a note"
 editor.accessibilityLabel = "Note"
 ```

 The placeholder is a visual label, not entered text. Provide an accessibility
 label for the text view independently. Standard rectangular text containers
 are supported; exclusion paths are not reflected in the placeholder's layout.
 */
public class RVS_PlaceholderTextView: UITextView {
    /**
     The label that displays the placeholder when the text view is empty.

     You can customize its color and other visual attributes. Layout manages its
     frame, text, font, alignment, and visibility. The initial color is
     `UIColor.secondaryLabel`. Give the text view an accessible label separately.
     */
    public let placeholderLabel: UILabel = {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        label.isAccessibilityElement = false
        return label
    }()

    /**
     The placeholder text to display when the text view is empty.

     The default is an empty string. Setting this property updates the label and
     schedules layout. Whitespace in the text view counts as entered text.
     */
    @IBInspectable public var placeholder: String = "" {
        didSet { _updatePlaceholder() }
    }

    /**
     Whether the placeholder uses the system font at the text view's point size.

     The default is `true`. Set this to `false` to use the text view's font.
     If the text view has no font, both modes use the default system font.
     */
    @IBInspectable public var useSystemFont: Bool = true {
        didSet { _updatePlaceholder() }
    }

    /// Creates a text view with a placeholder label and a text-change observer.
    /// - Parameters:
    ///   - frame: The initial frame, in points.
    ///   - textContainer: The text container, or `nil` to create the default container.
    public override init(frame: CGRect, textContainer: NSTextContainer?) {
        super.init(frame: frame, textContainer: textContainer)
        _configurePlaceholder()
    }

    /// Restores a text view and installs its placeholder label.
    /// - Parameter coder: The decoder for a storyboard or archived text view.
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        _configurePlaceholder()
    }

    /// The plain text, with placeholder visibility refreshed after assignment.
    public override var text: String! {
        didSet { _updatePlaceholder() }
    }

    /// The attributed text, with placeholder visibility refreshed after assignment.
    public override var attributedText: NSAttributedString! {
        didSet { _updatePlaceholder() }
    }

    /// The text font, also used to size the placeholder.
    public override var font: UIFont? {
        didSet { _updatePlaceholder() }
    }

    /// The text alignment, also applied to the placeholder during layout.
    public override var textAlignment: NSTextAlignment {
        didSet { setNeedsLayout() }
    }

    /// The text container insets, in points, also used to position the placeholder.
    public override var textContainerInset: UIEdgeInsets {
        didSet { setNeedsLayout() }
    }

    deinit {
        NotificationCenter.default.removeObserver(self, name: UITextView.textDidChangeNotification, object: self)
    }

    private func _configurePlaceholder() {
        addSubview(placeholderLabel)
        NotificationCenter.default.addObserver(self, selector: #selector(_textViewChanged(_:)), name: UITextView.textDidChangeNotification, object: self)
        _updatePlaceholder()
    }

    private func _updatePlaceholder() {
        placeholderLabel.text = placeholder
        placeholderLabel.isHidden = !(text ?? "").isEmpty
        setNeedsLayout()
    }

    @objc private func _textViewChanged(_: Notification) {
        _updatePlaceholder()
    }

    /**
     Positions and refreshes the placeholder to match the text container.

     UIKit calls this method during layout. The label follows `textContainerInset`,
     `textContainer.lineFragmentPadding`, the font, and text alignment. Custom
     exclusion paths and nonrectangular text containers are not reproduced.
     */
    public override func layoutSubviews() {
        super.layoutSubviews()

        if placeholderLabel.superview !== self { addSubview(placeholderLabel) }
        let textFont = font ?? .systemFont(ofSize: UIFont.systemFontSize)
        placeholderLabel.font = useSystemFont ? .systemFont(ofSize: textFont.pointSize) : textFont
        placeholderLabel.textAlignment = textAlignment
        placeholderLabel.text = placeholder
        placeholderLabel.isHidden = !(text ?? "").isEmpty

        let padding = textContainer.lineFragmentPadding
        let availableWidth = max(0, bounds.width - textContainerInset.left - textContainerInset.right - 2 * padding)
        let labelSize = placeholderLabel.sizeThatFits(CGSize(width: availableWidth, height: .greatestFiniteMagnitude))
        placeholderLabel.frame = CGRect(x: textContainerInset.left + padding,
                                        y: textContainerInset.top,
                                        width: availableWidth,
                                        height: labelSize.height)
    }
}
#endif

// Reject unrepresentable dimensions and cap the standard-range RGBA output at
// 64 MiB. UIKit can need additional memory for decoding and rendering.
private func _rvsCanRenderImage(size: CGSize, scale: CGFloat) -> Bool {
    guard size.width.isFinite, size.height.isFinite, scale.isFinite,
          size.width > 0, size.height > 0, scale > 0 else { return false }
    let width = ceil(size.width * scale)
    let height = ceil(size.height * scale)
    return size.width * scale >= 1 && size.height * scale >= 1
        && width.isFinite && height.isFinite && width * height <= 16_777_216
}

// watchOS exposes UIImage drawing but not UIGraphicsImageRenderer. Keep the
// same point coordinates, display scale, alpha support, and allocation limit.
private func _rvsRenderImage(size: CGSize, drawing: (CGContext) -> Void) -> UIImage? {
    #if os(watchOS)
        let scale = WKInterfaceDevice.current().screenScale
        guard _rvsCanRenderImage(size: size, scale: scale),
              let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        let width = Int(ceil(size.width * scale))
        let height = Int(ceil(size.height * scale))
        guard let context = CGContext(data: nil, width: width, height: height,
                                      bitsPerComponent: 8, bytesPerRow: width * 4, space: colorSpace,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue)
        else { return nil }
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: scale, y: -scale)
        UIGraphicsPushContext(context)
        defer { UIGraphicsPopContext() }
        drawing(context)
        guard let image = context.makeImage() else { return nil }
        return UIImage(cgImage: image, scale: scale, orientation: .up)
    #else
        let format = UIGraphicsImageRendererFormat.default()
        format.preferredRange = .standard
        guard _rvsCanRenderImage(size: size, scale: format.scale) else { return nil }
        return UIGraphicsImageRenderer(size: size, format: format).image { drawing($0.cgContext) }
    #endif
}

/* ###################################################################################################################################### */
// MARK: - UIImage Extension -
/* ###################################################################################################################################### */
/**
 Create, resize, and inspect images using point-based coordinates.

 Image sizes use UIKit points. Multiply a size by the image's `scale` to obtain
 its backing pixel dimensions. Rendering creates static, standard-range images.
 */
public extension UIImage {
    // MARK: Convenience Initializers
    /* ################################################################## */
    /**
     Creates a solid-color image with the specified size in points.

     Uses the default renderer display scale and standard color range (the Watch
     display scale and an sRGB Core Graphics bitmap on watchOS). The default
     size is one point square; it can contain multiple pixels on Retina displays.

     - Parameters:
       - inColor: The fill color, including alpha.
       - inSize: A finite, positive point size. Defaults to `CGSize(width: 1, height: 1)`.
     - Returns: A new image, or `nil` for invalid dimensions, a dimension smaller
       than one output pixel, or an output exceeding 16,777,216 pixels at the
       renderer's scale (64 MiB of raw RGBA pixels).
     */
    convenience init?(color inColor: UIColor, size inSize: CGSize = CGSize(width: 1, height: 1)) {
        let image = _rvsRenderImage(size: inSize) { context in
            inColor.setFill()
            context.fill(CGRect(origin: .zero, size: inSize))
        }
        guard let image = image, let cgImage = image.cgImage else { return nil }
        self.init(cgImage: cgImage, scale: image.scale, orientation: .up)
    }

    // MARK: Class Functions
    /* ################################################################## */
    /**
     Looks up an image by asset name, then SF Symbol name, then the `nosign` symbol.

     The asset lookup uses the main bundle and takes precedence over a symbol with
     the same name. Symbol availability depends on the operating system.

     - Parameter inName: The asset or SF Symbol name.
     - Returns: The first available image, or `nil` if even the fallback is unavailable.
     */
    class func assetOrSystemImage(name inName: String) -> UIImage? { UIImage(named: inName) ?? UIImage(systemName: inName) ?? UIImage(systemName: "nosign") }

    // MARK: Image Composition Instance Computed Properties
    /* ################################################################## */
    /**
     Whether the backing CGImage format stores alpha information.

     Includes alpha-only images and premultiplied formats. Does not scan pixels, so
     `true` does not imply that any pixel is transparent. Returns `false` when the
     image has no CGImage representation, including some CIImage-backed images.
     */
    var hasAlphaInformation: Bool {
        guard let cgImage = cgImage else { return false }
        let alpha = cgImage.alphaInfo
        return alpha == .first || alpha == .last || alpha == .premultipliedFirst || alpha == .premultipliedLast || alpha == .alphaOnly
    }

    // MARK: Pixel Information Instance Methods
    /* ################################################################## */
    /**
     Samples a one-point cell of the displayed image as a straight-alpha sRGB color.

     Coordinates start at the top-left of the oriented image, in points, and are
     rounded down to the containing point cell. Drawing honors `imageOrientation`
     and image scale, using nearest-neighbor sampling. A Retina image is sampled
     at one pixel per point, so this is not a raw backing-pixel lookup.
     Components are quantized to eight bits; extended
     color values are converted to standard sRGB. Fully transparent samples return
     `.clear` because their hidden RGB values cannot be recovered.

     Uses a four-byte output buffer. Drawing may still decode the source image;
     for many samples, render once into a reusable bitmap instead.

     - Parameter inPoint: A finite point with `0 <= x < size.width` and
       `0 <= y < size.height`.
     - Returns: The sampled color, or `nil` for an out-of-bounds point, invalid image
       dimensions, or failure to create a drawing context.
     */
    func getRGBColorOfThePixel(at inPoint: CGPoint) -> UIColor? {
        guard inPoint.x.isFinite, inPoint.y.isFinite,
              size.width.isFinite, size.height.isFinite,
              inPoint.x >= 0, inPoint.x < size.width,
              inPoint.y >= 0, inPoint.y < size.height,
              let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }

        // Own the bytes for the entire draw and read. The format is explicitly
        // 8-bit premultiplied RGBA, independent of the source image's byte order.
        var pixel = [UInt8](repeating: 0, count: 4)
        let rendered = pixel.withUnsafeMutableBytes { bytes -> Bool in
            guard let context = CGContext(data: bytes.baseAddress, width: 1, height: 1,
                                          bitsPerComponent: 8, bytesPerRow: 4, space: colorSpace,
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue)
            else { return false }
            context.interpolationQuality = .none
            context.translateBy(x: -floor(inPoint.x), y: floor(inPoint.y) + 1)
            context.scaleBy(x: 1, y: -1)
            UIGraphicsPushContext(context)
            defer { UIGraphicsPopContext() }
            draw(in: CGRect(origin: .zero, size: size))
            return true
        }
        guard rendered else { return nil }
        let alpha = CGFloat(pixel[3]) / 255
        guard alpha > 0 else { return .clear }
        return UIColor(red: min(1, CGFloat(pixel[0]) / CGFloat(pixel[3])),
                       green: min(1, CGFloat(pixel[1]) / CGFloat(pixel[3])),
                       blue: min(1, CGFloat(pixel[2]) / CGFloat(pixel[3])),
                       alpha: alpha)
    }

    // MARK: Sizing Instance Methods
    /* ################################################################## */
    /**
     Redraws the image to fit within a maximum point dimension without enlarging it.

     Preserves the aspect ratio. Even when the image already fits, returns a newly
     rendered image at the default renderer scale. See
     ``resized(toNewWidth:toNewHeight:)`` for output limits and rendering behavior.

     - Parameter toMaximumSize: The finite, positive maximum width or height, in points.
     - Returns: A resized image, or `nil` for invalid input or an oversized output.
     */
    func resized(toMaximumSize: CGFloat) -> UIImage? {
        guard toMaximumSize.isFinite, toMaximumSize > 0,
              size.width.isFinite, size.height.isFinite,
              size.width > 0, size.height > 0 else { return nil }
        let scaleX: CGFloat = toMaximumSize / size.width
        let scaleY: CGFloat = toMaximumSize / size.height
        return resized(toScaleFactor: min(1.0, min(scaleX, scaleY)))
    }

    /* ################################################################## */
    /**
     Redraws the image at a multiple of its current point size.

     This changes width and height proportionally. It does not set `UIImage.scale`.
     See ``resized(toNewWidth:toNewHeight:)`` for output limits and rendering behavior.

     - Parameter inScaleFactor: A finite, positive multiplier. For example, `0.5`
       halves both dimensions and `2` doubles them.
     - Returns: A resized image, or `nil` for invalid input or an oversized output.
     */
    func resized(toScaleFactor inScaleFactor: CGFloat) -> UIImage? {
        guard inScaleFactor.isFinite, inScaleFactor > 0 else { return nil }
        return resized(toNewWidth: size.width * inScaleFactor, toNewHeight: size.height * inScaleFactor)
    }

    /* ################################################################## */
    /**
     Redraws the image at a new point size, optionally preserving its aspect ratio.

     Provide one dimension to calculate the other proportionally. Providing both
     dimensions can stretch the image. Uses the default renderer display scale and
     standard color range (the Watch display scale and an sRGB Core Graphics bitmap
     on watchOS), preserves `renderingMode`, and draws the orientation into
     the output pixels. The result is static; animation frames, cap insets, and source
     metadata are not preserved.

     ```swift
     let thumbnail = photo.resized(toNewWidth: 120)
     ```

     - Parameters:
       - inNewWidth: The finite, positive target width in points, or `nil` to derive
         it from the height.
       - inNewHeight: The finite, positive target height in points, or `nil` to derive
         it from the width.
     - Returns: The rendered image, or `nil` when both dimensions are omitted,
       source or destination dimensions are invalid, a destination dimension is
       smaller than one output pixel, or the output would exceed 16,777,216 pixels
       at the renderer's scale (64 MiB of raw RGBA pixels).
     */
    func resized(toNewWidth inNewWidth: CGFloat? = nil, toNewHeight inNewHeight: CGFloat? = nil) -> UIImage? {
        guard inNewWidth != nil || inNewHeight != nil,
              size.width.isFinite, size.height.isFinite,
              size.width > 0, size.height > 0 else { return nil }
        let width = inNewWidth ?? (size.width * ((inNewHeight ?? size.height) / size.height))
        let height = inNewHeight ?? (size.height * ((inNewWidth ?? size.width) / size.width))
        let destinationSize = CGSize(width: width, height: height)
        return _rvsRenderImage(size: destinationSize) { _ in
            draw(in: CGRect(origin: .zero, size: destinationSize), blendMode: .normal, alpha: 1)
        }?.withRenderingMode(renderingMode)
    }
}

/* ###################################################################################################################################### */
// MARK: - UIColor Extension -
/* ###################################################################################################################################### */
/**
 Parse, format, inspect, and interpolate colors.

 Dynamic colors resolve using the current trait environment when their components
 are read. Resolve a color explicitly before using these helpers if a particular
 trait collection is required. Pattern colors do not support every conversion.
 */
public extension UIColor {
    // MARK: Convenience Initializers
    /* ################################################################## */
    /**
     Creates an sRGB color from exactly `#RRGGBB` or `#RRGGBBAA`.

     Accepts uppercase or lowercase ASCII hex digits. Six-digit input is opaque;
     eight-digit input places alpha last. No shorthand, whitespace, or `0x` prefix
     is accepted.

     ```swift
     let accent = UIColor(hex: "#336699")
     let translucentAccent = UIColor(hex: "#33669980")
     ```

     - Parameter inHexNumber: The complete hex string, including its leading `#`.
     - Returns: The parsed color, or `nil` for any invalid character or length.
     */
    convenience init?(hex inHexNumber: String) {
        let bytes = inHexNumber.utf8
        guard (bytes.count == 7 || bytes.count == 9), bytes.first == 35,
              bytes.dropFirst().allSatisfy({ (48...57).contains($0) || (65...70).contains($0) || (97...102).contains($0) }),
              var value = UInt64(inHexNumber.dropFirst(), radix: 16) else { return nil }
        if bytes.count == 7 { value = (value << 8) | 0xff }
        self.init(red: CGFloat((value >> 24) & 0xff) / 255,
                  green: CGFloat((value >> 16) & 0xff) / 255,
                  blue: CGFloat((value >> 8) & 0xff) / 255,
                  alpha: CGFloat(value & 0xff) / 255)
    }

    // MARK: Color Information Instance Computed Properties
    /* ################################################################## */
    /**
     The color as an uppercase `#RRGGBBAA` string, or an empty string if conversion fails.

     Converts to RGB, clamps extended-range components to `0...1`, and rounds to the
     nearest eight-bit value. Alpha is last. This is a lossy standard-range
     representation of wide-gamut colors. Nonfinite components and colors that cannot
     convert to RGB, such as pattern colors, produce an empty string.
     */
    var hexValue: String {
        var (r, g, b, a): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        guard getRed(&r, green: &g, blue: &b, alpha: &a) else { return "" }

        guard [r, g, b, a].allSatisfy({ $0.isFinite }) else { return "" }
        func byte(_ component: CGFloat) -> UInt32 {
            UInt32((min(1, max(0, component)) * 255).rounded())
        }
        let value = (byte(r) << 24) | (byte(g) << 16) | (byte(b) << 8) | byte(a)
        return String(format: "#%08X", value)
    }

    /* ################################################################## */
    /**
     Whether the color's alpha is exactly zero.

     Uses the CGColor alpha component, including for pattern colors. Does not inspect
     the pixels of a pattern image; a transparent pattern can still have a nonzero
     color alpha.
     */
    var isClear: Bool {
        cgColor.alpha == 0
    }

    /* ################################################################## */
    /**
     Whether the color converts to HSB with zero saturation.

     Black, white, and gray are monochrome regardless of alpha. Hue alone is not used:
     red has a hue of zero but is not monochrome. Returns `false` if conversion fails.
     */
    var isMonochrome: Bool {
        var (h, s, b, a): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        return getHue(&h, saturation: &s, brightness: &b, alpha: &a) && s == 0
    }

    /* ################################################################## */
    /**
     The color's red, green, blue, and alpha components.

     Returns named tuple elements `r`, `g`, `b`, and `a`. RGB components may lie
     outside `0...1` for extended-range colors. Returns four zeros if conversion
     fails; that fallback is indistinguishable from transparent black.
     */
    var rgba: (r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat) {
        var (r, g, b, a): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        return getRed(&r, green: &g, blue: &b, alpha: &a) ? (r: r, g: g, b: b, a: a) : (r: 0, g: 0, b: 0, a: 0)
    }

    /* ################################################################## */
    /**
     The color's hue, saturation, brightness, and alpha components.

     Returns named tuple elements `h`, `s`, `b`, and `a` using UIKit's HSB conversion.
     Brightness is not HSL lightness. Returns four zeros if conversion fails; that
     fallback is indistinguishable from transparent black.
     */
    var hsba: (h: CGFloat, s: CGFloat, b: CGFloat, a: CGFloat) {
        var (h, s, b, a): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        return getHue(&h, saturation: &s, brightness: &b, alpha: &a) ? (h: h, s: s, b: b, a: a) : (h: 0, s: 0, b: 0, a: 0)
    }

    /* ################################################################## */
    /**
     A color formed by subtracting each RGB component from one, preserving alpha.

     This arithmetic inversion is not a perceptual contrast calculation. Dynamic
     colors become a resolved color, and colors that cannot convert to RGB return
     `.clear`.
     */
    var inverted: UIColor {
        var (r, g, b, a): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        return getRed(&r, green: &g, blue: &b, alpha: &a) ? UIColor(red: 1.0-r, green: 1.0-g, blue: 1.0-b, alpha: a) : .clear
    }

    // MARK: Color Computation Instance Methods
    /* ################################################################## */
    /**
     Interpolates color components and alpha between this color and another color.

     The default uses HSB (HSV), despite the legacy `isHSL` argument label. Hue is
     interpolated linearly, without choosing the shortest path around the hue circle.
     RGB mode interpolates UIKit's RGB components without linear-light correction.
     Neither mode guarantees a perceptually uniform transition.

     - Parameters:
       - inColor: The other endpoint.
       - inSamplePoint: The fraction toward the other color; defaults to `0.5`.
         Values below zero (including negative infinity) return this color; values
         above one (including positive infinity) return the other color. NaN returns
         this color.
       - inIsHSL: `true` to interpolate hue, saturation, brightness, and alpha;
         `false` to interpolate red, green, blue, and alpha. Defaults to `true`.
     - Returns: The interpolated color. At the endpoints, returns the corresponding
       input color. If either required color conversion fails, returns this color.
     */
    func intermediateColor(otherColor inColor: UIColor, samplePoint inSamplePoint: CGFloat = 0.5, isHSL inIsHSL: Bool = true) -> UIColor {
        guard !inSamplePoint.isNaN else { return self }
        let samplePoint = max(0, min(1, inSamplePoint))

        guard 0 < samplePoint else { return self }
        guard 1 > samplePoint else { return inColor }

        if inIsHSL {
            var (h1, s1, b1, a1): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
            var (h2, s2, b2, a2): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
            guard getHue(&h1, saturation: &s1, brightness: &b1, alpha: &a1),
                  inColor.getHue(&h2, saturation: &s2, brightness: &b2, alpha: &a2)
            else { return self }

            return UIColor(hue: CGFloat(h1 + (h2 - h1) * samplePoint),
                           saturation: CGFloat(s1 + (s2 - s1) * samplePoint),
                           brightness: CGFloat(b1 + (b2 - b1) * samplePoint),
                           alpha: CGFloat(a1 + (a2 - a1) * samplePoint)
            )
        } else {
            var (r1, g1, b1, a1): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
            var (r2, g2, b2, a2): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
            guard getRed(&r1, green: &g1, blue: &b1, alpha: &a1),
                  inColor.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
            else { return self }

            return UIColor(red: CGFloat(r1 + (r2 - r1) * samplePoint),
                           green: CGFloat(g1 + (g2 - g1) * samplePoint),
                           blue: CGFloat(b1 + (b2 - b1) * samplePoint),
                           alpha: CGFloat(a1 + (a2 - a1) * samplePoint)
            )
        }
    }
}

/* ###################################################################################################################################### */
// MARK: - Bundle Extension -
/* ###################################################################################################################################### */
/**
 Load a primary app icon from the receiving bundle's metadata and resources.
 */
public extension Bundle {
    /* ################################################################## */
    /**
     The first loadable primary app icon, searching the bundle's declared files in reverse order.

     Reads `CFBundleIcons` / `CFBundlePrimaryIcon` / `CFBundleIconFiles` from this
     bundle, using `CFBundleIcons~ipad` on iPad when present. Image lookup is scoped
     to the receiving bundle. Array order does not guarantee the highest resolution.

     Returns `nil` when icon metadata or an image is unavailable. Does not retrieve
     the currently selected alternate icon or synthesize icons absent from the file list.
     */
    var appIcon: UIImage? {
        var iconKey = "CFBundleIcons"
        #if os(iOS)
            if UIDevice.current.userInterfaceIdiom == .pad,
               infoDictionary?["CFBundleIcons~ipad"] != nil {
                iconKey = "CFBundleIcons~ipad"
            }
        #endif
        guard let icons = infoDictionary?[iconKey] as? [String: Any],
              let primaryIcon = icons["CFBundlePrimaryIcon"] as? [String: Any],
              let iconFiles = primaryIcon["CFBundleIconFiles"] as? [String] else { return nil }
        for name in iconFiles.reversed() {
            #if os(watchOS)
                if let image = UIImage(named: name, in: self, variableValue: 0, configuration: nil) { return image }
            #else
                if let image = UIImage(named: name, in: self, compatibleWith: nil) { return image }
            #endif
        }
        return nil
    }
}
