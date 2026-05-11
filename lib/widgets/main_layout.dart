import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
              return IgnorePointer(
                ignoring: !isLoad,
                child: AnimatedOpacity(
                  opacity: isLoad ? 1.0 : 0.0,
                  duration: Duration(milliseconds: 300),
                  child: Container(
                    color: Colors.black38,
                    child: Center(child: CircularProgressIndicator()),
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
