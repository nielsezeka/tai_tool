import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:translate_tool/ext.dart';

class ContainerHolder extends StatelessWidget {
  const ContainerHolder({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsGeometry.all(3.spMin),
      margin: EdgeInsetsGeometry.all(3.spMin),
      decoration: BoxDecoration(
        color: context.colorScheme.primaryContainer,
        border: BoxBorder.all(color: context.colorScheme.inverseSurface),
        borderRadius: BorderRadius.circular(20.spMin),
      ),
      constraints: BoxConstraints(minHeight: 85.spMin),
      child: child,
    );
  }
}
