import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/schedule_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../models/entities.dart';

class AddCourseSheet extends StatefulWidget {
  const AddCourseSheet({super.key});

  @override
  State<AddCourseSheet> createState() => _AddCourseSheetState();
}

class _AddCourseSheetState extends State<AddCourseSheet> {
  final _nameC = TextEditingController();
  final _codeC = TextEditingController();
  final _roomC = TextEditingController();
  final _lecturerC = TextEditingController();

  int _sks = 3;
  String _colorKey = 'sky';
  int _dayOfWeek = 1;
  String _startTime = '08:00';
  String _endTime = '09:40';
  String? _error;

  @override
  void dispose() {
    _nameC.dispose();
    _codeC.dispose();
    _roomC.dispose();
    _lecturerC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const days = ['SEN', 'SEL', 'RAB', 'KAM', 'JUM', 'SAB', 'MIN'];
    const colors = ['sky', 'mint', 'butter', 'lilac', 'pink'];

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
                  'Matkul & Sesi Baru',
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
                labelText: 'Nama Matkul',
                hintText: 'mis. Pemrograman Mobile',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _codeC,
                    decoration: const InputDecoration(
                      labelText: 'Kode (Opsional)',
                      hintText: 'IF2301',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _roomC,
                    decoration: const InputDecoration(
                      labelText: 'Ruang Kelas',
                      hintText: 'Lab L.3',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _lecturerC,
              decoration: const InputDecoration(
                labelText: 'Dosen (Opsional)',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('SKS:', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(width: 8),
                for (final n in [1, 2, 3, 4])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text('$n'),
                      selected: _sks == n,
                      onSelected: (_) => setState(() => _sks = n),
                    ),
                  ),
                const Spacer(),
                for (final k in colors)
                  GestureDetector(
                    onTap: () => setState(() => _colorKey = k),
                    child: Container(
                      width: 24,
                      height: 24,
                      margin: const EdgeInsets.only(left: 6),
                      decoration: BoxDecoration(
                        color: pastelColorForKey(k),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _colorKey == k ? AppColors.inkCharcoal : AppColors.borderWarm,
                          width: _colorKey == k ? 2.2 : 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              children: List.generate(7, (i) {
                return ChoiceChip(
                  label: Text(days[i]),
                  selected: _dayOfWeek == i + 1,
                  onSelected: (_) => setState(() => _dayOfWeek = i + 1),
                );
              }),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: const TimeOfDay(hour: 8, minute: 0),
                      );
                      if (picked != null) {
                        setState(() {
                          _startTime =
                              '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                        });
                      }
                    },
                    child: Text('Mulai: $_startTime'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: const TimeOfDay(hour: 9, minute: 40),
                      );
                      if (picked != null) {
                        setState(() {
                          _endTime =
                              '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                        });
                      }
                    },
                    child: Text('Selesai: $_endTime'),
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
                  final err = await Get.find<ScheduleController>().saveCourse(
                    name: _nameC.text,
                    code: _codeC.text,
                    room: _roomC.text,
                    lecturer: _lecturerC.text,
                    sks: _sks,
                    colorKey: _colorKey,
                    sessions: [
                      ClassSession(
                        courseId: 0,
                        dayOfWeek: _dayOfWeek,
                        startTime: _startTime,
                        endTime: _endTime,
                        room: _roomC.text.trim().isEmpty ? null : _roomC.text.trim(),
                      ),
                    ],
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
                child: const Text('Simpan Matkul', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
