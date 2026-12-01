import 'package:cal_scanner/features/calories/presentation/cubit/weeklydatepicker_cubit.dart';
import 'package:cal_scanner/theme/glass_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WeekDatePicker extends StatefulWidget {
  final DateTime selectedDate; final ValueChanged<DateTime> onDateSelected;
  const WeekDatePicker({super.key, required this.selectedDate, required this.onDateSelected});
  @override
  State<WeekDatePicker> createState() => _WeekDatePickerState();
}
class _WeekDatePickerState extends State<WeekDatePicker> {
  late final ScrollController _scrollController; late final WeekDatePickerCubit _cubit;
  static const double _itemWidth = 60;
  @override
  void initState() {
    super.initState();
    _cubit = WeekDatePickerCubit(initialSelectedDate: widget.selectedDate);
    final today = DateTime.now(); final index = today.difference(DateTime(today.year, 1, 1)).inDays;
    _scrollController = ScrollController(initialScrollOffset: (index * _itemWidth - 160).clamp(0, double.infinity).toDouble());
    _scrollController.addListener(_onScroll);
  }
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final dates = _cubit.state.dates; if (dates.isEmpty) return;
    final index = ((_scrollController.offset + 160) / _itemWidth).floor().clamp(0, dates.length - 1);
    _cubit.updateVisibleMonth(dates[index]);
  }
  @override
  void dispose() { _scrollController.removeListener(_onScroll); _scrollController.dispose(); _cubit.close(); super.dispose(); }
  bool _same(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
  String _month(DateTime d) {
    const months = ['THÁNG 1','THÁNG 2','THÁNG 3','THÁNG 4','THÁNG 5','THÁNG 6','THÁNG 7','THÁNG 8','THÁNG 9','THÁNG 10','THÁNG 11','THÁNG 12'];
    return months[d.month - 1] + ' ' + d.year.toString();
  }
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context); final today = DateTime.now();
    return BlocBuilder<WeekDatePickerCubit, WeekDatePickerState>(bloc: _cubit, builder: (context, state) =>
      Padding(padding: EdgeInsets.symmetric(horizontal: 18.w), child: GlassSurface(
        padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 12.h), borderRadius: 22,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_month(state.visibleMonthDate), style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary, letterSpacing: 1, fontWeight: FontWeight.w800)),
          SizedBox(height: 8.h),
          SizedBox(height: 58.h, child: ListView.builder(
            padding: EdgeInsets.zero, controller: _scrollController, scrollDirection: Axis.horizontal,
            itemCount: state.dates.length, itemExtent: _itemWidth,
            itemBuilder: (context, index) {
              final date = state.dates[index]; final selected = _same(date, state.selectedDate);
              final isToday = _same(date, today); final future = date.isAfter(today);
              return Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: GlassTap(
                onTap: () { if (!future) { _cubit.selectDate(date); widget.onDateSelected(date); } },
                child: AnimatedContainer(duration: const Duration(milliseconds: 220), curve: Curves.easeOutBack,
                  decoration: BoxDecoration(
                    color: selected ? theme.colorScheme.primary.withValues(alpha: .88) : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    // Keep decoration structure stable during selection transitions.
                    // Only animate colors and shadow intensity to avoid transient
                    // painting errors when the previously selected day is deselected.
                    border: Border.all(
                      color: Colors.white.withValues(alpha: selected ? .48 : 0),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primary.withValues(alpha: selected ? .24 : 0),
                        blurRadius: selected ? 14 : 0,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(['T2','T3','T4','T5','T6','T7','CN'][date.weekday - 1],
                    style: theme.textTheme.labelSmall?.copyWith(color: selected ? Colors.white : theme.colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Text(date.day.toString(), style: theme.textTheme.titleMedium?.copyWith(fontWeight: selected || isToday ? FontWeight.w800 : FontWeight.w500,
                    color: selected ? Colors.white : future ? theme.disabledColor : theme.colorScheme.onSurface)),
                  if (isToday && !selected) Container(width: 4, height: 4, margin: const EdgeInsets.only(top: 2),
                    decoration: BoxDecoration(color: theme.colorScheme.primary, shape: BoxShape.circle)),
                ]),
              ),
            ));
            },
          )),
        ]),
      )),
    );
  }
}
