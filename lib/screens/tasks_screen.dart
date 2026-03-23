import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task_model.dart';
import '../widgets/task_item.dart';
import '../widgets/add_task_modal.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String _filter = 'Todas';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final dark = provider.darkMode;
    final tasks = provider.tasks;

    final tc = dark ? Colors.white.withValues(alpha: 0.9) : Colors.black.withValues(alpha: 0.85);
    final sub = dark ? Colors.white.withValues(alpha: 0.35) : Colors.black.withValues(alpha: 0.35);
    final card = dark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.04);
    final brd = dark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.06);

    final pending = tasks.where((t) => !t.completed).length;
    final done = tasks.where((t) => t.completed).length;

    final filtered = tasks.where((t) {
      if (_filter == 'Pendentes') return !t.completed;
      if (_filter == 'Concluídas') return t.completed;
      return true;
    }).toList();

    final completedNonPermanent = tasks.where((t) => t.completed && !t.permanent).length;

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
                  // Header
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Minhas Tarefas',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                                color: tc,
                                letterSpacing: -0.9,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '$pending pendente${pending != 1 ? 's' : ''} · $done concluída${done != 1 ? 's' : ''}',
                              style: TextStyle(color: sub, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _showAddModal(context),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0A84FF), Color(0xFF0055FF)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0A84FF).withValues(alpha: 0.4),
                                blurRadius: 18,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // Stats row
                  Row(
                    children: [
                      _StatCard(label: 'Total', value: tasks.length, color: const Color(0xFF0A84FF), card: card, brd: brd, sub: sub),
                      const SizedBox(width: 8),
                      _StatCard(label: 'Pendentes', value: pending, color: const Color(0xFFFF9F0A), card: card, brd: brd, sub: sub),
                      const SizedBox(width: 8),
                      _StatCard(label: 'Feitas', value: done, color: const Color(0xFF34C759), card: card, brd: brd, sub: sub),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Filter pills
                  Row(
                    children: ['Todas', 'Pendentes', 'Concluídas'].map((f) {
                      final active = _filter == f;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _filter = f),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: active
                                  ? const LinearGradient(
                                      colors: [Color(0xFF0A84FF), Color(0xFF0055FF)],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    )
                                  : null,
                              color: active ? null : card,
                              boxShadow: active
                                  ? [
                                      BoxShadow(
                                        color: const Color(0xFF0A84FF).withValues(alpha: 0.35),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Text(
                              f,
                              style: TextStyle(
                                color: active ? Colors.white : sub,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          if (filtered.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _filter == 'Concluídas' ? '✅' : (_filter == 'Pendentes' ? '🎉' : '📝'),
                      style: const TextStyle(fontSize: 38),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _filter == 'Concluídas'
                          ? 'Nenhuma concluída'
                          : _filter == 'Pendentes'
                              ? 'Tudo concluído!'
                              : 'Toque em + para adicionar',
                      style: TextStyle(color: sub, fontSize: 14),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index < filtered.length) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: TaskItem(key: ValueKey(filtered[index].id), task: filtered[index]),
                      );
                    }
                    // Clear completed button
                    if (done > 0 && _filter != 'Pendentes') {
                      return Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: GestureDetector(
                          onTap: () => provider.clearCompleted(),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: dark
                                    ? const Color(0xFFFF3B30).withValues(alpha: 0.3)
                                    : const Color(0xFFFF3B30).withValues(alpha: 0.2),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'Limpar concluídas ($completedNonPermanent)',
                                style: const TextStyle(
                                  color: Color(0xFFFF3B30),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    return null;
                  },
                  childCount: filtered.length + (done > 0 && _filter != 'Pendentes' ? 1 : 0),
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
      builder: (_) => AddTaskModal(defaultDate: Task.todayKey()),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final Color card;
  final Color brd;
  final Color sub;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.card,
    required this.brd,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: brd),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$value',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color),
            ),
            const SizedBox(height: 3),
            Text(label, style: TextStyle(fontSize: 11, color: sub, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
