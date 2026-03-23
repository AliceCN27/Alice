import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task_model.dart';
import '../widgets/task_item.dart';
import '../widgets/add_task_modal.dart';

const _ptMonths = [
  'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
  'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'
];

const _ptDaysMin = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];
// ignore: unused_element
const _ptDaysShort = ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb'];

DateTime _weekStart(DateTime date) {
  return date.subtract(Duration(days: date.weekday % 7));
}

class WeekScreen extends StatefulWidget {
  const WeekScreen({super.key});

  @override
  State<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends State<WeekScreen> {
  DateTime _refDate = DateTime.now();
  String _selectedDate = Task.todayKey();

  List<DateTime> _getDays() {
    final ws = _weekStart(_refDate);
    return List.generate(7, (i) => ws.add(Duration(days: i)));
  }

  String _weekLabel(List<DateTime> days) {
    final s = days.first;
    final e = days.last;
    if (s.month == e.month) {
      return '${s.day}–${e.day} ${_ptMonths[s.month - 1]}';
    }
    return '${s.day} ${_ptMonths[s.month - 1].substring(0, 3)} – ${e.day} ${_ptMonths[e.month - 1].substring(0, 3)}';
  }

  String _selLabel() {
    final parts = _selectedDate.split('-');
    if (parts.length != 3) return _selectedDate;
    final d = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
    final weekdays = ['domingo', 'segunda-feira', 'terça-feira', 'quarta-feira', 'quinta-feira', 'sexta-feira', 'sábado'];
    final wday = weekdays[d.weekday % 7];
    final month = _ptMonths[d.month - 1].toLowerCase();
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

    final days = _getDays();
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
                    'Semana',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: tc,
                      letterSpacing: -0.9,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Week navigation
                  Row(
                    children: [
                      _NavButton(
                        icon: Icons.chevron_left_rounded,
                        dark: dark,
                        tc: tc,
                        brd: brd,
                        card: card,
                        onTap: () => setState(() => _refDate = _refDate.subtract(const Duration(days: 7))),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            _weekLabel(days),
                            style: TextStyle(color: tc, fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      _NavButton(
                        icon: Icons.chevron_right_rounded,
                        dark: dark,
                        tc: tc,
                        brd: brd,
                        card: card,
                        onTap: () => setState(() => _refDate = _refDate.add(const Duration(days: 7))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Day strips
                  Row(
                    children: days.map((d) {
                      final key = Task.toDateKey(d);
                      final sel = key == _selectedDate;
                      final isTod = key == todayKey;
                      final cnt = tasks.where((t) => t.dueDate == key).length;
                      final dn = tasks.where((t) => t.dueDate == key && t.completed).length;

                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedDate = key),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 3),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: sel
                                  ? const LinearGradient(
                                      colors: [Color(0xFF0A84FF), Color(0xFF0055FF)],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    )
                                  : null,
                              color: sel ? null : card,
                              border: Border.all(
                                color: sel
                                    ? const Color(0xFF0A84FF)
                                    : isTod
                                        ? const Color(0xFF0A84FF).withValues(alpha: 0.4)
                                        : brd,
                              ),
                              boxShadow: sel
                                  ? [
                                      BoxShadow(
                                        color: const Color(0xFF0A84FF).withValues(alpha: 0.35),
                                        blurRadius: 16,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _ptDaysMin[d.weekday % 7],
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.4,
                                    color: sel ? Colors.white.withValues(alpha: 0.65) : sub,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${d.day}',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: sel ? Colors.white : isTod ? const Color(0xFF0A84FF) : tc,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                SizedBox(
                                  height: 8,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: cnt > 0
                                        ? List.generate(cnt.clamp(0, 3), (i) {
                                            return Container(
                                              width: 5,
                                              height: 5,
                                              margin: const EdgeInsets.symmetric(horizontal: 1),
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: sel
                                                    ? Colors.white.withValues(alpha: 0.7)
                                                    : i < dn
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
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  // Selected day label + add button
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
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('📅', style: TextStyle(fontSize: 34)),
                    const SizedBox(height: 10),
                    Text('Sem tarefas para este dia', style: TextStyle(color: sub, fontSize: 14)),
                  ],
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

class _NavButton extends StatelessWidget {
  final IconData icon;
  final bool dark;
  final Color tc;
  final Color brd;
  final Color card;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.dark,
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

// Export for reuse

