import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final dark = provider.darkMode;
    final tasks = provider.tasks;

    final tc = dark ? Colors.white.withValues(alpha: 0.9) : Colors.black.withValues(alpha: 0.85);
    final sub = dark ? Colors.white.withValues(alpha: 0.35) : Colors.black.withValues(alpha: 0.35);
    final card = dark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.04);
    final brd = dark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.06);

    final done = tasks.where((t) => t.completed).length;
    final permanent = tasks.where((t) => t.permanent).length;
    final rate = tasks.isEmpty ? '0%' : '${(done / tasks.length * 100).round()}%';

    final dividerColor = dark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Configurações',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: tc,
                letterSpacing: -0.9,
              ),
            ),
            const SizedBox(height: 22),
            // Dark mode toggle
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: brd),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF5E5CE6), Color(0xFF3634A3)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: const Center(child: Text('🌙', style: TextStyle(fontSize: 18))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Modo Escuro', style: TextStyle(color: tc, fontSize: 16, fontWeight: FontWeight.w500)),
                  ),
                  GestureDetector(
                    onTap: () => provider.toggleDarkMode(),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 50,
                      height: 30,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        gradient: dark
                            ? const LinearGradient(
                                colors: [Color(0xFF34C759), Color(0xFF30D158)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        color: dark ? null : const Color(0xFF78787D).withValues(alpha: 0.32),
                      ),
                      child: Stack(
                        children: [
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.elasticOut,
                            left: dark ? 23.0 : 3.0,
                            top: 3,
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Stats card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: brd),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF9F0A), Color(0xFFFF6B00)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: const Center(child: Text('📊', style: TextStyle(fontSize: 18))),
                      ),
                      const SizedBox(width: 12),
                      Text('Estatísticas', style: TextStyle(color: tc, fontSize: 16, fontWeight: FontWeight.w500)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _StatRow(
                    label: 'Total de tarefas',
                    value: '${tasks.length}',
                    sub: sub,
                    tc: tc,
                    dividerColor: dividerColor,
                  ),
                  _StatRow(
                    label: 'Concluídas',
                    value: '$done',
                    sub: sub,
                    tc: tc,
                    dividerColor: dividerColor,
                  ),
                  _StatRow(
                    label: 'Taxa de conclusão',
                    value: rate,
                    sub: sub,
                    tc: tc,
                    dividerColor: dividerColor,
                  ),
                  _StatRow(
                    label: 'Tarefas fixas',
                    value: '$permanent',
                    sub: sub,
                    tc: tc,
                    dividerColor: dividerColor,
                    isLast: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // App info card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: brd),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0A84FF), Color(0xFF0055FF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: const Center(child: Text('✅', style: TextStyle(fontSize: 18))),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tarefas', style: TextStyle(color: tc, fontSize: 16, fontWeight: FontWeight.w500)),
                      Text('Versão 1.0.0', style: TextStyle(color: sub, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  final Color sub;
  final Color tc;
  final Color dividerColor;
  final bool isLast;

  const _StatRow({
    required this.label,
    required this.value,
    required this.sub,
    required this.tc,
    required this.dividerColor,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: TextStyle(color: sub, fontSize: 14)),
              Text(value, style: TextStyle(color: tc, fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        if (!isLast) Divider(color: dividerColor, height: 1),
      ],
    );
  }
}
