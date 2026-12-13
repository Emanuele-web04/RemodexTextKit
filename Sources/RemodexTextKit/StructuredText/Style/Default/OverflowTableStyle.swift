import SwiftUI

extension StructuredText {
  /// A table style that enables horizontal scrolling with a relative max width ratio.
  ///
  /// Use ``RemodexNamespace/overflowMode(_:)`` to switch between scrolling and wrapping.
  public struct OverflowTableStyle: TableStyle {
    private static let borderWidth: CGFloat = 1

    private let relativeWidth: CGFloat

    /// Creates an overflow table style.
    ///
    /// - Parameter relativeWidth: The maximum width ratio relative to the scroll container width.
    ///   Defaults to `1.5`. Pass `.infinity` to let the table keep its ideal width; the container
    ///   width is then never measured.
    public init(relativeWidth: CGFloat = 1.5) {
      self.relativeWidth = relativeWidth
    }

    public func makeBody(configuration: Configuration) -> some View {
      TableBody(label: configuration.label, relativeWidth: relativeWidth)
        .environment(
          \.tableDividers, .init(color: DynamicColor.grayTertiary, thickness: Self.borderWidth)
        )
        .remodex.blockSpacing(.fontScaled(top: 1.6, bottom: 1.6))
    }

    private struct TableBody: View {
      @Environment(\.overflowMode) private var mode
      let label: Configuration.Label
      let relativeWidth: CGFloat

      var body: some View {
        let grid = label.fixedSize(horizontal: false, vertical: true)
        if mode == .scroll, relativeWidth == 1 {
          // A scroll view's width ruler is unavailable during initial sizing. Measuring
          // the grid at its ideal width then underestimates the height of wrapped rows.
          // Use the parent's width directly unless even the minimum columns need scrolling.
          let fittedGrid = FittingGrid { grid }.padding(borderWidth)
          ViewThatFits(in: .horizontal) {
            fittedGrid
            Overflow { fittedGrid }
          }
          .frame(maxWidth: .infinity, alignment: .leading)
        } else {
          Overflow(reportsContainerWidth: false) { state in
            grid
              .modifier(OverflowWidthLimit(relativeWidth: state == .wrap ? nil : relativeWidth))
              .padding(borderWidth)
          }
        }
      }
    }

    // ViewThatFits probes ideal width first. Offer the narrowest readable grid for
    // that probe and for horizontal scrolling, then wrap at the actual finite width.
    private struct FittingGrid: Layout {
      func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        subviews.first?.sizeThatFits(gridProposal(proposal)) ?? .zero
      }

      func placeSubviews(
        in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()
      ) {
        subviews.first?.place(at: bounds.origin, proposal: gridProposal(proposal))
      }

      private func gridProposal(_ proposal: ProposedViewSize) -> ProposedViewSize {
        .init(width: proposal.width ?? 0, height: nil)
      }
    }
  }
}

extension StructuredText.TableStyle where Self == StructuredText.OverflowTableStyle {
  /// A table style that enables horizontal scrolling with a relative max width.
  public static var overflow: Self {
    .init()
  }

  /// A table style that enables horizontal scrolling with a relative max width.
  ///
  /// - Parameter relativeWidth: The maximum width ratio relative to the scroll container width.
  public static func overflow(relativeWidth: CGFloat) -> Self {
    .init(relativeWidth: relativeWidth)
  }
}

@available(tvOS, unavailable)
@available(watchOS, unavailable)
#Preview {
  StructuredText(
    markdown: """
      The sky above the port was the color of television, tuned to a dead channel.

      Sloth speed  | Description                           | Notes
      ------------ | ------------------------------------- | ---------------------------------------------
      `slow`       | Moves slightly faster than a snail    | Good for sightseeing along the waterfront.
      `medium`     | Moves at an average speed             | Balanced choice for day-to-day commuting.
      `fast`       | Moves faster than a hare              | Best for urgent deliveries across town.
      `supersonic` | Moves faster than the speed of sound  | Only for the bravest sloths.

      It was a bright cold day in April, and the clocks were striking thirteen.
      """
  )
  .padding()
  .remodex.tableStyle(.overflow)
}
