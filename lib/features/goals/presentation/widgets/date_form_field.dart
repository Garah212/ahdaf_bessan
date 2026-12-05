import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/utils/context_extensions.dart';

/// Read-only field that opens a date picker. Shows validation errors.
class DateFormField extends StatelessWidget {
  const DateFormField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.validator,
    this.initialPickerDate,
    this.onClear,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final String? Function()? validator;

  /// Date the picker opens on when [value] is empty.
  final DateTime? initialPickerDate;

  /// When set, a clear button is shown while a date is selected.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return FormField<DateTime>(
      validator: validator == null ? null : (_) => validator!(),
      builder: (state) {
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: value ?? initialPickerDate ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (picked == null) return;
            onChanged(picked);
            state.didChange(picked);
          },
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              errorText: state.errorText,
              suffixIcon: value != null && onClear != null
                  ? IconButton(
                      tooltip: l10n.clearDate,
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () {
                        onClear!();
                        state.didChange(null);
                      },
                    )
                  : const Icon(Icons.calendar_today_outlined, size: 20),
            ),
            child: Text(
              value == null ? l10n.selectDate : l10n.dateValue(value!),
              style: context.textStyles.bodyLarge?.copyWith(
                color: value == null ? context.colors.onSurfaceVariant : null,
              ),
            ),
          ),
        );
      },
    );
  }
}
