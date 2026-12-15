import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:unimate_app/core/assignment_helper.dart';
import 'package:unimate_app/models/task.dart';
import 'package:unimate_app/providers/assignment_details_provider.dart';

class TaskForm extends StatefulWidget {
  final String assignmentId;
  final Task? task; //pass only when edit

  const TaskForm({super.key, required this.assignmentId, this.task});

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final _formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();

  DateTime? dueDate;

  // check form is in edit mode?
  bool get isEditMode => widget.task != null;

  @override
  void initState() {
    super.initState();
    //patch edit value
    titleController.text = widget.task?.title ?? '';
    dueDate = DateTime.tryParse(widget.task?.dueDate ?? '');
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AssignmentDetailsProvider>( //rebuild form when provider state change
      builder: (context, provider, child) {
        return PopScope(
          canPop: !provider.isSavingTask, //when progress cant go back
          child: SingleChildScrollView( //scroll when keyboard is displsy
            padding: EdgeInsets.fromLTRB(20, 20, 20,
              MediaQuery.of(context).viewInsets.bottom + 20, //bottom padding for keyboardheight
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEditMode ? 'Edit Task' : 'Add Task',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 20),
                  //task title input
                  TextFormField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Task Title *',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter task title';
                      }
                      if (value.trim().length > 200) {
                        return 'Maximum 200 characters allowed';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // display date field and get selected date
                  _buildTaskDateField(context, dueDate, (date) {
                    setState(() {
                      dueDate = date;
                    });
                  }),
                  const SizedBox(height: 24),

                  const SizedBox(height: 8),

                  SizedBox( //cancel button
                    width: double.infinity,
                    child: TextButton(
                      onPressed: provider.isSavingTask
                          ? null
                          : () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                  ),

                  SizedBox( //save button
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: provider.isSavingTask ? null : _saveTask,
                      child: provider.isSavingTask
                          ? const CircularProgressIndicator()
                          : Text(isEditMode ? 'Update Task' : 'Save Task'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  //due date field
  Widget _buildTaskDateField(
    BuildContext context,
    DateTime? dueDate,
    ValueChanged<DateTime?> onDateChanged,
  ) {
    return InkWell(
      onTap: () async { //open date picker
        final pickedDate = await showDatePicker(
          context: context,
          initialDate: dueDate ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        //pass selected date
        if (pickedDate != null && context.mounted) {
          onDateChanged(pickedDate);
        }
      },
      child: InputDecorator( //input field
        decoration: InputDecoration(
          labelText: 'Due Date (Optional)',
          suffixIcon: dueDate != null
              ? IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => onDateChanged(null),
                )
              : const Icon(Icons.calendar_today),
        ),
        child: Text( //display date or placeholder
          dueDate == null
              ? 'Select date'
              : AssignmentHelper.formatDeadline(dueDate.toIso8601String()),
        ),
      ),
    );
  }

  //save task
  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<AssignmentDetailsProvider>();

    if (provider.isSavingTask) return;

    final title = titleController.text.trim();
    final dueDateValue = dueDate?.toIso8601String(); //convert to ISO format before save
    bool success;

    if (isEditMode) {
      final id = widget.task?.sId;
      if (id == null) return;

      success = await provider.updateTask(
        id,
        title: title,
        dueDate: dueDateValue,
        clearDueDate: dueDate == null,
      );
    } else {
      success = await provider.createTask(
        widget.assignmentId,
        title,
        dueDateValue,
      );
    }

    if (!mounted) return;
    if (success) {
      Navigator.pop(context, true); //close popup and return true
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.saveErrorTask ?? 'Failed to save task'),
        ),
      );
    }
  }
}
