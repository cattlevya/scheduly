import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/onboarding_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/calendar_buddy_mascot.dart';
import '../../core/widgets/id_card.dart';
import '../../models/campus_sync_models.dart';
import '../../routes/app_routes.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final step = controller.step.value;
      if (step == 0) return _WelcomeStep(controller: controller);
      if (step == 1) return _CampusInitStep(controller: controller);
      return _KtmSetupStep(controller: controller);
    });
  }
}

class _WelcomeStep extends StatelessWidget {
  final OnboardingController controller;

  const _WelcomeStep({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slateBlue,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: controller.skipOnboarding,
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.12),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  child: const Text('Lewati', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
              const Spacer(),
              const Text(
                'Scheduly',
                style: TextStyle(
                  fontFamily: 'Pacifico',
                  fontSize: 44,
                  color: AppColors.paperCream,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Jadwal kuliah dan proker rapi di satu catatan hangat',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Masuk Teraversa & eLDirU di awal, pindai screenshot KRS, dan pantau tenggat tugas tanpa ribet.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.9),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.paperCream,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Biar nggak kelewat kelas lagi!',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkCharcoal,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const CalendarBuddyMascot(mood: MascotMood.happy, size: 128),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () => controller.step.value = 1,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.paperCream,
                    foregroundColor: AppColors.inkCharcoal,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  child: const Text(
                    'Mulai Login Portal UNSOED',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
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

class _CampusInitStep extends StatelessWidget {
  final OnboardingController controller;

  const _CampusInitStep({required this.controller});

  @override
  Widget build(BuildContext context) {
    final readyCount = (controller.teraversaConnected.value ? 1 : 0) +
        (controller.eldiruConnected.value ? 1 : 0);

    return Scaffold(
      backgroundColor: AppColors.paperCream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _CircleBackButton(onTap: () => controller.step.value = 0),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.skyWash,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.skyBorder),
                    ),
                    child: Text(
                      '$readyCount/2 Portal Siap · Langkah 2 dari 3',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateBlueDeep,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Inisiasi Teraversa & eLDirU',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: AppColors.inkCharcoal,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Masuk sekali di awal untuk menarik nama, KTM, jadwal kuliah, dan daftar tugas aktif.',
                          style: TextStyle(fontSize: 13.5, color: AppColors.inkSecondary),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12),
                  CalendarBuddyMascot(mood: MascotMood.wink, size: 54),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: ListView(
                  children: [
                    _PortalOptionCard(
                      icon: Icons.calendar_today_outlined,
                      iconBg: AppColors.skyWash,
                      title: '1. Login Teraversa UNSOED',
                      subtitle: 'Ambil nama lengkap, NIM, prodi, semester, dan jadwal kuliah mingguan.',
                      cta: controller.teraversaConnected.value ? 'Terhubung' : 'Hubungkan',
                      onTap: () => Get.toNamed(
                        AppRoutes.campusSync,
                        arguments: CampusPortal.teraversa,
                      ),
                    ),
                    _PortalOptionCard(
                      icon: Icons.cloud_sync_outlined,
                      iconBg: AppColors.butterWarm,
                      title: '2. Login eLDirU (KORI CAS)',
                      subtitle: 'Ambil daftar mata kuliah aktif dan tugas terbaru. Bisa disinkron ulang kapan saja saat sesi habis.',
                      cta: controller.eldiruConnected.value ? 'Terhubung' : 'Hubungkan',
                      onTap: () => Get.toNamed(
                        AppRoutes.campusSync,
                        arguments: CampusPortal.eldiru,
                      ),
                    ),
                    _PortalOptionCard(
                      icon: Icons.photo_camera_outlined,
                      iconBg: AppColors.paperMuted,
                      title: 'Atau Pindai Screenshot KRS',
                      subtitle: 'Unggah foto KRS atau chat dosen jika sedang ingin input cepat lewat gambar.',
                      cta: 'Pindai',
                      onTap: () => Get.toNamed(AppRoutes.scan),
                    ),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWarm,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderWarm),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.lock_outline, size: 18, color: AppColors.slateBlueDeep),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Autentikasi SSO berjalan langsung di halaman resmi UNSOED.',
                              style: TextStyle(fontSize: 12.5, color: AppColors.inkSecondary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => controller.step.value = 2,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.dockDark,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text(
                    'Lanjut Isi Kartu Mahasiswa',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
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

class _KtmSetupStep extends StatefulWidget {
  final OnboardingController controller;

  const _KtmSetupStep({required this.controller});

  @override
  State<_KtmSetupStep> createState() => _KtmSetupStepState();
}

class _KtmSetupStepState extends State<_KtmSetupStep> {
  late final TextEditingController _nameC;
  late final TextEditingController _nimC;
  late final TextEditingController _semC;
  late final TextEditingController _majorC;
  late final TextEditingController _univC;

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    _nameC = TextEditingController(text: c.name.value);
    _nimC = TextEditingController(text: c.nim.value);
    _semC = TextEditingController(text: c.semester.value);
    _majorC = TextEditingController(text: c.major.value);
    _univC = TextEditingController(text: c.university.value);
  }

  @override
  void dispose() {
    _nameC.dispose();
    _nimC.dispose();
    _semC.dispose();
    _majorC.dispose();
    _univC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Scaffold(
      backgroundColor: AppColors.skyPowder,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _CircleBackButton(onTap: () => c.step.value = 1),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Langkah 3 dari 3', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                        Text(
                          'Atur kartu mahasiswamu',
                          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                  const CalendarBuddyMascot(mood: MascotMood.wink, size: 50),
                ],
              ),
              const SizedBox(height: 16),
              Obx(
                () => IdCard(
                  name: c.name.value,
                  initials: _initials(c.name.value),
                  major: c.major.value,
                  semesterLabel: c.semester.value,
                  university: c.university.value,
                  nim: c.nim.value,
                  cardColorKey: c.cardColorKey.value,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.paperCream,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.borderWarm),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Detail Profil KTM',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                        ),
                        for (final key in ['cream', 'sky', 'mint']) ...[
                          GestureDetector(
                            onTap: () => c.cardColorKey.value = key,
                            child: Obx(
                              () => Container(
                                width: 22,
                                height: 22,
                                margin: const EdgeInsets.only(left: 8),
                                decoration: BoxDecoration(
                                  color: key == 'cream' ? AppColors.paperCream : pastelColorForKey(key),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: c.cardColorKey.value == key
                                        ? AppColors.slateBlueDeep
                                        : AppColors.borderWarm,
                                    width: c.cardColorKey.value == key ? 2.2 : 1.2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    _Field(
                      label: 'Nama lengkap',
                      controller: _nameC,
                      onChanged: (v) => c.name.value = v,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: _Field(
                            label: 'NIM',
                            controller: _nimC,
                            onChanged: (v) => c.nim.value = v,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _Field(
                            label: 'Semester',
                            controller: _semC,
                            onChanged: (v) => c.semester.value = v,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _Field(
                      label: 'Program studi',
                      controller: _majorC,
                      onChanged: (v) => c.major.value = v,
                    ),
                    const SizedBox(height: 12),
                    _Field(
                      label: 'Kampus / Universitas',
                      controller: _univC,
                      onChanged: (v) => c.university.value = v,
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: c.finishOnboarding,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.dockDark,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text(
                          'Masuk ke Beranda',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _initials(String raw) {
    final parts = raw.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _Field({
    required this.label,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borderWarm),
        ),
      ),
    );
  }
}

class _CircleBackButton extends StatelessWidget {
  final VoidCallback onTap;
  const _CircleBackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.surfaceWarm,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.borderWarm),
        ),
        child: const Icon(Icons.arrow_back_rounded, color: AppColors.inkCharcoal),
      ),
    );
  }
}

class _PortalOptionCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final String cta;
  final VoidCallback onTap;

  const _PortalOptionCard({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.cta,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceWarm,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderWarm),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.inkCharcoal),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12.5, color: AppColors.inkSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.slateBlueDeep,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                cta,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
