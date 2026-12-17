import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/spaces_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../models/enums.dart';

class AddSpaceSheet extends StatefulWidget {
  const AddSpaceSheet({super.key});

  @override
  State<AddSpaceSheet> createState() => _AddSpaceSheetState();
}

class _AddSpaceSheetState extends State<AddSpaceSheet> {
  final _nameC = TextEditingController();
  SpaceType _type = SpaceType.organisasi;
  String _template = 'himpunan';
  String _colorKey = 'sky';
  String? _error;

  @override
  void dispose() {
    _nameC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const colors = ['sky', 'butter', 'mint', 'lilac', 'pink'];
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.paperCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Folder Baru',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            if (_error != null) ...[
              Text(_error!, style: const TextStyle(color: AppColors.alertRed, fontSize: 12.5)),
              const SizedBox(height: 8),
            ],
            TextField(
              controller: _nameC,
              decoration: const InputDecoration(
                labelText: 'Nama Folder',
                hintText: 'mis. HMIF Unsoed, Skripsi, Kepanitiaan...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            const Text('JENIS FOLDER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final entry in [
                  (SpaceType.organisasi, 'Organisasi'),
                  (SpaceType.kepanitiaan, 'Kepanitiaan'),
                  (SpaceType.kuliah, 'Kuliah'),
                  (SpaceType.custom, 'Lainnya'),
                ])
                  ChoiceChip(
                    label: Text(entry.$2),
                    selected: _type == entry.$1,
                    onSelected: (_) => setState(() => _type = entry.$1),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'TEMPLATE ORGANISASI',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final entry in [
                  ('himpunan', 'Himpunan'),
                  ('kepanitiaan', 'Kepanitiaan'),
                  ('ukm', 'UKM'),
                  ('kosong', 'Kosong'),
                ])
                  ChoiceChip(
                    label: Text(entry.$2),
                    selected: _template == entry.$1,
                    onSelected: (_) => setState(() => _template = entry.$1),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            const Text('WARNA', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Row(
              children: [
                for (final k in colors)
                  GestureDetector(
                    onTap: () => setState(() => _colorKey = k),
                    child: Container(
                      width: 28,
                      height: 28,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: pastelColorForKey(k),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _colorKey == k ? AppColors.inkCharcoal : AppColors.borderWarm,
                          width: _colorKey == k ? 2.4 : 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () async {
                  final err = await Get.find<SpacesController>().createSpace(
                    name: _nameC.text,
                    type: _type,
                    template: _template,
                    colorKey: _colorKey,
                  );
                  if (!context.mounted) return;
                  if (err != null) {
                    setState(() => _error = err);
                  } else {
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.dockDark,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Buat Folder', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
