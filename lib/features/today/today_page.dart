import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../shared/group_scaffold.dart';
import 'day_view.dart';
import 'month_view.dart';
import 'tomorrow_view.dart';
import 'week_view.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) => GroupScaffold(
        title: 'RxAgenda 📒',
        tabs: [
          GroupTab('Today', (ctx) => DayView(date: ctx.watch<AppState>().today)),
          GroupTab('Tomorrow', (_) => const TomorrowView()),
          GroupTab('This Week', (_) => const WeekView()),
          GroupTab('This Month', (_) => const MonthView()),
        ],
      );
}
