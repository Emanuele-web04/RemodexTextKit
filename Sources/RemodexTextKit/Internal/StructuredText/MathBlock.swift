import SwiftUI

extension StructuredText {
  struct MathBlock: View {
    @Environment(\.paragraphStyle) private var paragraphStyle
    @Environment(\.mathProperties) private var mathProperties

    private let content: AttributedSubstring

    init(_ content: AttributedSubstring) {
      self.content = content
    }

    var body: some View {
      let configuration = BlockStyleConfiguration(
        label: .init(label),
        indentationLevel: indentationLevel
      )
      let resolvedStyle = paragraphStyle.resolve(configuration: configuration)

      AnyView(resolvedStyle)
        .layoutValue(key: BlockAlignmentKey.self, value: mathProperties.textAlignment)
    }

    private var label: some View {
      MathBlockContent(AttributedString(content))
    }

    private var indentationLevel: Int {
      content.presentationIntent?.indentationLevel ?? 0
    }
  }

  /// Renders a display math block at its natural width when it fits (preserving block alignment
  /// and cross-block selection) and falls back to horizontal scrolling inside `Overflow` when
  /// the equation is wider than the available container width.
  struct MathBlockContent: View {
    @Environment(\.overflowMode) private var overflowMode

    private let content: AttributedString

    init(_ content: AttributedString) {
      self.content = content
    }

    var body: some View {
      WithInlineStyle(content) { styledContent in
        if overflowMode == .scroll {
          ViewThatFits(in: .horizontal) {
            TextFragment(styledContent, adaptsToContainerWidth: false)
            Overflow {
              TextFragment(styledContent, adaptsToContainerWidth: false)
                .fixedSize(horizontal: false, vertical: true)
            }
          }
        } else {
          TextFragment(styledContent)
        }
      }
    }
  }
}
