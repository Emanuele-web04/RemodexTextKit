#if os(macOS)
  import AppKit
  import SwiftUI
  import Testing

  @testable import RemodexTextKit

  @MainActor
  struct BlockLayoutClampingTests {
    @Test func blockVStackClampsOverflowingChildToProposedWidth() {
      let view = StructuredText.BlockVStack {
        Color.red
          .frame(width: 600, height: 24)
        Text("Short paragraph")
      }

      let size = measuredSize(view, width: 320)

      #expect(size.width <= 320.5)
    }

    @Test func containerWidthTableWrapsDuringInitialMeasurement() {
      let table = StructuredText(
        markdown: """
          | Name | Details |
          | --- | --- |
          | Alpha | An example with enough words to wrap across several lines on a phone. |
          | Beta | A final row whose last line must be visible below a wrapped row. |
          """
      )
      .remodex.tableStyle(.overflow(relativeWidth: 1))
      .remodex.overflowMode(.scroll)

      let narrow = measuredSize(table, width: 320)
      let wide = measuredSize(table, width: 900)

      #expect(narrow.width <= 320.5)
      #expect(narrow.height > wide.height)
    }

    @Test func shortDisplayMathKeepsCompactWidth() {
      let view = StructuredText(
        markdown: "$$a^2 + b^2 = c^2$$",
        syntaxExtensions: [.math]
      )
      .remodex.overflowMode(.scroll)

      let size = measuredSize(view, width: 360)

      #expect(size.width > 0)
      #expect(size.width < 260)
    }

    @Test func wideDisplayMathStaysWithinProposedWidth() {
      let wideEquation = """
        $$\\int_{0}^{\\infty} \\frac{x^{s-1}}{e^x - 1}\\,dx = \\Gamma(s)\\zeta(s) = \\sum_{n=1}^{\\infty} \\frac{\\Gamma(s)}{n^s} = \\prod_{p} \\frac{\\Gamma(s)}{1 - p^{-s}}$$
        """
      let view = StructuredText(
        markdown: wideEquation,
        syntaxExtensions: [.math]
      )
      .remodex.overflowMode(.scroll)

      let unboundedWidth = measuredSize(view, width: 2_000).width
      let constrainedSize = measuredSize(view, width: 280)

      #expect(unboundedWidth > 280)
      #expect(constrainedSize.width <= 280.5)
      #expect(constrainedSize.height > 0)
    }

    @Test func wideMathCodeBlockStaysWithinProposedWidth() {
      let wideMathCode = """
        ```math
        \\begin{pmatrix} a_{11} + b_{11} & a_{12} + b_{12} & a_{13} + b_{13} & a_{14} + b_{14} & a_{15} + b_{15} \\\\ c_{21} + d_{21} & c_{22} + d_{22} & c_{23} + d_{23} & c_{24} + d_{24} & c_{25} + d_{25} \\end{pmatrix}
        ```
        """
      let view = StructuredText(
        markdown: wideMathCode,
        syntaxExtensions: [.math]
      )
      .remodex.overflowMode(.scroll)

      let constrainedSize = measuredSize(view, width: 280)

      #expect(constrainedSize.width <= 280.5)
      #expect(constrainedSize.height > 0)
    }

    private func measuredSize(_ view: some View, width: CGFloat) -> CGSize {
      let host = NSHostingController(
        rootView: view.fixedSize(horizontal: false, vertical: true)
      )
      return host.sizeThatFits(in: CGSize(width: width, height: 100_000))
    }
  }
#endif
