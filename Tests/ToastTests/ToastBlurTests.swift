import XCTest
import UIKit
import VisualEffectView
@testable import Toast

@MainActor
final class ToastBlurTests: XCTestCase {
    private func host() -> UIView { UIView(frame: CGRect(x: 0, y: 0, width: 390, height: 844)) }

    func testDefaultAndInvalidRadiiKeepOriginalBackground() throws {
        for radius: CGFloat? in [nil, -1, .nan, .infinity] {
            var style = ToastStyle()
            style.blurRadius = radius
            style.backgroundColor = .red
            let toast = try host().toastViewForMessage("Saved", title: nil, image: nil, style: style)
            XCTAssertEqual(toast.backgroundColor, .red)
            XCTAssertFalse(toast.subviews.contains { $0 is VisualEffectView })
        }
    }

    func testBlurIsBehindSharpContentClippedAndResizesWithoutClippingShadow() throws {
        for radius: CGFloat in [0, 32] {
            var style = ToastStyle()
            style.blurRadius = radius
            style.cornerRadius = 12
            style.displayShadow = true
            let toast = try host().toastViewForMessage("Message", title: "Title", image: UIImage(systemName: "checkmark"), style: style)
            let blur = try XCTUnwrap(toast.subviews.first as? VisualEffectView)
            XCTAssertEqual(blur.blurRadius, radius, accuracy: 0.01)
            XCTAssertEqual(blur.backgroundColor, style.backgroundColor)
            XCTAssertEqual(toast.backgroundColor, .clear)
            XCTAssertEqual(blur.frame, toast.bounds)
            XCTAssertEqual(blur.layer.cornerRadius, 12)
            XCTAssertTrue(blur.clipsToBounds)
            XCTAssertFalse(blur.isUserInteractionEnabled)
            XCTAssertFalse(toast.clipsToBounds)
            XCTAssertGreaterThan(toast.layer.shadowOpacity, 0)
            XCTAssertEqual(toast.subviews.compactMap { $0 as? UILabel }.count, 2)
            XCTAssertTrue(toast.subviews.contains { $0 is UIImageView })
            toast.bounds.size = CGSize(width: 280, height: 100)
            toast.layoutIfNeeded()
            XCTAssertEqual(blur.frame, toast.bounds)
        }
    }

    func testActivitySupportsBlurAndLegacyStyle() throws {
        let old = ToastManager.shared.style
        defer { ToastManager.shared.style = old }
        for radius: CGFloat? in [nil, 32] {
            var style = ToastStyle()
            style.blurRadius = radius
            style.activityBackgroundColor = .red.withAlphaComponent(0.69)
            style.fadeDuration = 0
            ToastManager.shared.style = style
            let parent = host()
            parent.makeToastActivity(.center)
            let activity = try XCTUnwrap(parent.subviews.first)
            let blur = activity.subviews.first as? VisualEffectView
            XCTAssertEqual(blur != nil, radius != nil)
            XCTAssertEqual(blur?.backgroundColor ?? activity.backgroundColor, style.activityBackgroundColor)
            let spinner = try XCTUnwrap(activity.subviews.compactMap { $0 as? UIActivityIndicatorView }.first)
            XCTAssertTrue(spinner.isAnimating)
            parent.makeToastActivity(.center)
            XCTAssertEqual(parent.subviews.count, 1)
            parent.hideToastActivity()
        }
    }

    func testUpdatingToastPreservesBlurAndSwitchesBackToPlainBackground() async throws {
        let oldStyle = ToastManager.shared.style
        let oldUpdate = ToastManager.shared.isUpdateEnabled
        defer {
            ToastManager.shared.style = oldStyle
            ToastManager.shared.isUpdateEnabled = oldUpdate
        }
        ToastManager.shared.isUpdateEnabled = true
        ToastManager.shared.style.fadeDuration = 0
        let parent = host()
        var style = ToastStyle()
        parent.makeToast("Original", duration: 10, style: style)
        // Wait for the initial show completion to install its timer.
        try await Task.sleep(nanoseconds: 30_000_000)
        let original = try XCTUnwrap(parent.subviews.first)
        style.blurRadius = 32
        style.backgroundColor = .red.withAlphaComponent(0.69)
        style.cornerRadius = 6
        parent.makeToast("A longer replacement message", duration: 10, style: style)
        XCTAssertEqual(parent.subviews.count, 1)
        XCTAssertTrue(parent.subviews.first === original)
        let blur = try XCTUnwrap(original.subviews.first as? VisualEffectView)
        XCTAssertEqual(blur.blurRadius, 32, accuracy: 0.01)
        XCTAssertEqual(blur.backgroundColor, style.backgroundColor)
        XCTAssertEqual(blur.frame, original.bounds)
        XCTAssertEqual(original.layer.cornerRadius, 6)
        XCTAssertEqual(original.subviews.compactMap { ($0 as? UILabel)?.text }, ["A longer replacement message"])
        style.blurRadius = nil
        style.backgroundColor = .blue
        parent.makeToast("Plain again", duration: 0.05, style: style)
        XCTAssertEqual(original.backgroundColor, .blue)
        XCTAssertFalse(original.subviews.contains { $0 is VisualEffectView })
        try await Task.sleep(nanoseconds: 200_000_000)
        XCTAssertTrue(parent.subviews.isEmpty)
    }
}
