import 'package:flutter/material.dart';
import '../../models/entities.dart';
import '../../models/enums.dart';
import '../theme/app_colors.dart';
import 'cozy_checkbox.dart';

class TodoTaskCard extends StatelessWidget {
  final TaskUiModel item;
  final VoidCallback onToggleDone;
  final VoidCallback onTap;

  const TodoTaskCard({
    super.key,
    required this.item,
    required this.onToggleDone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final task = item.task;
    final isDone = task.status == TaskStatus.done;
    final bgColor = task.priority == TaskPriority.high && !isDone
        ? AppColors.skyWash
        : AppColors.surfaceWarm;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: task.priority == TaskPriority.high && !isDone
                ? AppColors.skyBorder
                : AppColors.borderWarm,
            width: 1.1,
          ),
        ),
        child: Row(
          children: [
            CozyCheckbox(checked: isDone, onTap: onToggleDone),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      decoration: isDone ? TextDecoration.lineThrough : null,
                      color: isDone ? AppColors.inkSecondary : AppColors.inkCharcoal,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _subtitle(item),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: AppColors.inkSecondary),
                  ),
                ],
              ),
            ),
            if (task.priority == TaskPriority.high) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.alertRoseBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.alertRoseBorder.withValues(alpha: 0.5)),
                ),
                child: const Text(
                  'Tinggi',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.alertRed,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _subtitle(TaskUiModel item) {
    final parts = <String>[item.spaceName];
    if (item.task.deadlineMs != null) {
      final dt = DateTime.fromMillisecondsSinceEpoch(item.task.deadlineMs!);
      parts.add('${dt.day}/${dt.month}');
    }
    if (item.subTasks.isNotEmpty) {
      final done = item.subTasks.where((s) => s.done).length;
      parts.add('$done/${item.subTasks.length} subtugas');
    }
    return parts.join(' · ');
  }
}
