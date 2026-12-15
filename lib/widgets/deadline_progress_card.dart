import 'package:material_ui/material_ui.dart';
import 'package:unimate_app/core/app_colors.dart';

class DeadlineProgressCard extends StatelessWidget {
  //needed details
  final String title;
  final String moduleName;
  final String priority;
  final String daysLeft;
  final String deadline;
  final String status;
  final double timeProgress;
  final double workProgress;

  final VoidCallback? onTap; //clickable optional

  const DeadlineProgressCard({
    super.key,
    required this.title,
    required this.moduleName,
    required this.priority,
    required this.daysLeft,
    required this.deadline,
    required this.status,
    required this.timeProgress,
    required this.workProgress,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // get color for progress status
    Color statusColor = AppColors.neutral;

    if (status == 'Ahead') {
      statusColor = AppColors.success;
    } else if (status == 'Behind') {
      statusColor = AppColors.error;
    } else if (status == 'On track') {
      statusColor = AppColors.warning;
    }

    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: InkWell( //clickable card
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // heading, assignment title and status
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Chip(
                    label: Text(status),
                    backgroundColor: statusColor.withOpacity(0.1),
                    labelStyle: TextStyle(color: statusColor, fontSize: 12),
                    side: BorderSide.none,
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // module and priority
              Text(
                '$moduleName • $priority priority',
                style: TextStyle(color: Colors.grey[700], fontSize: 14),
              ),

              const SizedBox(height: 16),

              // left days and deadline
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    daysLeft,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  Text(
                    'Due: $deadline',
                    style: TextStyle(color: Colors.grey[700], fontSize: 12),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              //progress bars
              Text('Time used: ${(timeProgress * 100).round()}%'),
              const SizedBox(height: 6),

              LinearProgressIndicator(
                value: timeProgress,
                minHeight: 8,
                color: AppColors.primary,
                backgroundColor: AppColors.progressBackground,
                borderRadius: BorderRadius.circular(5),
              ),

              const SizedBox(height: 12),

              Text('Work done: ${(workProgress * 100).round()}%'),
              const SizedBox(height: 6),

              LinearProgressIndicator(
                value: workProgress,
                minHeight: 8,
                color: AppColors.success,
                backgroundColor: AppColors.progressBackground,
                borderRadius: BorderRadius.circular(5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
