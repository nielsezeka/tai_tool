import 'dart:convert';
import 'package:collection/collection.dart';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:riverpod/riverpod.dart';
import 'package:translate_tool/state_management/input_sub_processor.dart';
import 'package:translate_tool/state_management/translator.dart';

class AppStateManagementModel {
  final String rawInputSub;
  final String rawPrompt;
  final String localIp;
  final int chunkParts;
  final bool isLoading;
  final InputSubProcessor? processor;
  final List<NodeSub> output;
  AppStateManagementModel({
    required this.rawInputSub,
    this.processor,
    required this.localIp,
    required this.chunkParts,
    required this.output,
    required this.rawPrompt,
    required this.isLoading,
  });

  AppStateManagementModel copyWith({
    String? rawInputSub,
    String? rawPrompt,
    String? localIp,
    InputSubProcessor? processor,
    int? chunkParts,
    List<NodeSub>? output,
    bool? isLoading,
  }) {
    return AppStateManagementModel(
      rawPrompt: rawPrompt ?? this.rawPrompt,
      rawInputSub: rawInputSub ?? this.rawInputSub,
      processor: processor ?? this.processor,
      chunkParts: chunkParts ?? this.chunkParts,
      output: output ?? this.output,
      isLoading: isLoading ?? this.isLoading,
      localIp: localIp ?? this.localIp,
    );
  }
}

class AppStateNotifier extends StateNotifier<AppStateManagementModel> {
  final dio = Dio();
  final translator = Translator();
  AppStateNotifier()
    : super(
        AppStateManagementModel(
          rawInputSub: '',
          chunkParts: 1,
          output: [],
          rawPrompt: '',
          isLoading: false,
          localIp: '',
        ),
      );
  void updateLoading(bool isLoading) {
    state = state.copyWith(isLoading: isLoading);
  }

  void updateRawPrompt(String newPrompt) {
    state = state.copyWith(rawPrompt: newPrompt.trim());
  }

  void updateSetLocalIpPrompt(String newIp) {
    state = state.copyWith(localIp: newIp);
  }

  void clearResult() {
    state = state.copyWith(output: []);
  }

  Future<void> pickFile() async {
    FilePickerResult? result = await FilePicker.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: ['srt'],
    );
    if (result != null) {
      final file = result.files.first;
      final bytes = file.bytes;

      if (bytes == null) {
        return;
      }
      final content = utf8.decode(bytes);
      final processor = InputSubProcessor(inputText: content);
      state = state.copyWith(
        rawInputSub: content,
        processor: processor,
        chunkParts: (processor.nodes.length / 20).ceil(),
      );
      print(state.chunkParts);
      state.processor?.chunkTo(state.chunkParts);
    } else {
      // User canceled the picker
    }
  }

  Future<void> excuteTranslate() async {
    clearResult();
    updateLoading(true);
    final chunks = state.processor?.chunks;
    if (chunks != null && chunks.isNotEmpty) {
      List<List<GeminiReturn>> result = await Future.wait([
        for (var e in chunks)
          translator.excute(
            InputSubProcessor.buildPrompt(e, state.rawPrompt),
            state.localIp,
          ),
      ]);
      List<GeminiReturn> flattern = result.expand((e) => e).toList();
      final List<NodeSub> currentNode = List.from(state.processor?.nodes ?? []);
      final List<NodeSub> newData = currentNode.map((node) {
        final match = flattern.firstWhereOrNull(
          (item) => (int.tryParse(item.id ?? '') ?? 0) == node.index,
        );
        if (match != null) {
          return NodeSub(
            index: node.index,
            time: node.time,
            subText: match.outputTextVn ?? '-',
          );
        }
        return node;
      }).toList();
      updateLoading(false);
      state = state.copyWith(output: newData);
    }
    updateLoading(false);
  }
}

final appStateProvider =
    StateNotifierProvider<AppStateNotifier, AppStateManagementModel>(
      (ref) => AppStateNotifier(),
    );
