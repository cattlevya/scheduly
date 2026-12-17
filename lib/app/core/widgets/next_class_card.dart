import 'package:flutter/material.dart';
import '../../models/entities.dart';
import '../theme/app_colors.dart';
import 'calendar_buddy_mascot.dart';

class NextClassCard extends StatelessWidget {
  final ClassSessionUiModel? session;
  final String badgeLabel;
  final String statusLabel;
  final bool canPrev;
  final bool canNext;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onTapCard;

  const NextClassCard({
    super.key,
    required this.session,
    required this.badgeLabel,
    required this.statusLabel,
    required this.canPrev,
    required this.canNext,
    required this.onPrev,
    required this.onNext,
    required this.onTapCard,
  });

  @override
  Widget build(BuildContext context) {
    final hasSession = session != null;
    return GestureDetector(
      onTap: onTapCard,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.skyWash,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.skyBorder, width: 1.3),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.skyBorder),
                  ),
                  child: Text(
                    badgeLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkCharcoal,
                    ),
                  ),
                ),
                Text(
                  statusLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateBlueDeep,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasSession ? session!.courseName : 'Belum ada jadwal kelas',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: AppColors.inkCharcoal,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hasSession
                            ? '${session!.startTime} - ${session!.endTime} · ${session!.room ?? 'Kampus'}'
                                '${session!.sks != null ? ' · ${session!.sks} SKS' : ''}'
                            : 'Tarik dari eLDirU / Teraversa atau pindai KRS',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                CalendarBuddyMascot(
                  mood: hasSession ? MascotMood.wink : MascotMood.happy,
                  size: 54,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.slateBlueDeep,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                if (canPrev || canNext) ...[
                  const SizedBox(width: 10),
                  _SwitchChip(icon: Icons.chevron_left, enabled: canPrev, onTap: onPrev),
                  const SizedBox(width: 6),
                  _SwitchChip(icon: Icons.chevron_right, enabled: canNext, onTap: onNext),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SwitchChip extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _SwitchChip({required this.icon, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: enabled ? Colors.white : Colors.white.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.skyBorder),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? AppColors.inkCharcoal : AppColors.inkSecondary,
        ),
      ),
    );
  }
}
