import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../goals/domain/goal.dart';
import '../../../goals/presentation/widgets/choice_chip_group.dart';
import '../../../goals/presentation/widgets/date_form_field.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../reminders/domain/reminder_settings.dart';
import '../../../reminders/presentation/providers/notification_settings_provider.dart';
import '../../../reminders/presentation/widgets/reminder_form_section.dart';
import '../../domain/task.dart';
import '../../domain/task_validator.dart';
import '../providers/tasks_provider.dart';
import '../task_actions.dart';
import '../task_presentation.dart';

/// Form used both to add a task to a goal and to edit an existing task.
class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, required this.goal, this.task});

  /// The goal the task belongs to.
  final Goal goal;

  /// When null the form creates a new task.
  final Task? task;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late TaskPriority _priority;
  late TaskStatus _status;
  DateTime? _dueDate;
  late ReminderSettings _reminder;
  bool _saving = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController =
        TextEditingController(text: task?.description ?? '');
    _priority = task?.priority ?? TaskPriority.medium;
    _status = task?.status ?? TaskStatus.notStarted;
    _dueDate = task?.dueDate;
    _reminder = task?.reminder ?? ReminderSettings.standard;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final provider = context.read<TasksProvider>();
    final notifications = context.read<NotificationSettingsProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final input = TaskInput(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      priority: _priority,
      status: _status,
      dueDate: _dueDate,
      reminder: _reminder,
    );
    final skipped = skippedReminders(
      date: _dueDate,
      settings: _reminder,
      notifications: notifications,
    );
    final saved = _isEditing
        ? await provider.update(widget.task!.id, input)
        : await provider.add(widget.goal.id, input);

    if (!mounted) return;
    if (saved) {
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.taskSaved)));
      if (skipped > 0) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.reminderSkippedPast)),
        );
      }
    } else {
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.taskSaveFailed)));
    }
  }

  Future<void> _delete() async {
    final deleted = await TaskActions.confirmAndDelete(context, widget.task!);
    if (deleted && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editTask : l10n.addTask),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: l10n.delete,
              icon: Icon(Icons.delete_outline, color: context.palette.danger),
              onPressed: _saving ? null : _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.sm,
              AppSpacing.screen,
              AppSpacing.xl,
            ),
            children: [
              // Shows which goal the task is for.
              Row(
                children: [
                  Icon(
                    Icons.flag_outlined,
                    size: 18,
                    color: context.colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      widget.goal.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.labelLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.fieldTitle,
                  hintText: l10n.fieldTitleHint,
                ),
                validator: (value) =>
                    TaskValidator.title(value)?.message(l10n),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _descriptionController,
                minLines: 3,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.fieldDescription,
                  alignLabelWithHint: true,
                ),
                validator: (value) =>
                    TaskValidator.description(value)?.message(l10n),
              ),
              const SizedBox(height: AppSpacing.lg),
              _FieldLabel(l10n.fieldPriority),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<TaskPriority>(
                  showSelectedIcon: false,
                  segments: [
                    for (final priority in TaskPriority.values)
                      ButtonSegment(
                        value: priority,
                        label: Text(priority.label(l10n)),
                      ),
                  ],
                  selected: {_priority},
                  onSelectionChanged: (selection) =>
                      setState(() => _priority = selection.first),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _FieldLabel(l10n.fieldStatus),
              ChoiceChipGroup<TaskStatus>(
                values: TaskStatus.values,
                selected: _status,
                labelOf: (value) => value.label(l10n),
                iconOf: (value) => value.icon,
                onSelected: (value) => setState(() => _status = value),
              ),
              const SizedBox(height: AppSpacing.lg),
              DateFormField(
                label: l10n.fieldDueDateOptional,
                value: _dueDate,
                initialPickerDate: widget.goal.startDate.isAfter(DateTime.now())
                    ? widget.goal.startDate
                    : DateTime.now(),
                onChanged: (date) => setState(() => _dueDate = date),
                onClear: () => setState(() => _dueDate = null),
                validator: () =>
                    TaskValidator.dueDate(widget.goal.startDate, _dueDate)
                        ?.message(l10n),
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(title: l10n.settingsReminders),
              ReminderFormSection(
                settings: _reminder,
                date: _dueDate,
                target: ReminderTarget.task,
                onChanged: (value) => setState(() => _reminder = value),
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text,
        style: context.textStyles.labelLarge?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
