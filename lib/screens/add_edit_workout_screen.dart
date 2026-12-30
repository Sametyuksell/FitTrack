import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/fitness_provider.dart';

class AddEditWorkoutScreen extends StatefulWidget {
  final Map<String, dynamic>? existingWorkout;
  final String? initialTitle;
  final int? initialSets;
  final int? initialReps;

  const AddEditWorkoutScreen({
    super.key,
    this.existingWorkout,
    this.initialTitle,
    this.initialSets,
    this.initialReps,
  });

  @override
  State<AddEditWorkoutScreen> createState() => _AddEditWorkoutScreenState();
}

class _AddEditWorkoutScreenState extends State<AddEditWorkoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final ScrollController _quickPickScrollController = ScrollController();

  late TextEditingController _nameController;
  late TextEditingController _setsController;
  late TextEditingController _repsController;
  late TextEditingController _weightController;
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    final w = widget.existingWorkout;
    _nameController =
        TextEditingController(text: w?['title'] ?? widget.initialTitle ?? '');
    _setsController = TextEditingController(
      text: (w?['sets'] ?? widget.initialSets ?? 3).toString(),
    );
    _repsController = TextEditingController(
      text: (w?['reps'] ?? widget.initialReps ?? 12).toString(),
    );
    _weightController =
        TextEditingController(text: w?['weight']?.toString() ?? '0');
    _notesController = TextEditingController(text: w?['notes'] ?? '');
  }

  @override
  void dispose() {
    _quickPickScrollController.dispose();
    _nameController.dispose();
    _setsController.dispose();
    _repsController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _saveWorkout() {
    if (_formKey.currentState!.validate()) {
      final result = {
        'title': _nameController.text.trim(),
        'sets': int.parse(_setsController.text.trim()),
        'reps': int.parse(_repsController.text.trim()),
        'weight': double.parse(_weightController.text.trim()),
        'notes': _notesController.text.trim(),
        'isCompleted': widget.existingWorkout?['isCompleted'] ?? false,
      };
      Navigator.pop(context, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingWorkout != null;
    final availableExercises = context.watch<FitnessProvider>().exercises;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Antrenmanı Düzenle' : 'Yeni Antrenman Ekle'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (!isEditing && availableExercises.isNotEmpty) ...[
              Text(
                'Kütüphaneden Hızlı Seç',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 52,
                child: Scrollbar(
                  controller: _quickPickScrollController,
                  thumbVisibility: true,
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context).copyWith(
                      dragDevices: {
                        PointerDeviceKind.touch,
                        PointerDeviceKind.mouse,
                        PointerDeviceKind.trackpad,
                      },
                    ),
                    child: ListView.separated(
                      controller: _quickPickScrollController,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(bottom: 12),
                      itemCount: availableExercises.length > 8
                          ? 8
                          : availableExercises.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final exercise = availableExercises[index];
                        return ActionChip(
                          label: Text(exercise.name),
                          onPressed: () {
                            setState(() {
                              _nameController.text = exercise.name;
                              _setsController.text =
                                  exercise.defaultSets.toString();
                              _repsController.text =
                                  exercise.defaultReps.toString();
                            });
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Egzersiz Adı',
                hintText: 'Örn: Bench Press',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.fitness_center),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Lütfen egzersiz adını girin.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _setsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Set',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final n = int.tryParse(value ?? '');
                      if (n == null || n <= 0) {
                        return 'Geçerli bir set girin.';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _repsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Tekrar',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final n = int.tryParse(value ?? '');
                      if (n == null || n <= 0) {
                        return 'Geçerli bir tekrar girin.';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _weightController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Ağırlık (kg)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.monitor_weight_outlined),
              ),
              validator: (value) {
                final n = double.tryParse(value ?? '');
                if (n == null || n < 0) {
                  return 'Ağırlık 0 veya daha büyük olmalı.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Not (İsteğe bağlı)',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saveWorkout,
              icon: const Icon(Icons.save),
              label: Text(isEditing ? 'Güncelle' : 'Kaydet'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
