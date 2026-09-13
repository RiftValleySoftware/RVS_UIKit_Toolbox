import XCTest
import UIKit
import RVS_UIKit_Toolbox

@MainActor
final class RVS_UIKit_ToolboxTests: XCTestCase {
    private func assertColor(_ color: UIColor?, _ expected: UIColor,
                             file: StaticString = #filePath, line: UInt = #line) {
        guard let color = color else {
            XCTFail("Expected a color", file: file, line: line)
            return
        }
        let actual = color.rgba
        let expected = expected.rgba
        XCTAssertEqual(actual.r, expected.r, accuracy: 0.01, file: file, line: line)
        XCTAssertEqual(actual.g, expected.g, accuracy: 0.01, file: file, line: line)
        XCTAssertEqual(actual.b, expected.b, accuracy: 0.01, file: file, line: line)
        XCTAssertEqual(actual.a, expected.a, accuracy: 0.01, file: file, line: line)
    }

    private func quadrants(scale: CGFloat = 1) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.preferredRange = .standard
        return UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2), format: format).image { context in
            for (index, color) in [UIColor.red, .green, .blue, .yellow].enumerated() {
                color.setFill()
                context.fill(CGRect(x: index % 2, y: index / 2, width: 1, height: 1))
            }
        }
    }

    func testHexParsingRequiresAllCharactersAndExactLength() {
        for input in ["", "#FFF", "#1234567", "#12ZZZZ", "#123456ZZ", "# 1234567",
                      "#0x123456", "123456", " #123456", "#123456\n", "#１２３４５６"] {
            XCTAssertNil(UIColor(hex: input), input)
        }
        XCTAssertEqual(UIColor(hex: "#aBcDeF")?.hexValue, "#ABCDEFFF")
        XCTAssertEqual(UIColor(hex: "#12345678")?.hexValue, "#12345678")
        XCTAssertEqual(UIColor(hex: "#00000000")?.hexValue, "#00000000")
    }

    func testHexRoundTripsEveryEightBitComponent() {
        for value in 0...255 {
            let hex = String(format: "#%02X%02X%02X%02X", value, 255 - value, value, value)
            XCTAssertEqual(UIColor(hex: hex)?.hexValue, hex)
        }
        XCTAssertEqual(UIColor(white: 0.5, alpha: 0.5).hexValue, "#80808080")
    }

    func testHexFormattingClampsWideGamutComponents() {
        XCTAssertEqual(UIColor(displayP3Red: 0, green: 1, blue: 0, alpha: 1).hexValue, "#00FF00FF")
        XCTAssertEqual(UIColor(patternImage: quadrants()).hexValue, "")
    }

    func testClearAndMonochromeClassifications() {
        XCTAssertTrue(UIColor.clear.isClear)
        XCTAssertTrue(UIColor.red.withAlphaComponent(0).isClear)
        XCTAssertFalse(UIColor.red.isClear)
        XCTAssertFalse(UIColor(patternImage: quadrants()).isClear)
        XCTAssertTrue(UIColor(patternImage: quadrants()).withAlphaComponent(0).isClear)
        for color in [UIColor.black, .white, .gray, .clear] { XCTAssertTrue(color.isMonochrome) }
        for color in [UIColor.red, .green, .blue, UIColor(patternImage: quadrants())] {
            XCTAssertFalse(color.isMonochrome)
        }
    }

    func testNavigationUsesReceiverPosition() {
        let root = UIViewController(), middle = UIViewController(), top = UIViewController()
        let navigation = UINavigationController()
        navigation.viewControllers = [root, middle, top]
        XCTAssertNil(root.previousViewController)
        XCTAssertTrue(middle.previousViewController === root)
        XCTAssertTrue(top.previousViewController === middle)
        XCTAssertNil(UIViewController().previousViewController)
        navigation.viewControllers = [root, top]
        XCTAssertTrue(top.previousViewController === root)
    }

    func testResponderHelpersDoNotLoadControllerView() {
        let controller = UIViewController()
        XCTAssertNil(controller.currentFirstResponder)
        controller.resignAllFirstResponders()
        XCTAssertFalse(controller.isViewLoaded)
    }

    func testResponderTraversalVisitsEachViewOnce() {
        final class ResponderView: UIView {
            var checks = 0
            var active = false
            override var isFirstResponder: Bool {
                checks += 1
                return active
            }
        }
        let chain = (0..<12).map { _ in ResponderView() }
        for index in 1..<chain.count { chain[index - 1].addSubview(chain[index]) }
        chain.last?.active = true
        XCTAssertTrue(chain[0].currentFirstResponder === chain.last)
        XCTAssertTrue(chain.allSatisfy { $0.checks == 1 })
    }

    func testNilBorderColorClearsLayer() {
        let view = UIView()
        view.borderColor = .red
        XCTAssertNotNil(view.layer.borderColor)
        view.borderColor = nil
        XCTAssertNil(view.layer.borderColor)
    }

    func testAspectConstraintUsesHeightDividedByWidth() {
        let view = UIView()
        for ratio: CGFloat in [0, -1, .nan, .infinity, -.infinity] {
            XCTAssertNil(view.autoLayoutAspectConstraint(aspectRatio: ratio))
        }
        let constraint = view.autoLayoutAspectConstraint(aspectRatio: 9.0 / 16.0)
        XCTAssertEqual(constraint?.firstAttribute, .height)
        XCTAssertEqual(constraint?.secondAttribute, .width)
        XCTAssertEqual(constraint?.multiplier, 9.0 / 16.0)
        XCTAssertEqual(constraint?.isActive, false)
    }

    func testPlaceholderTracksProgrammaticAndNotifiedEdits() {
        let editor = RVS_PlaceholderTextView(frame: CGRect(x: 0, y: 0, width: 240, height: 120), textContainer: nil)
        editor.placeholder = "Hint"
        editor.layoutIfNeeded()
        XCTAssertTrue(editor.placeholderLabel.superview === editor)
        XCTAssertFalse(editor.placeholderLabel.isHidden)
        editor.text = "Entered text"
        XCTAssertTrue(editor.placeholderLabel.isHidden)
        editor.text = ""
        XCTAssertFalse(editor.placeholderLabel.isHidden)
        editor.attributedText = NSAttributedString(string: "Attributed text")
        XCTAssertTrue(editor.placeholderLabel.isHidden)
        editor.attributedText = NSAttributedString(string: "")
        XCTAssertFalse(editor.placeholderLabel.isHidden)
        editor.textStorage.setAttributedString(NSAttributedString(string: "User edit"))
        NotificationCenter.default.post(name: UITextView.textDidChangeNotification, object: editor)
        XCTAssertTrue(editor.placeholderLabel.isHidden)
    }

    func testPlaceholderLayoutTracksFontInsetsAndCustomization() {
        let editor = RVS_PlaceholderTextView(frame: CGRect(x: 0, y: 0, width: 240, height: 120), textContainer: nil)
        editor.placeholder = "Hint"
        editor.font = .boldSystemFont(ofSize: 23)
        editor.useSystemFont = false
        editor.textAlignment = .right
        editor.textContainerInset = UIEdgeInsets(top: 19, left: 13, bottom: 11, right: 17)
        editor.textContainer.lineFragmentPadding = 7
        editor.placeholderLabel.textColor = .red
        for index in 0..<5 {
            editor.placeholder = "Hint \(index)"
            editor.layoutIfNeeded()
        }
        XCTAssertEqual(editor.placeholderLabel.font, editor.font)
        XCTAssertEqual(editor.placeholderLabel.textAlignment, .right)
        XCTAssertEqual(editor.placeholderLabel.frame.minX, 20)
        XCTAssertEqual(editor.placeholderLabel.frame.minY, 19)
        XCTAssertEqual(editor.placeholderLabel.frame.width, 196)
        XCTAssertEqual(editor.placeholderLabel.textColor, .red)
        XCTAssertEqual(editor.subviews.filter { $0 === editor.placeholderLabel }.count, 1)
        editor.font = .systemFont(ofSize: 30)
        editor.layoutIfNeeded()
        XCTAssertEqual(editor.placeholderLabel.font.pointSize, 30)
    }

    func testPlaceholderCanBeDecoded() throws {
        let editor = RVS_PlaceholderTextView(frame: .zero, textContainer: nil)
        let data = try NSKeyedArchiver.archivedData(withRootObject: editor, requiringSecureCoding: false)
        let decoder = try NSKeyedUnarchiver(forReadingFrom: data)
        decoder.requiresSecureCoding = false
        defer { decoder.finishDecoding() }
        let decoded = try XCTUnwrap(decoder.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? RVS_PlaceholderTextView)
        decoded.placeholder = "Restored hint"
        decoded.layoutIfNeeded()
        XCTAssertEqual(decoded.placeholderLabel.text, "Restored hint")
        XCTAssertTrue(decoded.placeholderLabel.superview === decoded)
    }

    func testRenderingRejectsInvalidAndExcessiveSizes() throws {
        let image = try XCTUnwrap(UIImage(color: .red, size: CGSize(width: 2, height: 1)))
        for value: CGFloat in [0, -1, .nan, .infinity, -.infinity, .greatestFiniteMagnitude, 1e-100] {
            XCTAssertNil(UIImage(color: .red, size: CGSize(width: value, height: 1)))
            XCTAssertNil(image.resized(toNewWidth: value))
            XCTAssertNil(image.resized(toNewHeight: value))
            XCTAssertNil(image.resized(toScaleFactor: value))
        }
        for value: CGFloat in [0, -1, .nan, .infinity, -.infinity] {
            XCTAssertNil(image.resized(toMaximumSize: value))
        }
        XCTAssertNil(UIImage(color: .red, size: CGSize(width: 100_000, height: 100_000)))
        XCTAssertNil(image.resized(toNewWidth: 100_000, toNewHeight: 100_000))
        XCTAssertNil(image.resized())
        XCTAssertNil(UIImage().resized(toNewWidth: 10))
    }

    func testResizingUsesPointsAndPreservesRenderingMode() throws {
        let source = try XCTUnwrap(UIImage(color: .red, size: CGSize(width: 20, height: 10)))
            .withRenderingMode(.alwaysTemplate)
        XCTAssertEqual(source.resized(toNewWidth: 10)?.size, CGSize(width: 10, height: 5))
        XCTAssertEqual(source.resized(toNewHeight: 5)?.size, CGSize(width: 10, height: 5))
        XCTAssertEqual(source.resized(toNewWidth: 10, toNewHeight: 10)?.size, CGSize(width: 10, height: 10))
        XCTAssertEqual(source.resized(toScaleFactor: 2)?.size, CGSize(width: 40, height: 20))
        XCTAssertEqual(source.resized(toMaximumSize: 10)?.size, CGSize(width: 10, height: 5))
        XCTAssertEqual(source.resized(toMaximumSize: 100)?.size, source.size)
        XCTAssertEqual(source.resized(toNewWidth: 10)?.renderingMode, .alwaysTemplate)
        let resized = try XCTUnwrap(source.resized(toNewWidth: 10))
        XCTAssertEqual(CGFloat(try XCTUnwrap(resized.cgImage).width), resized.size.width * resized.scale)
    }

    func testPixelSamplingUsesTopLeftPointsAndImageOrientation() throws {
        for scale: CGFloat in [1, 2, 3] {
            let source = quadrants(scale: scale)
            assertColor(source.getRGBColorOfThePixel(at: .zero), .red)
            assertColor(source.getRGBColorOfThePixel(at: CGPoint(x: 1, y: 0)), .green)
            assertColor(source.getRGBColorOfThePixel(at: CGPoint(x: 0, y: 1)), .blue)
            assertColor(source.getRGBColorOfThePixel(at: CGPoint(x: 1.9, y: 1.9)), .yellow)
            let rotated = UIImage(cgImage: try XCTUnwrap(source.cgImage), scale: scale, orientation: .down)
            assertColor(rotated.getRGBColorOfThePixel(at: .zero), .yellow)
        }
        let source = quadrants()
        for point in [CGPoint(x: -1, y: 0), CGPoint(x: 2, y: 0), CGPoint(x: 0, y: 2),
                      CGPoint(x: CGFloat.nan, y: 0), CGPoint(x: 0, y: CGFloat.infinity)] {
            XCTAssertNil(source.getRGBColorOfThePixel(at: point))
        }
    }

    func testPixelSamplingUnpremultipliesAlpha() throws {
        let color = UIColor(red: 1, green: 0.5, blue: 0, alpha: 0.5)
        let translucent = try XCTUnwrap(UIImage(color: color))
        assertColor(translucent.getRGBColorOfThePixel(at: .zero), color)
        let clear = try XCTUnwrap(UIImage(color: .clear))
        assertColor(clear.getRGBColorOfThePixel(at: .zero), .clear)
        XCTAssertTrue(clear.hasAlphaInformation)
    }

    func testInterpolationDocumentsHSBAndHandlesNonfiniteFractions() {
        assertColor(UIColor.red.intermediateColor(otherColor: .blue, samplePoint: 0.5), .green)
        assertColor(UIColor.red.intermediateColor(otherColor: .blue, samplePoint: 0.5, isHSL: false),
                    UIColor(red: 0.5, green: 0, blue: 0.5, alpha: 1))
        assertColor(UIColor.red.intermediateColor(otherColor: .blue, samplePoint: .nan), .red)
        assertColor(UIColor.red.intermediateColor(otherColor: .blue, samplePoint: -.infinity), .red)
        assertColor(UIColor.red.intermediateColor(otherColor: .blue, samplePoint: .infinity), .blue)
    }

    func testAppIconIsLoadedFromReceivingBundleAndSkipsMissingFiles() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".bundle")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let iconName = "ReviewIcon-" + UUID().uuidString
        let info: [String: Any] = ["CFBundleIdentifier": "test." + UUID().uuidString,
                                   "CFBundleIcons": ["CFBundlePrimaryIcon": ["CFBundleIconFiles": [iconName, "MissingIcon"]]]]
        let data = try PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
        try data.write(to: directory.appendingPathComponent("Info.plist"))
        try XCTUnwrap(quadrants().pngData()).write(to: directory.appendingPathComponent(iconName + ".png"))
        let bundle = try XCTUnwrap(Bundle(path: directory.path))
        let icon = try XCTUnwrap(bundle.appIcon)
        assertColor(icon.getRGBColorOfThePixel(at: .zero), .red)
    }
}
