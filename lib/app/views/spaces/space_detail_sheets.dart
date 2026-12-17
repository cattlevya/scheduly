import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/space_detail_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../models/enums.dart';

class AddDivisionSheet extends StatefulWidget {
  const AddDivisionSheet({super.key});

  @override
  State<AddDivisionSheet> createState() => _AddDivisionSheetState();
}

class _AddDivisionSheetState extends State<AddDivisionSheet> {
  final _nameC = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _nameC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SheetShell(
      title: 'Divisi Baru',
      error: _error,
      children: [
        TextField(
          controller: _nameC,
          decoration: const InputDecoration(
            labelText: 'Nama Divisi',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        _PrimaryBtn(
          label: 'Simpan Divisi',
          onTap: () async {
            final err = await Get.find<SpaceDetailController>().addDivision(_nameC.text);
            if (!context.mounted) return;
            if (err != null) {
              setState(() => _error = err);
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ],
    );
  }
}

class AddProkerSheet extends StatefulWidget {
  const AddProkerSheet({super.key});

  @override
  State<AddProkerSheet> createState() => _AddProkerSheetState();
}

class _AddProkerSheetState extends State<AddProkerSheet> {
  final _nameC = TextEditingController();
  final _descC = TextEditingController();
  int? _divisionId;
  ProkerStatus _status = ProkerStatus.rencana;
  final DateTime _start = DateTime.now();
  final DateTime _end = DateTime.now().add(const Duration(days: 30));
  String? _error;

  @override
  void dispose() {
    _nameC.dispose();
    _descC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<SpaceDetailController>();
    return _SheetShell(
      title: 'Proker Baru',
      error: _error,
      children: [
        TextField(
          controller: _nameC,
          decoration: const InputDecoration(
            labelText: 'Nama Proker',
            hintText: 'mis. Dies Natalis Informatika 2026',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          children: [
            ChoiceChip(
              label: const Text('Tanpa Divisi'),
              selected: _divisionId == null,
              onSelected: (_) => setState(() => _divisionId = null),
            ),
            for (final d in c.divisions)
              ChoiceChip(
                label: Text(d.name),
                selected: _divisionId == d.id,
                onSelected: (_) => setState(() => _divisionId = d.id),
              ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _descC,
          decoration: const InputDecoration(
            labelText: 'Deskripsi',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final st in ProkerStatus.values)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(st.name[0].toUpperCase() + st.name.substring(1)),
                  selected: _status == st,
                  onSelected: (_) => setState(() => _status = st),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _PrimaryBtn(
          label: 'Simpan Proker',
          onTap: () async {
            final err = await c.saveProker(
              name: _nameC.text,
              divisionId: _divisionId,
              description: _descC.text,
              status: _status,
              startDate: _start,
              endDate: _end,
            );
            if (!context.mounted) return;
            if (err != null) {
              setState(() => _error = err);
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ],
    );
  }
}

class AddSpaceTaskSheet extends StatefulWidget {
  const AddSpaceTaskSheet({super.key});

  @override
  State<AddSpaceTaskSheet> createState() => _AddSpaceTaskSheetState();
}

class _AddSpaceTaskSheetState extends State<AddSpaceTaskSheet> {
  final _titleC = TextEditingController();
  final _notesC = TextEditingController();
  TaskPriority _prio = TaskPriority.medium;
  String? _error;

  @override
  void dispose() {
    _titleC.dispose();
    _notesC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SheetShell(
      title: 'Tugas Organisasi',
      error: _error,
      children: [
        TextField(
          controller: _titleC,
          decoration: const InputDecoration(
            labelText: 'Judul Tugas',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _notesC,
          decoration: const InputDecoration(
            labelText: 'Catatan (Opsional)',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final e in [
              (TaskPriority.low, 'Rendah'),
              (TaskPriority.medium, 'Sedang'),
              (TaskPriority.high, 'Tinggi'),
            ])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(e.$2),
                  selected: _prio == e.$1,
                  onSelected: (_) => setState(() => _prio = e.$1),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _PrimaryBtn(
          label: 'Simpan Tugas',
          onTap: () async {
            final err = await Get.find<SpaceDetailController>().addSpaceTask(
              title: _titleC.text,
              notes: _notesC.text,
              priority: _prio,
            );
            if (!context.mounted) return;
            if (err != null) {
              setState(() => _error = err);
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ],
    );
  }
}

class AddSpaceEventSheet extends StatefulWidget {
  const AddSpaceEventSheet({super.key});

  @override
  State<AddSpaceEventSheet> createState() => _AddSpaceEventSheetState();
}

class _AddSpaceEventSheetState extends State<AddSpaceEventSheet> {
  final _titleC = TextEditingController();
  final _locC = TextEditingController();
  final DateTime _date = DateTime.now();
  String? _error;

  @override
  void dispose() {
    _titleC.dispose();
    _locC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SheetShell(
      title: 'Kegiatan Baru',
      error: _error,
      children: [
        TextField(
          controller: _titleC,
          decoration: const InputDecoration(
            labelText: 'Judul Kegiatan',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _locC,
          decoration: const InputDecoration(
            labelText: 'Lokasi (Opsional)',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        _PrimaryBtn(
          label: 'Simpan Kegiatan',
          onTap: () async {
            final err = await Get.find<SpaceDetailController>().saveEvent(
              title: _titleC.text,
              date: _date,
              startTime: '09:00',
              endTime: '11:00',
              location: _locC.text,
            );
            if (!context.mounted) return;
            if (err != null) {
              setState(() => _error = err);
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ],
    );
  }
}

class _SheetShell extends StatelessWidget {
  final String title;
  final String? error;
  final List<Widget> children;

  const _SheetShell({required this.title, this.error, required this.children});

  @override
  Widget build(BuildContext context) {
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
                Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            if (error != null) ...[
              Text(error!, style: const TextStyle(color: AppColors.alertRed, fontSize: 12.5)),
              const SizedBox(height: 8),
            ],
            ...children,
          ],
        ),
      ),
    );
  }
}

class _PrimaryBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PrimaryBtn({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.dockDark,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
    );
  }
}
