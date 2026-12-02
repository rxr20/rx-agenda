import 'package:flutter/material.dart';
import '../../core/date_utils.dart';
import '../../core/responsive.dart';
import '../../widgets/paper.dart';
import '../../widgets/small_widgets.dart';
import 'day_view.dart';

/// Full-screen day agenda (opened from calendar, week/month views and day cards).
class DayScreen extends StatelessWidget {
  const DayScreen({super.key, required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(fmtFull(date)), actions: const [DiamondChip(), SizedBox(width: 8)]),
        body: PaperBackground(child: ContentWidth(child: DayView(date: date))),
      );
}
