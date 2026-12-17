import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class SchedulyBrandBar extends StatelessWidget {
  const SchedulyBrandBar({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 6, bottom: 4),
      child: Column(
        children: [
          Text(
            'Scheduly',
            style: TextStyle(
              fontFamily: 'Pacifico',
              fontSize: 28,
              color: AppColors.slateBlueDeep,
            ),
          ),
          SizedBox(height: 6),
          WavyDivider(),
        ],
      ),
    );
  }
}

class WavyDivider extends StatelessWidget {
  const WavyDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 8,
      child: CustomPaint(painter: _WavyPainter()),
    );
  }
}

class _WavyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.borderWarm
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path()..moveTo(0, size.height / 2);
    const waveLen = 28.0;
    for (double x = 0; x < size.width; x += waveLen) {
      path.quadraticBezierTo(
        x + waveLen * 0.25,
        0,
        x + waveLen * 0.5,
        size.height / 2,
      );
      path.quadraticBezierTo(
        x + waveLen * 0.75,
        size.height,
        math.min(x + waveLen, size.width),
        size.height / 2,
      );
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class FloatingCapsuleDock extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onTapAdd;

  const FloatingCapsuleDock({
    super.key,
    required this.currentIndex,
    required this.onSelectTab,
    required this.onTapAdd,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
        child: SizedBox(
          height: 76,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                height: 62,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.dockDark,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.16),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _DockItem(
                      icon: Icons.home_rounded,
                      label: 'Beranda',
                      active: currentIndex == 0,
                      onTap: () => onSelectTab(0),
                    ),
                    _DockItem(
                      icon: Icons.calendar_today_rounded,
                      label: 'Jadwal',
                      active: currentIndex == 1,
                      onTap: () => onSelectTab(1),
                    ),
                    const SizedBox(width: 58),
                    _DockItem(
                      icon: Icons.check_circle_outline_rounded,
                      label: 'Tugas',
                      active: currentIndex == 2,
                      onTap: () => onSelectTab(2),
                    ),
                    _DockItem(
                      icon: Icons.folder_rounded,
                      label: 'Folder',
                      active: currentIndex == 3,
                      onTap: () => onSelectTab(3),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                child: GestureDetector(
                  onTap: onTapAdd,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.slateBlueDeep,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _DockItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        label: 'Tab $label',
        child: Container(
          width: 48,
          height: 46,
          decoration: BoxDecoration(
            color: active ? Colors.white.withValues(alpha: 0.08) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 22,
                color: active ? Colors.white : Colors.white.withValues(alpha: 0.55),
              ),
              if (active) ...[
                const SizedBox(height: 3),
                Container(
                  width: 16,
                  height: 3,
                  decoration: BoxDecoration(
                    color: AppColors.skyPowder,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
