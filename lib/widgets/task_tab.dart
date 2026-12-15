import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:unimate_app/core/app_colors.dart';
import 'package:unimate_app/core/assignment_helper.dart';
import 'package:unimate_app/models/task.dart';
import 'package:unimate_app/providers/assignment_details_provider.dart';
import 'package:unimate_app/widgets/task_form.dart';

class TaskTab extends StatefulWidget {
  final String assignmentId;
  final VoidCallback onTaskChanged; //callback to refresh assignment progress

  const TaskTab({super.key, required this.assignmentId, required this.onTaskChanged});

  @override
  State<TaskTab> createState() => _TaskTabState();
}

class _TaskTabState extends State<TaskTab> {
  @override
  Widget build(BuildContext context) {
    //rebuild task tab when provider state change
    return Consumer<AssignmentDetailsProvider>(
      builder: (context, provider, child) {
        return _buildTaskTab(provider);
      },
    );
  }

  //task list and add task button
  Widget _buildTaskTab(AssignmentDetailsProvider provider) {
    if (provider.isLoadingTasks) { //loader
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.taskError != null) { //show api errors
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(provider.taskError!),
            TextButton(
              onPressed: () {
                provider.getAllTasks(widget.assignmentId);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: provider.tasks.isEmpty
              ? const Center(child: Text('No tasks added yet'))
              : ListView.builder(
            itemCount: provider.tasks.length,
            itemBuilder: (context, index) { //loop and show
              final task = provider.tasks[index];
              return _buildTaskItem(task, provider);
            },
          ),
        ),
        const SizedBox(height: 12),
        SizedBox( //add button
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: provider.isSavingTask ? null : () => _showTaskForm(),
            icon: const Icon(Icons.add),
            label: const Text('Add Task'),
          ),
        ),
      ],
    );
  }

  //task item card ui
  Widget _buildTaskItem(Task task, AssignmentDetailsProvider provider) {
    final isDone = task.isDone == true;
    final dueDate = DateTime.tryParse(task.dueDate ?? ''); //convert

    final today = DateUtils.dateOnly(DateTime.now());

    // check incomplete task passed its due date
    final isOverdue =
        !isDone &&
            dueDate != null &&
            DateUtils.dateOnly(dueDate.toLocal()).isBefore(today);

    return Card(
      child: ListTile(
        leading: Checkbox(
          value: isDone,
          onChanged: provider.isSavingTask // mark as done and undone
              ? null
              : (value) => _toggleTask(task, value == true),
        ),
        title: Text(
          task.title ?? '',
          style: TextStyle(
            decoration: isDone
                ? TextDecoration.lineThrough
                : TextDecoration.none,
          ),
        ),
        subtitle: dueDate != null // show due date if available
            ? Text(
          'Due: ${AssignmentHelper.formatDeadline(task.dueDate)}',
          style: TextStyle(color: isOverdue ? AppColors.error : null),
        )
            : null,
        trailing: PopupMenuButton<String>( // end of row edit and delete options
          enabled: !provider.isSavingTask,
          onSelected: (value) {
            if (value == 'edit') {
              _showTaskForm(task: task);
            } else if (value == 'delete') {
              _deleteTask(task);
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }

  //update task
  Future<void> _toggleTask(Task task, bool isDone) async {
    final id = task.sId;
    if (id == null) return;

    final provider = context.read<AssignmentDetailsProvider>();

    final success = await provider.updateTask(id, isDone: isDone);

    if (!mounted) return;

    // notify detail screen to refresh assignment progress
    if (success) {
      widget.onTaskChanged();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.saveErrorTask ?? 'Failed to update task'),
        ),
      );
    }
  }

  //task deletion
  Future<void> _deleteTask(Task task) async {
    final id = task.sId;
    if (id == null) return;

    final provider = context.read<AssignmentDetailsProvider>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Task'),
          content: Text('Are you sure you want to delete "${task.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false), //close and pass false
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true), //close and pass true
              child: const Text(
                'Delete',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted || provider.isSavingTask) {
      return;
    }

    final success = await provider.deleteTask(id);
    if (!mounted) return;

    if (success) {
      widget.onTaskChanged();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Task deleted successfully'
              : provider.saveErrorTask ?? 'Failed to delete task',
        ),
      ),
    );
  }
  //open task form to add / edit a task
  Future<void> _showTaskForm({Task? task}) async {
    final provider = context.read<AssignmentDetailsProvider>();

    final success = await showModalBottomSheet<bool>(
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      context: context,
      builder: (sheetContext) {
        return ChangeNotifierProvider.value(
          value: provider,
          child: TaskForm( //pass exsiting content
            assignmentId: widget.assignmentId,
            task: task,
          ),
        );
      },
    );

    if (!mounted || success != true) return;
    widget.onTaskChanged();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          task != null
              ? 'Task updated successfully'
              : 'Task added successfully',
        ),
      ),
    );
  }

}