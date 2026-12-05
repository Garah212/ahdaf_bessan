import 'task.dart';

/// Decides which completion time to store after a task is saved.
///
/// * Not completed → no completion time.
/// * Becomes completed now → [now].
/// * Was already completed → keep what was stored. For tasks completed before
///   completion dates were tracked this stays null: the date is unknown and
///   is never guessed (for example from `updatedAt`).
DateTime? resolveCompletedAt({
  required TaskStatus? previousStatus,
  required DateTime? previousCompletedAt,
  required TaskStatus nextStatus,
  required DateTime now,
}) {
  if (nextStatus != TaskStatus.completed) return null;
  if (previousStatus == TaskStatus.completed) return previousCompletedAt;
  return now;
}
