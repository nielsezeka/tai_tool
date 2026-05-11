import 'package:dio/dio.dart';
import 'dart:convert';

class Translator {
  // final apiKey = "AIzaSyCt-xvV-tqvFfUx2Lzwnx2R9bvqgNiWfPw";
  final apiKey = "AIzaSyBMbnmPWh1MDe2q7UTuUtaOL95Fh2_KUek";
  final dio = Dio();
  Future<List<GeminiReturn>> excute(String prompt, String localIp) async {
    if (localIp.isNotEmpty) {
      print('local call: $localIp');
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
        // 1. Decode the raw string into a Map
        Map<String, dynamic> responseMap = response.data;
        // 2. Extract the string specifically
        // This goes: candidates -> first item -> content -> parts -> first item -> text
        String? resultText =
            responseMap['candidates']?[0]?['content']?['parts']?[0]?['text'];

        if (resultText != null) {
          final jsonFormal = resultText
              .replaceAll('```json', '')
              .replaceAll('```', '');
          final result = geminiReturnFromJson(jsonFormal);
          return result;
        } else {
          print(
            "Could not find text. The response might be structured differently or blocked.",
          );
          return [];
        }
      }
    } catch (e) {
      print('Error: $e');
      return [];
    }
    print("notjing.");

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
      // final version = await dio.get('http://192.168.68.110:1234/v1/models');
      // print(version);
      final response = await dio.post(
        '$ip/v1/chat/completions', //http://192.168.68.110:1234
        data: body,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Access-Control-Allow-Origin': '*',
          },
        ),
      );
      print(response.statusCode);
      if (response.statusCode == 200) {
        // 1. Decode the raw string into a Map
        Map<String, dynamic> responseMap = response.data;
        // 2. Extract the string specifically
        // This goes: candidates -> first item -> content -> parts -> first item -> text
        // print(responseMap);
        String? resultText = response.data['choices'][0]['message']['content'];
        if (resultText != null) {
          final jsonFormal = resultText
              .replaceAll('```json', '')
              .replaceAll('```', '');
          print(jsonFormal);
          print('---');
          final result = geminiReturnFromJson(jsonFormal);
          return result;
        } else {
          print(
            "Could not find text. The response might be structured differently or blocked.",
          );
          return [];
        }
      }
    } catch (e) {
      print('Error: $e');
      return [];
    }
    print("notjing.");

    return [];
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
