import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:translate_tool/ext.dart';
import 'package:translate_tool/state_management/app_state_management.dart';
import 'package:translate_tool/widgets/container_holder.dart';
import 'package:translate_tool/widgets/header.dart';
import 'package:translate_tool/widgets/prosessor.dart';

class MainLayout extends StatelessWidget {
  const MainLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          Container(
            color: context.colorScheme.surface,
            child: Column(
              children: [
                ContainerHolder(child: HeaderItem()),
                Expanded(child: ContainerHolder(child: ProsessorWidget())),
                Padding(
                  padding: EdgeInsetsGeometry.symmetric(horizontal: 10),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Version 1.0.1',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Consumer(
            builder: (context, ref, child) {
              final isLoad = ref.watch(
                appStateProvider.select((e) => e.isLoading),
              );
              bool isLoading = ref.watch(
                appStateProvider.select((e) => e.isLoading),
              );
              final steps = ref.watch(appStateProvider.select((e) => e.steps));
              final totalSteps = ref.watch(
                appStateProvider.select((e) => e.chunkParts),
              );
              return IgnorePointer(
                ignoring: !isLoad,
                child: AnimatedOpacity(
                  opacity: isLoad ? 1.0 : 0.0,
                  duration: Duration(milliseconds: 300),
                  child: Container(
                    width: double.infinity,
                    color: Colors.black38,
                    child: Center(
                      child: Container(
                        decoration: BoxDecoration(
                          color: context.colorScheme.onPrimary,
                          borderRadius: BorderRadius.circular(10.spMin),
                        ),
                        padding: EdgeInsets.all(20.spMin),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            isLoading
                                ? Text('Translate step:  $steps / $totalSteps')
                                : Container(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
