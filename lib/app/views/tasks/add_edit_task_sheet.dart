import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/task_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../models/entities.dart';
import '../../models/enums.dart';

class AddEditTaskSheet extends StatefulWidget {
  final TaskItem? existing;

  const AddEditTaskSheet({super.key, this.existing});

  @override
  State<AddEditTaskSheet> createState() => _AddEditTaskSheetState();
}

class _AddEditTaskSheetState extends State<AddEditTaskSheet> {
  late final TextEditingController _titleC;
  late final TextEditingController _notesC;
  DateTime? _deadline;
  late TaskPriority _priority;
  late int _spaceId;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleC = TextEditingController(text: e?.title ?? '');
    _notesC = TextEditingController(text: e?.notes ?? '');
    _deadline = e?.deadlineMs != null
        ? DateTime.fromMillisecondsSinceEpoch(e!.deadlineMs!)
        : null;
    _priority = e?.priority ?? TaskPriority.medium;
    _spaceId = e?.spaceId ?? (Get.find<TaskController>().selectedSpaceId.value ?? 1);
  }

  @override
  void dispose() {
    _titleC.dispose();
    _notesC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final taskCtrl = Get.find<TaskController>();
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
                Text(
                  widget.existing == null ? 'Tugas Baru' : 'Edit Tugas',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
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
              controller: _titleC,
              decoration: const InputDecoration(
                labelText: 'Judul',
                hintText: 'Judul tugas...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _notesC,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan',
                hintText: 'Catatan opsional...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _deadline ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2035),
                );
                if (d != null) {
                  setState(() {
                    _deadline = DateTime(d.year, d.month, d.day, 23, 59);
                  });
                }
              },
              icon: const Icon(Icons.event_outlined),
              label: Text(
                _deadline == null
                    ? 'Pilih tanggal deadline'
                    : '${_deadline!.day}/${_deadline!.month}/${_deadline!.year}',
              ),
            ),
            const SizedBox(height: 10),
            const Text('PRIORITAS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Row(
              children: [
                for (final entry in [
                  (TaskPriority.low, 'Rendah'),
                  (TaskPriority.medium, 'Sedang'),
                  (TaskPriority.high, 'Tinggi'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(entry.$2),
                      selected: _priority == entry.$1,
                      onSelected: (_) => setState(() => _priority = entry.$1),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            const Text('FOLDER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final sp in taskCtrl.spaces)
                  ChoiceChip(
                    label: Text(sp.name),
                    selected: _spaceId == sp.id,
                    onSelected: (_) => setState(() => _spaceId = sp.id),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () async {
                  final err = await taskCtrl.saveTask(
                    existing: widget.existing,
                    title: _titleC.text,
                    notes: _notesC.text,
                    spaceId: _spaceId,
                    deadlineMs: _deadline?.millisecondsSinceEpoch,
                    priority: _priority,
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
                child: const Text('Simpan Tugas', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
