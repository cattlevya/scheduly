import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/main_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/calendar_buddy_mascot.dart';
import '../../core/widgets/scheduly_chrome.dart';
import '../../models/campus_sync_models.dart';
import '../../routes/app_routes.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final SettingsController controller = Get.find<SettingsController>();
  final MainController mainCtrl = Get.find<MainController>();
  late final TextEditingController _apiKeyC;
  bool _obscureKey = true;

  @override
  void initState() {
    super.initState();
    _apiKeyC = TextEditingController(text: controller.apiKeyInput.value);
  }

  @override
  void dispose() {
    _apiKeyC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final s = mainCtrl.settings.value;
      return Scaffold(
        backgroundColor: AppColors.paperCream,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Get.back<void>(),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.borderWarm),
                        ),
                        child: const Icon(Icons.arrow_back_rounded),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Pengaturan',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const CalendarBuddyMascot(mood: MascotMood.happy, size: 42),
                  ],
                ),
              ),
              const WavyDivider(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(18),
                  children: [
                    if (controller.statusMessage.value != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.skyWash,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.skyBorder),
                        ),
                        child: Text(
                          controller.statusMessage.value!,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                      ),
                    const _SectionLabel('KARTU MAHASISWA'),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWarm,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.borderWarm),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: AppColors.skyWash,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  s.initials,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.slateBlueDeep,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.userName,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      '${s.userNim} · ${s.userMajor}',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.inkSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: () => _openEditKtm(context, s),
                                child: const Text(
                                  'Ubah',
                                  style: TextStyle(fontWeight: FontWeight.w800),
                                ),
                              ),
                            ],
                          ),
                          const Divider(color: AppColors.borderWarm),
                          Text(
                            '${s.userUniversity} · Semester ${s.userSemester}',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _SectionLabel('PORTAL KAMPUS (ELDIRU & TERAVERSA)'),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWarm,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.borderWarm),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.skyWash,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.cloud_sync_outlined),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sinkronkan eLDirU / Teraversa',
                                  style: TextStyle(fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  'Tarik jadwal kuliah & deadline tugas dari eLDirU / Teraversa',
                                  style: TextStyle(fontSize: 12, color: AppColors.inkSecondary),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => Get.toNamed(
                              AppRoutes.campusSync,
                              arguments: CampusPortal.eldiru,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.skyWash,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'Hubungkan',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.slateBlueDeep,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _SectionLabel('GEMINI AI'),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWarm,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.borderWarm),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'API Key Gemini',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _apiKeyC,
                            obscureText: _obscureKey,
                            onChanged: (v) => controller.apiKeyInput.value = v,
                            decoration: InputDecoration(
                              hintText: 'Tempel Google Gemini API key...',
                              filled: true,
                              fillColor: AppColors.paperCream,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              suffixIcon: IconButton(
                                onPressed: () => setState(() => _obscureKey = !_obscureKey),
                                icon: Icon(_obscureKey ? Icons.visibility : Icons.visibility_off),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            height: 44,
                            child: ElevatedButton(
                              onPressed: controller.saveGeminiKey,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.butterWarm,
                                foregroundColor: AppColors.inkCharcoal,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text('Simpan Key', style: TextStyle(fontWeight: FontWeight.w800)),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            height: 44,
                            child: OutlinedButton(
                              onPressed: controller.isTestingGemini.value
                                  ? null
                                  : controller.testGeminiConnection,
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColors.skyWash,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: Text(
                                controller.isTestingGemini.value ? 'Menguji...' : 'Tes Koneksi',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.inkCharcoal,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text('Model Gemini', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            children: [
                              for (final m in ['gemini-2.5-flash', 'gemini-2.0-flash', 'gemini-1.5-flash'])
                                ChoiceChip(
                                  label: Text(m),
                                  selected: controller.selectedModel.value == m,
                                  onSelected: (_) => controller.selectModel(m),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _SectionLabel('PENGINGAT & NOTIFIKASI'),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWarm,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.borderWarm),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Izinkan Notifikasi', style: TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: const Text('Kirim notifikasi untuk deadline dan kelas'),
                            value: s.notificationsEnabled,
                            onChanged: controller.toggleNotifications,
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final mins in [30, 60, 120])
                                ChoiceChip(
                                  label: Text(mins == 30 ? '30 menit' : '${mins ~/ 60} jam'),
                                  selected: s.defaultReminderMinutes == mins,
                                  onSelected: (_) => controller.setReminderMinutes(mins),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _SectionLabel('DATA & PENYIMPANAN'),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWarm,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.borderWarm),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            title: const Text('Ekspor Data (JSON)', style: TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: const Text('Cadangkan semua data ke file lokal .json'),
                            onTap: controller.exportBackup,
                          ),
                          const Divider(height: 1),
                          ListTile(
                            title: const Text('Impor Data (JSON)', style: TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: const Text('Pulihkan data dari cadangan JSON'),
                            onTap: controller.importBackup,
                          ),
                          const Divider(height: 1),
                          ListTile(
                            title: const Text('Panduan & Onboarding', style: TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: const Text('Buka kembali alur login Teraversa & eLDirU'),
                            onTap: controller.reopenOnboarding,
                          ),
                          const Divider(height: 1),
                          ListTile(
                            title: const Text(
                              'Hapus Semua Data',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.alertRed,
                              ),
                            ),
                            onTap: controller.clearAllData,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  void _openEditKtm(BuildContext context, dynamic s) {
    final nameC = TextEditingController(text: s.userName);
    final nimC = TextEditingController(text: s.userNim);
    final majorC = TextEditingController(text: s.userMajor);
    final semC = TextEditingController(text: s.userSemester);
    final univC = TextEditingController(text: s.userUniversity);

    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Ubah Profil KTM'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameC, decoration: const InputDecoration(labelText: 'Nama')),
              TextField(controller: nimC, decoration: const InputDecoration(labelText: 'NIM')),
              TextField(controller: majorC, decoration: const InputDecoration(labelText: 'Prodi')),
              TextField(controller: semC, decoration: const InputDecoration(labelText: 'Semester')),
              TextField(controller: univC, decoration: const InputDecoration(labelText: 'Universitas')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              controller.saveProfile(
                name: nameC.text,
                nim: nimC.text,
                major: majorC.text,
                semester: semC.text,
                university: univC.text,
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: AppColors.inkSecondary,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
