import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task_model.dart';

class AddTaskModal extends StatefulWidget {
  final String defaultDate;
  const AddTaskModal({super.key, required this.defaultDate});

  @override
  State<AddTaskModal> createState() => _AddTaskModalState();
}

class _AddTaskModalState extends State<AddTaskModal> {
  final _textController = TextEditingController();
  final _focusNode = FocusNode();
  late String _dueDate;
  bool _permanent = false;

  @override
  void initState() {
    super.initState();
    _dueDate = widget.defaultDate;
    Future.delayed(const Duration(milliseconds: 80), () {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    context.read<TaskProvider>().addTask(
          text: text,
          dueDate: _dueDate,
          permanent: _permanent,
        );
    Navigator.of(context).pop();
  }

  Future<void> _pickDate() async {
    final parts = _dueDate.split('-');
    final initial = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('pt', 'BR'),
    );
    if (picked != null) {
      setState(() {
        _dueDate = Task.toDateKey(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<TaskProvider>().darkMode;
    final surface = dark ? const Color(0xFF18181E) : const Color(0xFFFCFCFF);
    final tc = dark ? Colors.white.withValues(alpha: 0.9) : Colors.black.withValues(alpha: 0.85);
    final sub = dark ? Colors.white.withValues(alpha: 0.35) : Colors.black.withValues(alpha: 0.35);
    final brd = dark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.08);
    final bg2 = dark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04);
    final hasText = _textController.text.trim().isNotEmpty;

    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        color: Colors.transparent,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 40,
                    offset: const Offset(0, -8),
                  ),
                ],
              ),
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 38,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: dark ? Colors.white.withValues(alpha: 0.18) : Colors.black.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Text(
                    'Nova Tarefa',
                    style: TextStyle(
                      color: tc,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Text input
                  Container(
                    decoration: BoxDecoration(
                      color: bg2,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: brd),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    margin: const EdgeInsets.only(bottom: 10),
                    child: TextField(
                      controller: _textController,
                      focusNode: _focusNode,
                      style: TextStyle(color: tc, fontSize: 16),
                      decoration: InputDecoration(
                        hintText: 'O que precisa ser feito?',
                        hintStyle: TextStyle(color: sub),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => _submit(),
                      textInputAction: TextInputAction.done,
                    ),
                  ),
                  // Date picker
                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      decoration: BoxDecoration(
                        color: bg2,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: brd),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_today_outlined, color: sub, size: 15),
                          const SizedBox(width: 10),
                          Text(
                            _formatDateDisplay(_dueDate),
                            style: TextStyle(color: tc, fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Permanent toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Tarefa fixa', style: TextStyle(color: tc, fontSize: 15)),
                      GestureDetector(
                        onTap: () => setState(() => _permanent = !_permanent),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: 46,
                          height: 28,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: _permanent
                                ? const LinearGradient(
                                    colors: [Color(0xFF34C759), Color(0xFF30D158)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: _permanent
                                ? null
                                : (dark ? Colors.white.withValues(alpha: 0.12) : Colors.black.withValues(alpha: 0.12)),
                          ),
                          child: Stack(
                            children: [
                              AnimatedPositioned(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.elasticOut,
                                left: _permanent ? 21 : 3,
                                top: 3,
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.25),
                                        blurRadius: 6,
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
                  const SizedBox(height: 20),
                  // Submit button
                  GestureDetector(
                    onTap: _submit,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: hasText
                            ? const LinearGradient(
                                colors: [Color(0xFF0A84FF), Color(0xFF0055FF)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        color: hasText
                            ? null
                            : (dark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.08)),
                      ),
                      child: Center(
                        child: Text(
                          'Adicionar Tarefa',
                          style: TextStyle(
                            color: hasText ? Colors.white : sub,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDateDisplay(String dateKey) {
    final parts = dateKey.split('-');
    if (parts.length != 3) return dateKey;
    final months = ['jan', 'fev', 'mar', 'abr', 'mai', 'jun', 'jul', 'ago', 'set', 'out', 'nov', 'dez'];
    final month = int.tryParse(parts[1]);
    if (month == null || month < 1 || month > 12) return dateKey;
    return '${parts[2]} ${months[month - 1]}. ${parts[0]}';
  }
}
