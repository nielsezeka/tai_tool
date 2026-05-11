import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:translate_tool/state_management/app_state_management.dart';

class HeaderItem extends StatelessWidget {
  const HeaderItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) => Material(
        color: Colors.transparent,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 5.spMin),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (value) => ref
                          .read(appStateProvider.notifier)
                          .updateSetLocalIpPrompt(value),
                      decoration: InputDecoration(
                        hintText: 'put host/key here',
                        border: UnderlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      ref.read(appStateProvider.notifier).pickFile();
                    },
                    child: const Text('Pick sub file'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      ref.read(appStateProvider.notifier).clearResult();
                    },
                    child: const Text('clear result'),
                  ),
                ],
              ),
              SizedBox(height: 12.spMin),
              Consumer(
                builder: (context, ref, child) => TextField(
                  maxLines: null,
                  minLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Enter prompt',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.spMin),
                    ),
                  ),
                  onChanged: (value) => ref
                      .read(appStateProvider.notifier)
                      .updateRawPrompt(value),
                ),
              ),
              SizedBox(height: 5.spMin),
            ],
          ),
        ),
      ),
    );
  }
}
