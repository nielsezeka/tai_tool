import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:translate_tool/ext.dart';
import 'package:translate_tool/state_management/app_state_management.dart';
import 'package:translate_tool/widgets/container_holder.dart';

class ProsessorWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Consumer(
                  builder: (context, ref, child) {
                    final input = ref.watch(
                      appStateProvider.select((e) => e.processor?.nodes),
                    );
                    return ListView.builder(
                      itemCount: input?.length ?? 0,
                      itemBuilder: (context, index) {
                        return DisplayNode(
                          data: input?[index].subText ?? '',
                          label: (input?[index].index ?? 0).toString(),
                          subData: input?[index].time ?? '',
                        );
                      },
                    );
                  },
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Consumer(
                    builder: (context, ref, child) => ElevatedButton(
                      onPressed: () =>
                          ref.read(appStateProvider.notifier).excuteTranslate(),
                      child: Column(
                        children: [
                          const Text('Translate'),
                          Icon(
                            Icons.next_plan,
                            color: context.colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Consumer(
                  builder: (context, ref, child) {
                    final output = ref.watch(
                      appStateProvider.select((e) => e.output),
                    );
                    return ListView.builder(
                      itemCount: output.length,
                      itemBuilder: (context, index) {
                        return DisplayNode(
                          data: output[index].subText,
                          label: (output[index].index).toString(),
                          subData: output[index].time,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Divider(),
        ElevatedButton(onPressed: () {}, child: const Text('Export')),
      ],
    );
  }
}

class DisplayNode extends StatelessWidget {
  const DisplayNode({
    super.key,
    required this.label,
    required this.data,
    required this.subData,
  });
  final String label;
  final String data;
  final String subData;
  @override
  Widget build(BuildContext context) {
    return ContainerHolder(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: EdgeInsets.only(left: 10.spMin),
            decoration: BoxDecoration(
              color: context.colorScheme.onPrimaryContainer,
              shape: BoxShape.circle,
            ),
            child: Padding(
              padding: EdgeInsets.all(10.spMin),
              child: Text(
                label,
                style: TextStyle(color: context.colorScheme.inversePrimary),
              ),
            ),
          ),
          SizedBox(width: 8.spMin),
          Expanded(
            child: Center(
              child: Column(children: [Text(subData), Text(data, maxLines: 1)]),
            ),
          ),
        ],
      ),
    );
  }
}
