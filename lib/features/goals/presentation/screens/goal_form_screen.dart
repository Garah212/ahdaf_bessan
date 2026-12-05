import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../reminders/domain/reminder_settings.dart';
import '../../../reminders/presentation/providers/notification_settings_provider.dart';
import '../../../reminders/presentation/widgets/reminder_form_section.dart';
import '../../domain/goal.dart';
import '../../domain/goal_validator.dart';
import '../goal_actions.dart';
import '../goal_presentation.dart';
import '../providers/goals_provider.dart';
import '../widgets/choice_chip_group.dart';
import '../widgets/date_form_field.dart';

/// Form used both to add a goal and to edit an existing one.
class GoalFormScreen extends StatefulWidget {
  const GoalFormScreen({super.key, this.goal});

  /// When null the form creates a new goal.
  final Goal? goal;

  @override
  State<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends State<GoalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late GoalCategory _category;
  late GoalPriority _priority;
  late GoalStatus _status;
  late DateTime _startDate;
  DateTime? _deadline;
  late ReminderSettings _reminder;
  bool _saving = false;

  bool get _isEditing => widget.goal != null;

  @override
  void initState() {
    super.initState();
    final goal = widget.goal;
    final now = DateTime.now();
    _titleController = TextEditingController(text: goal?.title ?? '');
    _descriptionController =
        TextEditingController(text: goal?.description ?? '');
    _category = goal?.category ?? GoalCategory.personalDevelopment;
    _priority = goal?.priority ?? GoalPriority.medium;
    _status = goal?.status ?? GoalStatus.notStarted;
    _startDate = goal?.startDate ?? DateTime(now.year, now.month, now.day);
    _deadline = goal?.deadline;
    _reminder = goal?.reminder ?? ReminderSettings.standard;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final provider = context.read<GoalsProvider>();
    final notifications = context.read<NotificationSettingsProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final input = GoalInput(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category,
      priority: _priority,
      startDate: _startDate,
      deadline: _deadline!,
      status: _status,
      reminder: _reminder,
    );
    final skipped = skippedReminders(
      date: _deadline,
      settings: _reminder,
      notifications: notifications,
    );
    final saved = _isEditing
        ? await provider.update(widget.goal!.id, input)
        : await provider.add(input);

    if (!mounted) return;
    if (saved) {
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.goalSaved)));
      if (skipped > 0) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.reminderSkippedPast)),
        );
      }
    } else {
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
    }
  }

  Future<void> _delete() async {
    final deleted = await GoalActions.confirmAndDelete(context, widget.goal!);
    if (deleted && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editGoal : l10n.addGoal),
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
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.fieldTitle,
                  hintText: l10n.fieldTitleHint,
                ),
                validator: (value) =>
                    GoalValidator.title(value)?.message(l10n),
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
                    GoalValidator.description(value)?.message(l10n),
              ),
              const SizedBox(height: AppSpacing.lg),
              _FieldLabel(l10n.fieldCategory),
              ChoiceChipGroup<GoalCategory>(
                values: GoalCategory.values,
                selected: _category,
                labelOf: (value) => value.label(l10n),
                iconOf: (value) => value.icon,
                onSelected: (value) => setState(() => _category = value),
              ),
              const SizedBox(height: AppSpacing.lg),
              _FieldLabel(l10n.fieldPriority),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<GoalPriority>(
                  showSelectedIcon: false,
                  segments: [
                    for (final priority in GoalPriority.values)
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
              ChoiceChipGroup<GoalStatus>(
                values: GoalStatus.values,
                selected: _status,
                labelOf: (value) => value.label(l10n),
                iconOf: (value) => value.icon,
                onSelected: (value) => setState(() => _status = value),
              ),
              const SizedBox(height: AppSpacing.lg),
              DateFormField(
                label: l10n.fieldStartDate,
                value: _startDate,
                onChanged: (date) => setState(() => _startDate = date),
              ),
              const SizedBox(height: AppSpacing.md),
              DateFormField(
                label: l10n.fieldDeadline,
                value: _deadline,
                initialPickerDate: _startDate,
                onChanged: (date) => setState(() => _deadline = date),
                validator: () =>
                    GoalValidator.deadline(_startDate, _deadline)
                        ?.message(l10n),
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(title: l10n.settingsReminders),
              ReminderFormSection(
                settings: _reminder,
                date: _deadline,
                target: ReminderTarget.goal,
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
