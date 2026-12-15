import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unimate_app/models/assignment.dart';
import 'package:unimate_app/providers/assignment_provider.dart';
import 'package:unimate_app/providers/dashboard_provider.dart';
import 'package:unimate_app/providers/sync_provider.dart';

class AddAssignmentScreen extends StatefulWidget {
  //for edit purpose
  final Assignment? assignment;

  const AddAssignmentScreen({super.key, this.assignment});

  @override
  State<AddAssignmentScreen> createState() => _AddAssignmentScreenState();
}

class _AddAssignmentScreenState extends State<AddAssignmentScreen> {
  bool get isEditMode =>
      widget.assignment != null; //true if assignment record passed

  //create form
  final _formKey = GlobalKey<FormState>();

  //form fields
  final titleController = TextEditingController();
  final moduleNameController = TextEditingController();
  final descriptionController = TextEditingController();

  DateTime? startDate;
  DateTime? deadline;
  DateTime? targetFinishDate;
  String priority = 'medium';

  //init state --> when we load the screen this is starting point
  @override
  void initState() {
    super.initState();
    final assignment = widget.assignment;
    //in edit mode patch values in field
    if (assignment != null) {
      titleController.text = assignment.title ?? '';
      moduleNameController.text = assignment.moduleName ?? '';
      descriptionController.text = assignment.description ?? '';
      startDate = DateTime.tryParse(assignment.startDate ?? ''); //convert backend date to dart value
      deadline = DateTime.tryParse(assignment.deadline ?? '');
      targetFinishDate = DateTime.tryParse(
        assignment.targetFinishDate ?? '',
      );
      priority = assignment.priority ?? 'medium';
    }
  }

  // dispose controllers when screen removed
  @override
  void dispose() {
    titleController.dispose();
    moduleNameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveAssignment() async {
    // validate fields before saving
    if (!_formKey.currentState!.validate()) {
      return;
    }
    // access assignment provider
    final provider = context.read<AssignmentProvider>();

    // get form values
    final title = titleController.text.trim();
    final moduleName = moduleNameController.text.trim();
    final description = descriptionController.text.trim();
    final startDateValue = startDate!.toIso8601String();
    final deadlineValue = deadline!.toIso8601String();
    final targetDateValue = targetFinishDate?.toIso8601String();

    bool success;
    //create / update
    if (isEditMode) {
      success = await provider.updateAssignment(
        widget.assignment!.assignmentId!,
        title,
        moduleName,
        description,
        startDateValue,
        deadlineValue,
        targetDateValue,
        priority,
      );
    } else {
      success = await provider.createAssignment(
        title,
        moduleName,
        description,
        startDateValue,
        deadlineValue,
        targetDateValue,
        priority,
      );
    }

    if (!mounted) return; //check screen still alive

    if (success) { // if scuess refresh dashboard stats and pending unsync assignments
      context.read<DashboardProvider>().loadDashboardStats();
      context.read<SyncProvider>().loadPendingCount();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditMode
                ? 'Assignment updated successfully'
                : 'Assignment created successfully',
          ),
        ),
      );

      Navigator.pop(context, true); //return to previous screen
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.saveError ?? 'Failed to save assignment',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Assignment' : 'Add Assignment'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTextFields(),
                const SizedBox(height: 20),
                _buildDateFields(),
                const SizedBox(height: 20),
                _buildPriorityField(),
                const SizedBox(height: 24),
                _buildSaveButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  //title module name desc text fields
  Widget _buildTextFields() {
    return Column(
      children: [
        TextFormField(
          controller: titleController,
          decoration: const InputDecoration(
            labelText: 'Assignment Title *',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter assignment title';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        TextFormField(
          controller: moduleNameController,
          decoration: const InputDecoration(
            labelText: 'Module Name',
          ),
        ),

        const SizedBox(height: 16),

        TextFormField(
          controller: descriptionController,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Description',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }

  // start date deadline target finish date fiels
  Widget _buildDateFields() {
    return Column(
      children: [
        _buildDateField(
          'Start Date *', startDate, (date) {
          setState(() { // save selected date
            startDate = date;
          });
          },
          validator: (value) {
            if (value == null) {
              return 'Please select start date';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        _buildDateField(
            'Deadline *', deadline, (date) {
              setState(() {
                deadline = date;
              });
            },
          validator: (value) {
            if (value == null) {
              return 'Please select deadline';
            }
            if (startDate != null && !value.isAfter(startDate!)) {
              return 'Deadline must be after start date';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        _buildDateField(
          'Target Finish Date (Optional)',
          targetFinishDate,
              (date) {
            setState(() {
              targetFinishDate = date;
            });
          },
          isOptional: true,
          validator: (value) {
            if (value == null) return null;

            if ((startDate != null && value.isBefore(startDate!)) ||
                (deadline != null && value.isAfter(deadline!))) {
              return 'Must be between start date and deadline';
            }

            return null;
          },
        ),
      ],
    );
  }

  // prioirty field
  Widget _buildPriorityField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Priority'),
        const SizedBox(height: 10),

        SegmentedButton<String>(//priority as segment button
          segments: const [
            ButtonSegment(
              value: 'low',
              label: Text('Low'),
            ),
            ButtonSegment(
              value: 'medium',
              label: Text('Medium'),
            ),
            ButtonSegment(
              value: 'high',
              label: Text('High'),
            ),
          ],
          selected: {priority},
          onSelectionChanged: (value) {
            setState(() {
              priority = value.first; //get selected pirorty
            });
          },
        ),
      ],
    );
  }

  //save button
  Widget _buildSaveButton() {
    // listen provider changes and rebuild save button
    return Consumer<AssignmentProvider>(
      builder: (context, provider, child) {
        return SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: provider.isSaving //disable when process
                ? null
                : _saveAssignment,
            child: provider.isSaving
                ? const CircularProgressIndicator()
                : Text(isEditMode ? 'Update Assignment' : 'Save Assignment'),
          ),
        );
      },
    );
  }

  // date picker reusable field
  Widget _buildDateField(
      String label,
      DateTime? selectedDate,
      ValueChanged<DateTime?> onChanged, {// callback to update variable
        String? Function(DateTime?)? validator,
        bool isOptional = false,
      }) {
    return FormField<DateTime>(
      initialValue: selectedDate,
      validator: validator,
      builder: (field) {
        return InkWell( // cliabl e field
          onTap: () async {
            final pickedDate = await _pickDate(selectedDate);

            if (pickedDate != null && mounted) {
              field.didChange(pickedDate);//field get value
              onChanged(pickedDate);//save in variable
            }
          },
          child: InputDecorator(// give the custom date field
            decoration: InputDecoration(
              labelText: label,
              errorText: field.errorText,
              suffixIcon: isOptional && selectedDate != null
                  ? IconButton(
                icon: const Icon(Icons.close),//cler button for optional
                onPressed: () {
                  field.didChange(null);
                  onChanged(null);
                },
              )
                  : const Icon(Icons.calendar_today),
            ),
            child: Text(_formatDate(selectedDate)),
          ),
        );
      },
    );
  }

  // open calendar and return selected date
  Future<DateTime?> _pickDate(DateTime? selectedDate) async {
    return await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
  }

  //format dates method for display
  String _formatDate(DateTime? date) {
    if (date == null) return 'Select date';
    return '${date.day}/${date.month}/${date.year}';
  }


}
