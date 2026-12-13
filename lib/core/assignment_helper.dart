class AssignmentHelper {

  // calcualte remaining days
  static String getDeadlineText(String? deadline) {
    final dueDate = DateTime.tryParse(deadline ?? '');

    if (dueDate == null) {
      return 'No deadline';
    }

    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final due = DateTime.utc(dueDate.year, dueDate.month, dueDate.day);

    final days = due.difference(today).inDays;

    if (days == -1) {
      return '1 day overdue';
    } else if (days < 0) {
      return '${days.abs()} days overdue';
    } else if (days == 0) {
      return 'Due today';
    } else if (days == 1) {
      return 'Due tomorrow';
    } else {
      return '$days days left';
    }
  }

  // format deadline for display
  static String formatDeadline(String? deadline) {
    final date = DateTime.tryParse(deadline ?? '');
    if (date == null) {
      return 'Not available';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  // calculate status
  static String getStatus(String? start, String? deadline, String? targetFinishDate, int totalTasks, int doneTasks,) {
    final dueDate = DateTime.tryParse(deadline ?? '');
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);

    if (dueDate != null && dueDate.isBefore(today)) {
      return 'Behind';
    }

    if (totalTasks <= 0) {
      return 'No tasks';
    }

    final timeProgress = getTimeProgress(
      start, targetFinishDate ?? deadline,
    );

    final workProgress = getWorkProgress(totalTasks, doneTasks);

    final difference = workProgress - timeProgress;

    if (difference > 0.1) return 'Ahead';
    if (difference < -0.1) return 'Behind';

    return 'On track';
  }

  static double getTimeProgress(String? start, String? end) {
    final startDate = DateTime.tryParse(start ?? '');
    final endDate = DateTime.tryParse(end ?? '');

    if (startDate == null || endDate == null) {
      return 0.0;
    }

    final totalDays = endDate.difference(startDate).inDays;

    if (totalDays <= 0) return 0.0;

    final passedDays = DateTime.now().difference(startDate).inDays;

    return (passedDays / totalDays).clamp(0.0, 1.0);
  }

  static double getWorkProgress(int totalTasks, int doneTasks) {
    if (totalTasks <= 0) return 0.0;

    return (doneTasks / totalTasks).clamp(0.0, 1.0);
  }

}