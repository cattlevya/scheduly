import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../controllers/campus_sync_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/calendar_buddy_mascot.dart';
import '../../core/widgets/scheduly_chrome.dart';
import '../../models/campus_sync_models.dart';
import '../../services/campus_web_extractors.dart';

class CampusSyncView extends StatefulWidget {
  const CampusSyncView({super.key});

  @override
  State<CampusSyncView> createState() => _CampusSyncViewState();
}

class _CampusSyncViewState extends State<CampusSyncView> {
  final CampusSyncController controller = Get.find<CampusSyncController>();
  late final WebViewController _webController;
  bool _mainFrameError = false;

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    final portal = arg is CampusPortal ? arg : CampusPortal.eldiru;
    controller.initPortal(portal);

    _webController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'SchedulyyBridge',
        onMessageReceived: (msg) {
          controller.onWebPayloadReceived(msg.message);
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            _mainFrameError = false;
            controller.currentUrl.value = url;
          },
          onPageFinished: (url) {
            controller.currentUrl.value = url;
            if (_mainFrameError) return;
            if (portal == CampusPortal.teraversa &&
                CampusWebExtractors.isTeraversaHomeUrl(url)) {
              _runExtractor();
            } else if (portal == CampusPortal.eldiru &&
                CampusWebExtractors.isEldiruAuthenticatedUrl(url)) {
              _runExtractor();
            }
          },
          onWebResourceError: (err) {
            if (err.isForMainFrame ?? true) {
              _mainFrameError = true;
              controller.isExtracting.value = false;
              controller.errorMessage.value =
                  'Halaman portal tidak tersedia (${err.description}). Periksa koneksi internet.';
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(portal.loginUrl));
  }

  Future<void> _runExtractor() async {
    controller.isExtracting.value = true;
    controller.errorMessage.value = null;
    final p = controller.portal.value;
    final js = p == CampusPortal.teraversa
        ? CampusWebExtractors.teraversaExtractorJs
        : p == CampusPortal.eldiru
            ? CampusWebExtractors.eldiruExtractorJs
            : CampusWebExtractors.siaTableExtractorJs;
    try {
      await _webController.runJavaScript(js);
    } catch (e) {
      controller.isExtracting.value = false;
      controller.errorMessage.value = 'Gagal mengekstrak halaman: $e';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final p = controller.portal.value;
      final hasResult = controller.courses.isNotEmpty || controller.tasks.isNotEmpty;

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
                    Expanded(
                      child: Text(
                        p.displayName,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const CalendarBuddyMascot(mood: MascotMood.happy, size: 42),
                  ],
                ),
              ),
              const WavyDivider(),
              Container(
                color: AppColors.paperMuted,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        controller.currentUrl.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: AppColors.inkSecondary),
                      ),
                    ),
                    if (p == CampusPortal.eldiru) ...[
                      const SizedBox(width: 8),
                      _PillChip(
                        label: 'KORI Login',
                        bg: AppColors.butterWarm,
                        onTap: () => _webController.loadRequest(
                          Uri.parse(CampusPortal.eldiruCasLoginUrl),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _PillChip(
                        label: 'Token / iCal',
                        bg: AppColors.skyWash,
                        onTap: () => _showTokenDialog(context),
                      ),
                    ],
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () {
                        _webController.reload();
                      },
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.borderWarm),
                        ),
                        child: const Icon(Icons.refresh_rounded, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: hasResult
                    ? _CandidatesReview(controller: controller)
                    : ClipRect(child: WebViewWidget(controller: _webController)),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                decoration: const BoxDecoration(
                  color: AppColors.paperCream,
                  border: Border(top: BorderSide(color: AppColors.borderWarm)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.errorMessage.value ??
                          controller.statusMessage.value ??
                          (p == CampusPortal.eldiru
                              ? 'Jika sesi masih aktif, tugas terbaru langsung ditarik. Jika diminta login KORI CAS, masuk sekali dan tunggu sebentar.'
                              : 'Masuk akun SSO UNSOED pada halaman di atas, lalu ketuk Ambil Data Sekarang.'),
                      style: TextStyle(
                        fontSize: 12,
                        color: controller.errorMessage.value != null
                            ? AppColors.alertRed
                            : AppColors.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: controller.isExtracting.value
                            ? null
                            : () async {
                                if (hasResult) {
                                  final saved = await controller.saveSelectedToDatabase();
                                  Get.back<void>(result: saved);
                                } else {
                                  await _runExtractor();
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.slateBlueDeep,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(
                          controller.isExtracting.value
                              ? 'Membaca data portal...'
                              : (hasResult ? 'Simpan Data Terpilih' : 'Ambil Data Sekarang'),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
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

  void _showTokenDialog(BuildContext context) {
    final tokenC = TextEditingController();
    final icalC = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sinkron via Token / iCal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: tokenC,
              decoration: const InputDecoration(labelText: 'Moodle Token (Opsional)'),
            ),
            TextField(
              controller: icalC,
              decoration: const InputDecoration(labelText: 'URL Feed .ics eLDirU'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              controller.syncWithTokenOrIcal(token: tokenC.text, icalUrl: icalC.text);
            },
            child: const Text('Tarik Data'),
          ),
        ],
      ),
    );
  }
}

class _PillChip extends StatelessWidget {
  final String label;
  final Color bg;
  final VoidCallback onTap;

  const _PillChip({required this.label, required this.bg, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderWarm),
        ),
        child: Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _CandidatesReview extends StatelessWidget {
  final CampusSyncController controller;

  const _CandidatesReview({required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (controller.courses.isNotEmpty) ...[
          const Text(
            'Mata Kuliah & Jadwal Ditemukan',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          for (final c in controller.courses)
            CheckboxListTile(
              value: c.selected,
              onChanged: (_) => controller.toggleCourse(c.id),
              title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(
                [c.code, c.startTime != null ? '${c.startTime}-${c.endTime}' : null, c.room]
                    .whereType<String>()
                    .join(' · '),
              ),
            ),
        ],
        if (controller.tasks.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text(
            'Tugas Ditemukan',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          for (final t in controller.tasks)
            CheckboxListTile(
              value: t.selected,
              onChanged: (_) => controller.toggleTask(t.id),
              title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: t.courseName != null ? Text(t.courseName!) : null,
            ),
        ],
      ],
    );
  }
}
