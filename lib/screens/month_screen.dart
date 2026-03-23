import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task_model.dart';
import '../widgets/task_item.dart';
import '../widgets/add_task_modal.dart';

const _months = [
  'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
  'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'
];

const _daysShort = ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb'];

class MonthScreen extends StatefulWidget {
  const MonthScreen({super.key});

  @override
  State<MonthScreen> createState() => _MonthScreenState();
}

class _MonthScreenState extends State<MonthScreen> {
  int _year = DateTime.now().year;
  int _month = DateTime.now().month;
  String _selectedDate = Task.todayKey();

  void _prevMonth() {
    setState(() {
      if (_month == 1) {
        _month = 12;
        _year--;
      } else {
        _month--;
      }
    });
  }

  void _nextMonth() {
    setState(() {
      if (_month == 12) {
        _month = 1;
        _year++;
      } else {
        _month++;
      }
    });
  }

  String _selLabel() {
    final parts = _selectedDate.split('-');
    if (parts.length != 3) return _selectedDate;
    final d = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
    final weekdays = ['domingo', 'segunda-feira', 'terça-feira', 'quarta-feira', 'quinta-feira', 'sexta-feira', 'sábado'];
    final wday = weekdays[d.weekday % 7];
    final month = _months[d.month - 1].toLowerCase();
    return '${wday[0].toUpperCase()}${wday.substring(1)}, ${d.day} de $month';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final dark = provider.darkMode;
    final tasks = provider.tasks;
    final todayKey = Task.todayKey();

    final tc = dark ? Colors.white.withValues(alpha: 0.9) : Colors.black.withValues(alpha: 0.85);
    final sub = dark ? Colors.white.withValues(alpha: 0.35) : Colors.black.withValues(alpha: 0.35);
    final card = dark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.04);
    final brd = dark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.06);

    // Build calendar cells
    final firstDayOfMonth = DateTime(_year, _month, 1);
    final firstWeekday = firstDayOfMonth.weekday % 7; // 0=Sun
    final daysInMonth = DateTime(_year, _month + 1, 0).day;

    // Total cells (prefix blanks + days)
    final totalCells = firstWeekday + daysInMonth;
    final rows = (totalCells / 7).ceil();

    final dayTasks = tasks.where((t) => t.dueDate == _selectedDate).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mês',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: tc,
                      letterSpacing: -0.9,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Month navigation
                  Row(
                    children: [
                      _NavBtn(icon: Icons.chevron_left_rounded, tc: tc, brd: brd, card: card, onTap: _prevMonth),
                      Expanded(
                        child: Center(
                          child: Text(
                            '${_months[_month - 1]} $_year',
                            style: TextStyle(
                              color: tc,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ),
                      ),
                      _NavBtn(icon: Icons.chevron_right_rounded, tc: tc, brd: brd, card: card, onTap: _nextMonth),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Day headers
                  Row(
                    children: _daysShort
                        .map((d) => Expanded(
                              child: Center(
                                child: Text(
                                  d,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: sub,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 4),
                  // Calendar grid
                  ...List.generate(rows, (rowIdx) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Row(
                        children: List.generate(7, (colIdx) {
                          final cellIdx = rowIdx * 7 + colIdx;
                          final dayNum = cellIdx - firstWeekday + 1;

                          if (dayNum < 1 || dayNum > daysInMonth) {
                            return const Expanded(child: SizedBox());
                          }

                          final key = '$_year-${_month.toString().padLeft(2, '0')}-${dayNum.toString().padLeft(2, '0')}';
                          final sel = key == _selectedDate;
                          final isTod = key == todayKey;
                          final cnt = tasks.where((t) => t.dueDate == key).length;
                          final dn = tasks.where((t) => t.dueDate == key && t.completed).length;

                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedDate = key),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                                padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  gradient: sel
                                      ? const LinearGradient(
                                          colors: [Color(0xFF0A84FF), Color(0xFF0055FF)],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        )
                                      : null,
                                  color: isTod && !sel
                                      ? (dark
                                          ? const Color(0xFF0A84FF).withValues(alpha: 0.14)
                                          : const Color(0xFF0A84FF).withValues(alpha: 0.1))
                                      : (sel ? null : Colors.transparent),
                                  border: Border.all(
                                    color: sel
                                        ? const Color(0xFF0A84FF)
                                        : isTod
                                            ? const Color(0xFF0A84FF).withValues(alpha: 0.35)
                                            : Colors.transparent,
                                  ),
                                  boxShadow: sel
                                      ? [
                                          BoxShadow(
                                            color: const Color(0xFF0A84FF).withValues(alpha: 0.28),
                                            blurRadius: 12,
                                            offset: const Offset(0, 3),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '$dayNum',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: sel || isTod ? FontWeight.w700 : FontWeight.w400,
                                        color: sel ? Colors.white : isTod ? const Color(0xFF0A84FF) : tc,
                                      ),
                                    ),
                                    SizedBox(
                                      height: 9,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: cnt > 0
                                            ? List.generate(cnt.clamp(0, 3), (j) {
                                                return Container(
                                                  width: 4,
                                                  height: 4,
                                                  margin: const EdgeInsets.symmetric(horizontal: 1),
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: sel
                                                        ? Colors.white.withValues(alpha: 0.75)
                                                        : j < dn
                                                            ? const Color(0xFF34C759)
                                                            : const Color(0xFFFF9F0A),
                                                  ),
                                                );
                                              })
                                            : [],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    );
                  }),
                  const SizedBox(height: 14),
                  // Selected day label + add
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selLabel(),
                          style: TextStyle(
                            color: tc,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () => _showAddModal(context),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0A84FF), Color(0xFF0055FF)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0A84FF).withValues(alpha: 0.35),
                                blurRadius: 12,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
          if (dayTasks.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 30),
                child: Center(
                  child: Column(
                    children: [
                      const Text('📅', style: TextStyle(fontSize: 32)),
                      const SizedBox(height: 10),
                      Text('Sem tarefas para este dia', style: TextStyle(color: sub, fontSize: 14)),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: TaskItem(key: ValueKey(dayTasks[index].id), task: dayTasks[index]),
                  ),
                  childCount: dayTasks.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showAddModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTaskModal(defaultDate: _selectedDate),
    );
  }
}

class _NavBtn extends StatelessWidget {
  final IconData icon;
  final Color tc;
  final Color brd;
  final Color card;
  final VoidCallback onTap;

  const _NavBtn({
    required this.icon,
    required this.tc,
    required this.brd,
    required this.card,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: brd),
        ),
        child: Icon(icon, color: tc, size: 22),
      ),
    );
  }
}
