/// How a part of a line is coloured.
enum CodeTokenKind { keyword, call, plain }

typedef CodeToken = ({String text, CodeTokenKind kind});

const _keywords = {'for', 'in', 'if', 'else', 'pass', 'while', 'def', 'return', 'not', 'and', 'or'};
final _word = RegExp(r'[A-Za-z_]\w*');

/// Splits a line of Python for colouring. Joined, the parts give the line
/// back. It reads only the text, so it knows no block.
List<CodeToken> codeTokens(String line) {
  final tokens = <CodeToken>[];
  var end = 0;
  void addPlain(int until) {
    if (until > end) tokens.add((text: line.substring(end, until), kind: CodeTokenKind.plain));
  }

  for (final match in _word.allMatches(line)) {
    final word = match[0]!;
    final kind = _keywords.contains(word)
        ? CodeTokenKind.keyword
        : line.startsWith('(', match.end)
        ? CodeTokenKind.call
        : CodeTokenKind.plain;
    // Plain words stay together with the signs around them.
    if (kind == CodeTokenKind.plain) continue;
    addPlain(match.start);
    tokens.add((text: word, kind: kind));
    end = match.end;
  }
  addPlain(line.length);
  return tokens;
}
