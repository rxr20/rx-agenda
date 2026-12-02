import 'package:flutter/material.dart';

bool isWideLayout(BuildContext context) => MediaQuery.sizeOf(context).width >= 720;

/// Constrains reading width on tablets / Windows while staying fluid on phones.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.maxWidth = 760});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
      );
}
