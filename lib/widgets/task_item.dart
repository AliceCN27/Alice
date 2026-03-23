import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task_model.dart';

class TaskItem extends StatefulWidget {
  final Task task;
  const TaskItem({super.key, required this.task});

  @override
  State<TaskItem> createState() => _TaskItemState();
}

class _TaskItemState extends State<TaskItem> with SingleTickerProviderStateMixin {
  double _dragOffset = 0;
  bool _swiped = false;
  bool _editing = false;
  late TextEditingController _editController;
  final _editFocus = FocusNode();
  late AnimationController _animController;
  late Animation<double> _slideAnim;
  static const double _swipeThreshold = 78.0;

  @override
  void initState() {
    super.initState();
    _editController = TextEditingController(text: widget.task.text);
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _slideAnim = Tween<double>(begin: 0, end: -_swipeThreshold).animate(
      CurvedAnimation(parent: _animController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _editController.dispose();
    _editFocus.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _setSwiped(bool val) {
    setState(() => _swiped = val);
    if (val) {
      _animController.forward();
    } else {
      _animController.reverse();
    }
  }

  void _saveEdit() {
    final text = _editController.text.trim();
    if (text.isNotEmpty) {
      context.read<TaskProvider>().editTask(widget.task.id, text);
    }
    setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<TaskProvider>().darkMode;
    final tc = dark ? Colors.white.withValues(alpha: 0.88) : Colors.black.withValues(alpha: 0.82);
    final sub = dark ? Colors.white.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.3);
    final brd = dark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.06);
    final cardBg = widget.task.completed
        ? (dark ? Colors.white.withValues(alpha: 0.03) : Colors.black.withValues(alpha: 0.025))
        : (dark ? Colors.white.withValues(alpha: 0.07) : Colors.black.withValues(alpha: 0.04));

    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      child: Stack(
        children: [
          // Delete background
          Positioned.fill(
            child: Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => context.read<TaskProvider>().deleteTask(widget.task.id),
                child: Container(
                  width: _swipeThreshold,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF3B30), Color(0xFFFF6B6B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.horizontal(right: Radius.circular(13)),
                  ),
                  child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 22),
                ),
              ),
            ),
          ),
          // Task card
          GestureDetector(
            onHorizontalDragStart: (d) {
              _dragOffset = 0;
            },
            onHorizontalDragUpdate: (d) {
              _dragOffset += d.delta.dx;
            },
            onHorizontalDragEnd: (d) {
              if (_dragOffset < -50) {
                _setSwiped(true);
              } else if (_dragOffset > 30) {
                _setSwiped(false);
              }
            },
            onDoubleTap: () {
              if (!widget.task.completed) {
                setState(() {
                  _editing = true;
                  _editController.text = widget.task.text;
                });
                Future.delayed(const Duration(milliseconds: 50), () {
                  if (mounted) _editFocus.requestFocus();
                });
              }
            },
            child: AnimatedBuilder(
              animation: _slideAnim,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(_swiped ? -_swipeThreshold : 0, 0),
                  child: child,
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: brd),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    // Checkbox circle
                    GestureDetector(
                      onTap: () => context.read<TaskProvider>().toggleTask(widget.task.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: widget.task.completed
                              ? const LinearGradient(
                                  colors: [Color(0xFF34C759), Color(0xFF30D158)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : null,
                          border: widget.task.completed
                              ? null
                              : Border.all(
                                  color: dark ? Colors.white.withValues(alpha: 0.25) : Colors.black.withValues(alpha: 0.2),
                                  width: 2,
                                ),
                        ),
                        child: widget.task.completed
                            ? const Icon(Icons.check_rounded, color: Colors.white, size: 13)
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Task text
                    Expanded(
                      child: _editing
                          ? TextField(
                              controller: _editController,
                              focusNode: _editFocus,
                              style: TextStyle(color: tc, fontSize: 15),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                              onSubmitted: (_) => _saveEdit(),
                              onEditingComplete: _saveEdit,
                            )
                          : Text(
                              widget.task.text,
                              style: TextStyle(
                                fontSize: 15,
                                color: widget.task.completed ? sub : tc,
                                decoration: widget.task.completed ? TextDecoration.lineThrough : TextDecoration.none,
                                decorationColor: sub,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                    ),
                    if (widget.task.permanent) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD60A).withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'FIXO',
                          style: TextStyle(
                            color: Color(0xFFFFD60A),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
