String? formatDeadlineBadge(DateTime? deadline, {DateTime? now}) {
  if (deadline == null) return null;
  final today = now ?? DateTime.now();
  final todayDate = DateTime(today.year, today.month, today.day);
  final deadlineDate = DateTime(deadline.year, deadline.month, deadline.day);
  final days = deadlineDate.difference(todayDate).inDays;

  if (days < 0) return 'Lewat';
  if (days == 0) return 'Hari ini';
  if (days == 1) return 'Besok';
  return 'H-$days';
}

bool isDeadlineUrgent(DateTime? deadline, {DateTime? now}) {
  if (deadline == null) return false;
  final today = now ?? DateTime.now();
  final todayDate = DateTime(today.year, today.month, today.day);
  final deadlineDate = DateTime(deadline.year, deadline.month, deadline.day);
  return deadlineDate.difference(todayDate).inDays <= 1;
}
