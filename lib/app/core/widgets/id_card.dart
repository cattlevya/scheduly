import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class IdCard extends StatelessWidget {
  final String name;
  final String initials;
  final String major;
  final String semesterLabel;
  final String university;
  final String nim;
  final String academicYearLabel;
  final String cardColorKey;

  const IdCard({
    super.key,
    required this.name,
    required this.initials,
    required this.major,
    required this.semesterLabel,
    required this.university,
    required this.nim,
    this.academicYearLabel = '2026/27',
    this.cardColorKey = 'sky',
  });

  @override
  Widget build(BuildContext context) {
    final bg = cardColorKey == 'cream'
        ? AppColors.paperCream
        : pastelColorForKey(cardColorKey).withValues(alpha: 0.32);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: bg == Colors.transparent ? AppColors.surfaceWarm : AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderWarm, width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.skyWash,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.skyBorder, width: 1.5),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: AppColors.slateBlueDeep,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.inkCharcoal,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.butterWarm,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        academicYearLabel,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.inkCharcoal,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '$major · Semester $semesterLabel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkCharcoal,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$university · NIM $nim',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
