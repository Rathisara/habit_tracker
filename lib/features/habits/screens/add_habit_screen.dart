import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../models/habit_model.dart';
import '../providers/habit_provider.dart';

class AddHabitScreen extends StatefulWidget {
  const AddHabitScreen({super.key, this.habit});

  final HabitModel? habit;

  bool get isEditMode => habit != null;

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  static const _iconChoices = <String, IconData>{
    'brain': Icons.psychology_rounded,
    'book': Icons.menu_book_rounded,
    'dumbbell': Icons.fitness_center_rounded,
    'heart': Icons.favorite_rounded,
    'sun': Icons.wb_sunny_rounded,
    'moon': Icons.nightlight_round,
    'coffee': Icons.coffee_rounded,
    'sparkles': Icons.auto_awesome_rounded,
    'flame': Icons.local_fire_department_rounded,
    'leaf': Icons.eco_rounded,
    'camera': Icons.photo_camera_rounded,
    'layers': Icons.layers_rounded,
  };

  static const _colorChoices = <Color>[
    Color(0xFF256A68),
    Color(0xFF5C6BC0),
    Color(0xFFEF6C00),
    Color(0xFF8E24AA),
    Color(0xFFD32F2F),
    Color(0xFF2E7D32),
    Color(0xFF0277BD),
    Color(0xFF546E7A),
  ];

  String _selectedIconKey = 'heart';
  Color _selectedColor = const Color(0xFF256A68);
  TimeOfDay? _selectedTime;
  bool _isSaving = false;

  bool get _isEditMode => widget.isEditMode;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    if (habit == null) {
      return;
    }

    _titleController.text = habit.title;
    _descriptionController.text = habit.description ?? '';
    _selectedIconKey = habit.icon ?? _selectedIconKey;
    _selectedColor = HabitModel.parseColor(habit.color, fallback: _selectedColor);
    _selectedTime = _parseReminderTime(habit.reminderTime);
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(context: context, initialTime: _selectedTime ?? TimeOfDay.now());
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  TimeOfDay? _parseReminderTime(String? reminderTime) {
    if (reminderTime == null || reminderTime.isEmpty) {
      return null;
    }

    final parts = reminderTime.split(':');
    if (parts.length != 2) {
      return null;
    }

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) {
      return null;
    }

    return TimeOfDay(hour: hour, minute: minute);
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    setState(() => _isSaving = true);

    final habitProvider = context.read<HabitProvider>();
    if (_isEditMode) {
      await habitProvider.updateHabit(
        widget.habit!.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
          icon: _selectedIconKey,
          color: HabitModel.colorToHex(_selectedColor),
          reminderTime: _selectedTime == null
              ? null
              : '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}',
        ),
      );
    } else {
      await habitProvider.addHabit(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        icon: _selectedIconKey,
        color: HabitModel.colorToHex(_selectedColor),
        reminderTime: _selectedTime,
      );
    }

    if (!mounted) {
      return;
    }

    setState(() => _isSaving = false);

    if (habitProvider.errorMessage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isEditMode ? 'Habit updated successfully' : 'Habit added successfully')),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(habitProvider.errorMessage!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final habitProvider = context.watch<HabitProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditMode ? 'Edit Habit' : 'Add Habit')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomTextField(
                  controller: _titleController,
                  labelText: 'Title',
                  hintText: 'Drink more water',
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Enter a habit title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _descriptionController,
                  labelText: 'Description',
                  hintText: 'Why this habit matters',
                  maxLines: 3,
                ),
                const SizedBox(height: 20),
                Text('Icon', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _iconChoices.entries.map((entry) {
                    final isSelected = entry.key == _selectedIconKey;
                    return ChoiceChip(
                      label: Icon(entry.value, size: 18),
                      selected: isSelected,
                      onSelected: (_) => setState(() => _selectedIconKey = entry.key),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                Text('Color', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _colorChoices.map((color) {
                    final isSelected = color == _selectedColor;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedColor = color),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(color: isSelected ? colorScheme.onSurface : Colors.transparent, width: 2),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                Card(
                  child: ListTile(
                    title: const Text('Reminder time'),
                    subtitle: Text(_selectedTime == null ? 'No reminder set' : _selectedTime!.format(context)),
                    trailing: const Icon(Icons.schedule_rounded),
                    onTap: _pickReminderTime,
                  ),
                ),
                const SizedBox(height: 24),
                CustomButton(
                  text: _isEditMode ? 'Update Habit' : 'Add Habit',
                  isLoading: _isSaving || habitProvider.isProcessing,
                  onPressed: _save,
                ),
                if (habitProvider.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(habitProvider.errorMessage!, textAlign: TextAlign.center, style: TextStyle(color: colorScheme.error)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}