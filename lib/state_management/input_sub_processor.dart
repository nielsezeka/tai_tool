import 'dart:convert';

class NodeSub {
  final int index;
  final String time;
  final String subText;

  NodeSub({required this.index, required this.time, required this.subText});
}

extension Converter on List<NodeSub> {
  String toJonString() {
    return jsonEncode(
      map(
        (node) => {"id": node.index.toString(), "subText": node.subText},
      ).toList(),
    );
  }
}

class InputSubProcessor {
  final String inputText;
  List<NodeSub> _nodes = [];
  List<List<NodeSub>> _chunked = [];
  void chunkTo(int numberOfParts) {
    final chunkSize = (_nodes.length / numberOfParts).ceil();
    _chunked = [];
    for (int i = 0; i < _nodes.length; i += chunkSize) {
      _chunked.add(
        _nodes.sublist(
          i,
          i + chunkSize > _nodes.length ? _nodes.length : i + chunkSize,
        ),
      );
    }
  }

  InputSubProcessor({required this.inputText}) {
    _nodes = inputText
        .split(RegExp(r'\n\s*\n'))
        .asMap()
        .entries
        .map((e) {
          final result = e.value.split("\n");
          if (result.length != 3) {
            return null;
          }
          return NodeSub(index: e.key, time: result[1], subText: result[2]);
        })
        .whereType<NodeSub>()
        .toList();
  }
  static List<String> buildDirectTranslated(List<NodeSub> node) {
    return node.map((e) => e.subText).toList();
  }

  static String buildPrompt(List<NodeSub> node, String userDefined) {
    final prompt = """
Your task:
- Translate each Chinese text into natural, accurate Vietnamese.
- Preserve the original meaning, tone, and context.
- Do NOT add explanations, comments, notes, or extra text.
- Do NOT change the `id`.
- Return ONLY valid JSON.
- Output must be a JSON array in the exact format below.

Required output format:
[
  {
    "id": "string",
    "output_text_vn": "string"
  }
]

Rules:
- Keep line breaks if they exist in the source text.
- If the source text is empty, return an empty string.
- Escape special JSON characters properly.
- Never include markdown, code fences, or additional formatting.
- Ensure the response is strictly valid JSON parsable by standard JSON parsers.

Input:
""";
    final finalPrompt = userDefined + prompt + node.toJonString();
    return finalPrompt;
  }

  List<NodeSub> get nodes => _nodes;
  List<List<NodeSub>> get chunks => _chunked;
}
