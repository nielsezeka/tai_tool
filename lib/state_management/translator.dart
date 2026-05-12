import 'package:dio/dio.dart';
import 'dart:convert';

import 'package:flutter/foundation.dart';

class Translator {
  // final apiKey = "AIzaSyCt-xvV-tqvFfUx2Lzwnx2R9bvqgNiWfPw"; //pokey
  final apiKey = "AIzaSyBMbnmPWh1MDe2q7UTuUtaOL95Fh2_KUek"; // teokey
  final dio = Dio();
  Future<List<GeminiReturn>> excuteDirectTranslate(
    List<String> input,
    int steps,
    String localIp,
  ) async {
    logDebugInfo('translate direct');
    final response = await dio.post(
      '$localIp:8000',
      data: input,
      options: Options(
        headers: {'Content-Type': 'application/json'},
        responseType: ResponseType.plain,
      ),
    );
    LocalTranlate result;
    try {
      result = localTranlateFromJson(response.data);
    } catch (e, st) {
      logDebugInfo('LocalTranlate parse failed: $e');
      logDebugInfo('LocalTranlate status code: ${response.statusCode}');
      logDebugInfo(
        'LocalTranlate failed payload: ${_debugPayload(response.data)}',
      );
      logDebugInfo('LocalTranlate stack trace: $st');
      return [];
    }
    final items =
        result.items
            ?.asMap()
            .map(
              (index, item) => MapEntry(
                index,
                GeminiReturn(
                  id: (index + steps).toString(),
                  outputTextVn: item,
                ),
              ),
            )
            .values
            .toList() ??
        [];
    return items;
  }

  Future<List<GeminiReturn>> excute(String prompt, String localIp) async {
    if (localIp.isNotEmpty) {
      logDebugInfo('local call: $localIp');
      return excuteLocal(prompt, localIp);
    }
    return excuteGemini(prompt);
  }

  Future<List<GeminiReturn>> excuteGemini(String prompt) async {
    try {
      final response = await dio.post(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent',
        queryParameters: {'key': apiKey},
        data: {
          'contents': [
            {
              'parts': [
                {'text': prompt},
              ],
            },
          ],
        },
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
      if (response.statusCode == 200) {
        Map<String, dynamic> responseMap = response.data;
        String? resultText =
            responseMap['candidates']?[0]?['content']?['parts']?[0]?['text'];

        if (resultText != null) {
          final jsonFormal = resultText
              .replaceAll('```json', '')
              .replaceAll('```', '');
          final result = geminiReturnFromJson(jsonFormal);
          return result;
        } else {
          logDebugInfo(
            "Could not find text. The response might be structured differently or blocked.",
          );
          return [];
        }
      }
    } catch (e) {
      logDebugInfo('Error: $e');
      return [];
    }
    logDebugInfo("notjing.");

    return [];
  }

  Future<List<GeminiReturn>> excuteLocal(String prompt, String ip) async {
    try {
      final body = <String, dynamic>{
        "messages": [
          {"role": "system", "content": prompt},
          {"role": "user", "content": "Excute it!"},
        ],
      };
      final response = await dio.post(
        '$ip/v1/chat/completions',
        data: body,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Access-Control-Allow-Origin': '*',
          },
        ),
      );
      if (response.statusCode == 200) {
        String? resultText = response.data['choices'][0]['message']['content'];
        if (resultText != null) {
          final jsonFormal = resultText
              .replaceAll('```json', '')
              .replaceAll('```', '');
          logDebugInfo(jsonFormal);
          logDebugInfo('---');
          final result = geminiReturnFromJson(jsonFormal);
          return result;
        } else {
          logDebugInfo(
            "Could not find text. The response might be structured differently or blocked.",
          );
          return [];
        }
      }
    } catch (e) {
      logDebugInfo('Error: $e');
      return [];
    }
    logDebugInfo("notjing.");
    return [];
  }

  void logDebugInfo(String input) {
    debugPrint(input);
  }

  String _debugPayload(dynamic payload) {
    try {
      final asString = payload is String ? payload : jsonEncode(payload);
      const maxLength = 5000;
      if (asString.length <= maxLength) {
        return asString;
      }
      return '${asString.substring(0, maxLength)}...[truncated ${asString.length - maxLength} chars]';
    } catch (_) {
      return payload.toString();
    }
  }
}

List<GeminiReturn> geminiReturnFromJson(String str) => List<GeminiReturn>.from(
  json.decode(str).map((x) => GeminiReturn.fromJson(x)),
);

String geminiReturnToJson(List<GeminiReturn> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class GeminiReturn {
  String? id;
  String? outputTextVn;

  GeminiReturn({this.id, this.outputTextVn});

  factory GeminiReturn.fromJson(Map<String, dynamic> json) =>
      GeminiReturn(id: json["id"], outputTextVn: json["output_text_vn"]);

  Map<String, dynamic> toJson() => {"id": id, "output_text_vn": outputTextVn};
}

LocalTranlate localTranlateFromJson(String str) =>
    LocalTranlate.fromJson(json.decode(str));

String localTranlateToJson(LocalTranlate data) => json.encode(data.toJson());

class LocalTranlate {
  int? count;
  List<String>? items;

  LocalTranlate({this.count, this.items});

  factory LocalTranlate.fromJson(Map<String, dynamic> json) => LocalTranlate(
    count: json["count"],
    items: json["items"] == null
        ? []
        : List<String>.from(json["items"]!.map((x) => x)),
  );

  Map<String, dynamic> toJson() => {
    "count": count,
    "items": items == null ? [] : List<dynamic>.from(items!.map((x) => x)),
  };
}
