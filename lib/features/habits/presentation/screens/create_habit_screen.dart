import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../main.dart';
import '../providers/habits_provider.dart';

/// Screen for creating or editing a habit with full customization.
class CreateHabitScreen extends ConsumerStatefulWidget {
  final int? habitId;

  const CreateHabitScreen({super.key, this.habitId});

  @override
  ConsumerState<CreateHabitScreen> createState() => _CreateHabitScreenState();
}

class _CreateHabitScreenState extends ConsumerState<CreateHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedIcon = 'check_circle';
  int _selectedColor = AppColors.habitColors[0].value;
  String _frequency = 'daily';
  String _targetType = 'once';
  int _targetValue = 1;
  String _category = '';
  TimeOfDay? _reminderTime;
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;

  bool get _isEditing => widget.habitId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _loadHabit();
    }
  }

  Future<void> _loadHabit() async {
    final db = ref.read(databaseProvider);
    final habit = await db.getHabitById(widget.habitId!);
    setState(() {
      _nameController.text = habit.name;
      _descriptionController.text = habit.description;
      _selectedIcon = habit.icon;
      _selectedColor = habit.color;
      _frequency = habit.frequency;
      _targetType = habit.targetType;
      _targetValue = habit.targetValue;
      _category = habit.category;
      _startDate = habit.startDate;
      _endDate = habit.endDate;
      if (habit.reminderTime != null && habit.reminderTime!.isNotEmpty) {
        final parts = habit.reminderTime!.split(':');
        _reminderTime = TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        );
      }
    });
  }

  Future<void> _saveHabit() async {
    if (!_formKey.currentState!.validate()) return;

    final db = ref.read(databaseProvider);
    final reminderStr = _reminderTime != null
        ? '${_reminderTime!.hour.toString().padLeft(2, '0')}:${_reminderTime!.minute.toString().padLeft(2, '0')}'
        : null;

    if (_isEditing) {
      final existing = await db.getHabitById(widget.habitId!);
      await db.updateHabit(existing.copyWith(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        icon: _selectedIcon,
        color: _selectedColor,
        frequency: _frequency,
        targetType: _targetType,
        targetValue: _targetValue,
        category: _category,
        reminderTime: Value(reminderStr),
        startDate: _startDate,
        endDate: Value(_endDate),
        updatedAt: DateTime.now(),
      ));
    } else {
      await db.insertHabit(HabitsCompanion.insert(
        name: _nameController.text.trim(),
        description: Value(_descriptionController.text.trim()),
        icon: Value(_selectedIcon),
        color: Value(_selectedColor),
        frequency: Value(_frequency),
        targetType: Value(_targetType),
        targetValue: Value(_targetValue),
        category: Value(_category),
        reminderTime: Value(reminderStr),
        startDate: Value(_startDate),
        endDate: Value(_endDate),
      ));
    }

    ref.invalidate(habitsListProvider);

    if (mounted) {
      context.pop();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Habit' : 'New Habit'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.close_rounded),
        ),
        actions: [
          FilledButton(
            onPressed: _saveHabit,
            child: const Text('Save'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Name ────────────────────────────────────────────────
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Habit Name',
                hintText: 'e.g., Morning Meditation',
                prefixIcon: Icon(Icons.edit_rounded),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a habit name';
                }
                return null;
              },
              textCapitalization: TextCapitalization.sentences,
              autofocus: !_isEditing,
            ),
            const SizedBox(height: 16),

            // ── Description ─────────────────────────────────────────
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'Why is this habit important?',
                prefixIcon: Icon(Icons.description_rounded),
              ),
              maxLines: 3,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 24),

            // ── Color Picker ────────────────────────────────────────
            Text('Color', style: textTheme.titleSmall),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: AppColors.habitColors.map((color) {
                final isSelected = color.value == _selectedColor;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = color.value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(
                              color: colorScheme.onSurface,
                              width: 3,
                            )
                          : null,
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: color.withValues(alpha: 0.4),
                                blurRadius: 8,
                              )
                            ]
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check_rounded,
                            color: Colors.white, size: 20)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // ── Frequency ───────────────────────────────────────────
            Text('Frequency', style: textTheme.titleSmall),
            const SizedBox(height: 10),
            _buildSegmentedControl(
              options: const {
                'daily': 'Daily',
                'weekly': 'Weekly',
                'monthly': 'Monthly',
              },
              selected: _frequency,
              onChanged: (v) => setState(() => _frequency = v),
            ),
            const SizedBox(height: 24),

            // ── Target Type ─────────────────────────────────────────
            Text('Goal', style: textTheme.titleSmall),
            const SizedBox(height: 10),
            _buildSegmentedControl(
              options: const {
                'once': 'Complete',
                'multiple': 'Multiple',
                'numeric': 'Numeric',
              },
              selected: _targetType,
              onChanged: (v) => setState(() => _targetType = v),
            ),
            if (_targetType != 'once') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    _targetType == 'numeric' ? 'Target value:' : 'Times:',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(width: 16),
                  IconButton.filled(
                    onPressed: _targetValue > 1
                        ? () => setState(() => _targetValue--)
                        : null,
                    icon: const Icon(Icons.remove_rounded, size: 18),
                    style: IconButton.styleFrom(
                      minimumSize: const Size(36, 36),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      '$_targetValue',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton.filled(
                    onPressed: () => setState(() => _targetValue++),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    style: IconButton.styleFrom(
                      minimumSize: const Size(36, 36),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),

            // ── Reminder ────────────────────────────────────────────
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.notifications_active_rounded,
                  color: colorScheme.primary,
                ),
                title: const Text('Reminder'),
                subtitle: Text(
                  _reminderTime != null
                      ? _reminderTime!.format(context)
                      : 'Not set',
                ),
                trailing: _reminderTime != null
                    ? IconButton(
                        onPressed: () =>
                            setState(() => _reminderTime = null),
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: _reminderTime ?? const TimeOfDay(hour: 8, minute: 0),
                  );
                  if (time != null) {
                    setState(() => _reminderTime = time);
                  }
                },
              ),
            ),
            const SizedBox(height: 12),

            // ── Start Date ──────────────────────────────────────────
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.calendar_today_rounded,
                  color: colorScheme.primary,
                ),
                title: const Text('Start Date'),
                subtitle: Text(
                  '${_startDate.day}/${_startDate.month}/${_startDate.year}',
                ),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _startDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (date != null) {
                    setState(() => _startDate = date);
                  }
                },
              ),
            ),
            const SizedBox(height: 12),

            // ── End Date ────────────────────────────────────────────
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.event_rounded,
                  color: colorScheme.primary,
                ),
                title: const Text('End Date (optional)'),
                subtitle: Text(
                  _endDate != null
                      ? '${_endDate!.day}/${_endDate!.month}/${_endDate!.year}'
                      : 'No end date',
                ),
                trailing: _endDate != null
                    ? IconButton(
                        onPressed: () => setState(() => _endDate = null),
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _endDate ?? _startDate.add(const Duration(days: 30)),
                    firstDate: _startDate,
                    lastDate: DateTime(2030),
                  );
                  if (date != null) {
                    setState(() => _endDate = date);
                  }
                },
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentedControl({
    required Map<String, String> options,
    required String selected,
    required ValueChanged<String> onChanged,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: options.entries.map((entry) {
        final isSelected = entry.key == selected;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: entry.key != options.keys.last ? 8 : 0,
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: Material(
                color: isSelected
                    ? colorScheme.primaryContainer
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                child: InkWell(
                  onTap: () => onChanged(entry.key),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      border: Border.all(
                        color: isSelected
                            ? colorScheme.primary.withValues(alpha: 0.3)
                            : colorScheme.outline.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      entry.value,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isSelected
                            ? colorScheme.onPrimaryContainer
                            : colorScheme.onSurface.withValues(alpha: 0.6),
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
