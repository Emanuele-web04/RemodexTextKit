import Foundation
import Testing

@testable import RemodexTextKit

struct PatternTokenizerTests {
  @Test func text() throws {
    // given
    let tokenizer = PatternTokenizer(patterns: [.emoji])

    // when
    let tokens = try tokenizer.tokenize("Hello world")

    // then
    #expect(
      tokens == [
        .init(type: .text, content: "Hello world")
      ]
    )
  }

  @Test func emoji() throws {
    // given
    let tokenizer = PatternTokenizer(patterns: [.emoji])

    // when
    let tokens = try tokenizer.tokenize("Hello :smile: and :heart: world")

    // then
    #expect(
      tokens == [
        .init(type: .text, content: "Hello "),
        .init(type: .emoji, content: ":smile:", capturedContent: "smile"),
        .init(type: .text, content: " and "),
        .init(type: .emoji, content: ":heart:", capturedContent: "heart"),
        .init(type: .text, content: " world"),
      ]
    )
  }

  @Test func adjacentEmoji() throws {
    // given
    let tokenizer = PatternTokenizer(patterns: [.emoji])

    // when
    let tokens = try tokenizer.tokenize("Hello :smile::heart: world")

    // then
    #expect(
      tokens == [
        .init(type: .text, content: "Hello "),
        .init(type: .emoji, content: ":smile:", capturedContent: "smile"),
        .init(type: .emoji, content: ":heart:", capturedContent: "heart"),
        .init(type: .text, content: " world"),
      ]
    )
  }

  @Test func incompleteEmoji() throws {
    // given
    let tokenizer = PatternTokenizer(patterns: [.emoji])

    // when
    let tokens = try tokenizer.tokenize("Hello :smile")

    // then
    #expect(
      tokens == [
        .init(type: .text, content: "Hello :smile")
      ]
    )
  }

  @Test func emptyEmoji() throws {
    // given
    let tokenizer = PatternTokenizer(patterns: [.emoji])

    // when
    let tokens = try tokenizer.tokenize("Hello :: world")

    // then
    #expect(
      tokens == [
        .init(type: .text, content: "Hello :: world")
      ]
    )
  }

  @Test func invalidEmoji() throws {
    // given
    let tokenizer = PatternTokenizer(patterns: [.emoji])

    // when
    let tokens = try tokenizer.tokenize("Hello :not emoji: :notemoji!: world")

    // then
    #expect(
      tokens == [
        .init(type: .text, content: "Hello :not emoji: :notemoji!: world")
      ]
    )
  }

  @Test func preservesNewlines() throws {
    // given
    let tokenizer = PatternTokenizer(patterns: [.emoji])

    // when
    let tokens = try tokenizer.tokenize(
      """
      Some line
      Hello :smile: and :heart: world
      Another line
      """
    )

    // then
    #expect(
      tokens == [
        .init(type: .text, content: "Some line\nHello "),
        .init(type: .emoji, content: ":smile:", capturedContent: "smile"),
        .init(type: .text, content: " and "),
        .init(type: .emoji, content: ":heart:", capturedContent: "heart"),
        .init(type: .text, content: " world\nAnother line"),
      ]
    )
  }

  @Test func inlineMath() throws {
    // given
    let tokenizer = PatternTokenizer(patterns: [.mathBlock, .mathInline])

    // when
    let tokens = try tokenizer.tokenize("Euler: $e^{i\\pi}+1=0$.")

    // then
    #expect(
      tokens == [
        .init(type: .text, content: "Euler: "),
        .init(type: .mathInline, content: "$e^{i\\pi}+1=0$", capturedContent: "e^{i\\pi}+1=0"),
        .init(type: .text, content: "."),
      ]
    )
  }

  @Test func inlineMathEscapedDollar() throws {
    // given
    let tokenizer = PatternTokenizer(patterns: [.mathBlock, .mathInline])

    // when
    let tokens = try tokenizer.tokenize("Cost: $a\\$b$")

    // then
    #expect(
      tokens == [
        .init(type: .text, content: "Cost: "),
        .init(type: .mathInline, content: "$a\\$b$", capturedContent: "a\\$b"),
      ]
    )
  }

  @Test func blockMath() throws {
    // given
    let tokenizer = PatternTokenizer(patterns: [.mathBlock, .mathInline])

    // when
    let tokens = try tokenizer.tokenize(
      """
      Before
      $$E = mc^2$$
      After
      """
    )

    // then
    #expect(
      tokens == [
        .init(type: .text, content: "Before\n"),
        .init(type: .mathBlock, content: "$$E = mc^2$$", capturedContent: "E = mc^2"),
        .init(type: .text, content: "\nAfter"),
      ]
    )
  }

  @Test func blockMathPreferredOverInline() throws {
    // given
    let tokenizer = PatternTokenizer(patterns: [.mathBlock, .mathInline])

    // when
    let tokens = try tokenizer.tokenize("$$x+1$$")

    // then
    #expect(
      tokens == [
        .init(type: .mathBlock, content: "$$x+1$$", capturedContent: "x+1")
      ]
    )
  }

  @Test func inlineMathSingleCharacter() throws {
    // given
    let tokenizer = PatternTokenizer(patterns: [.mathBlock, .mathInline])

    // when
    let tokens = try tokenizer.tokenize("Let $x$ be positive.")

    // then
    #expect(
      tokens == [
        .init(type: .text, content: "Let "),
        .init(type: .mathInline, content: "$x$", capturedContent: "x"),
        .init(type: .text, content: " be positive."),
      ]
    )
  }

  @Test func inlineMathIgnoresCurrencyRanges() throws {
    // given
    let tokenizer = PatternTokenizer(patterns: [.mathBlock, .mathInline])
    let input = "Pricing goes from $10/mo to $25/mo, or $5-$10, and $2000 ($10/mo)."

    // when
    let tokens = try tokenizer.tokenize(input)

    // then
    #expect(
      tokens == [
        .init(type: .text, content: input)
      ]
    )
  }

  @Test(
    arguments: [
      "Uses $HOME and $PATH.",
      "100$ and 200$",
      "Spaces inside $ x $ stay text.",
      "Leading space $ x$ and trailing space $x $.",
    ]
  )
  func inlineMathIgnoresWhitespaceBoundedDollars(input: String) throws {
    // given
    let tokenizer = PatternTokenizer(patterns: [.mathBlock, .mathInline])

    // when
    let tokens = try tokenizer.tokenize(input)

    // then
    #expect(
      tokens == [
        .init(type: .text, content: input)
      ]
    )
  }

  @Test func inlineMathStillParsesAfterCurrencyOnSameLine() throws {
    // given
    let tokenizer = PatternTokenizer(patterns: [.mathBlock, .mathInline])

    // when
    let tokens = try tokenizer.tokenize("It costs $10, $20, and $x + y$.")

    // then
    #expect(
      tokens == [
        .init(type: .text, content: "It costs $10, $20, and "),
        .init(type: .mathInline, content: "$x + y$", capturedContent: "x + y"),
        .init(type: .text, content: "."),
      ]
    )
  }
}
