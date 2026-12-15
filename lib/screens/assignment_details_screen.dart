import 'package:material_ui/material_ui.dart';
import 'package:unimate_app/core/app_colors.dart';
import 'package:unimate_app/core/assignment_helper.dart';
import 'package:unimate_app/models/assignment.dart';
import 'package:provider/provider.dart';
import 'package:unimate_app/providers/assignment_details_provider.dart';
import 'package:unimate_app/providers/assignment_provider.dart';
import 'package:unimate_app/providers/dashboard_provider.dart';
import 'package:unimate_app/screens/add_assignment_screen.dart';
import 'package:unimate_app/widgets/deadline_progress_card.dart';
import 'package:unimate_app/widgets/reference_tab.dart';
import 'package:unimate_app/widgets/task_tab.dart';

class AssignmentDetailsScreen extends StatefulWidget {
  final Assignment assignment;

  const AssignmentDetailsScreen({super.key, required this.assignment});

  // open details screen with provider instance
  static Future<void> open(BuildContext context, Assignment assignment) async {
    if (assignment.assignmentId == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChangeNotifierProvider(
          create: (_) => AssignmentDetailsProvider(),
          child: AssignmentDetailsScreen(assignment: assignment),
        ),
      ),
    );
  }

  @override
  State<AssignmentDetailsScreen> createState() =>
      _AssignmentDetailsScreenState();
}

class _AssignmentDetailsScreenState extends State<AssignmentDetailsScreen> {
  late Assignment _assignment;

  //init state --> when we load the screen this is starting point
  @override
  void initState() {
    super.initState();
    _assignment = widget.assignment;
    // loads tasks and references after initial build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      //wait until initial screen build
      if (!mounted) return; // screen still exsit?
      final provider = context.read<AssignmentDetailsProvider>();
      final id = _assignment.sId;

      if (id == null) return;

      provider.getAllTasks(id);
      provider.getAllReferences(id);
    });
  }

  String _getAssignmentStatus() {
    switch (_assignment.status) {
      case 'submitted':
        return 'Submitted';
      case 'in_progress':
        return 'In progress';
      default:
        return 'Not started';
    }
  }

  @override
  Widget build(BuildContext context) {
    //listen to provider and rebuild UI when state change
    final isSaving = context.watch<AssignmentProvider>().isSaving;
    final detailsProvider = context.watch<AssignmentDetailsProvider>();

    final isBusy =
        isSaving ||
        detailsProvider.isSavingTask ||
        detailsProvider.isSavingReference;



    return Scaffold(
      appBar: AppBar(
        title: const Text('Assignment Details'),
        centerTitle: true,
        // edit and delete button disable when processing
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: isBusy ? null : _editAssignment,
            tooltip: 'Edit Assignment',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: isBusy ? null : _deleteAssignment,
            tooltip: 'Delete Assignment',
          ),
        ],
      ),
      body: SafeArea(
        // rebuild content when provider data changes
        child: Consumer<AssignmentDetailsProvider>(
          builder: (context, provider, child) {
            return _buildContent(provider);
          },
        ),
      ),
    );
  }

  //main layout of detail --> header / submit status button / tabs
  Widget _buildContent(AssignmentDetailsProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(provider),
          const SizedBox(height: 12),
          Text(
            'Status: ${_getAssignmentStatus()}',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          _buildSubmitButton(),
          const SizedBox(height: 20),
          Expanded(child: _buildTabs()),
        ],
      ),
    );
  }

  // header UI
  Widget _buildHeader(AssignmentDetailsProvider provider) {
    //get total task and done task count if task loaded
    final totalTasks = provider.hasLoadedTasks
        ? provider.totalTasks
        : (_assignment.totalTasks ?? 0);

    final doneTasks = provider.hasLoadedTasks
        ? provider.doneTasks
        : (_assignment.doneTasks ?? 0);

    final status = AssignmentHelper.getStatus(
      _assignment.startDate,
      _assignment.deadline,
      _assignment.targetFinishDate,
      totalTasks,
      doneTasks,
    );

    //calling custom widget
    return DeadlineProgressCard(
      title: _assignment.title ?? '',
      moduleName: _assignment.moduleName ?? '',
      priority: _assignment.priority ?? 'medium',
      daysLeft: AssignmentHelper.getDeadlineText(_assignment.deadline),
      deadline: AssignmentHelper.formatDeadline(_assignment.deadline),
      status: _assignment.status == 'submitted' ? 'Submitted' : status,
      timeProgress: AssignmentHelper.getTimeProgress(
        _assignment.startDate,
        _assignment.targetFinishDate ?? _assignment.deadline,
      ),
      workProgress: AssignmentHelper.getWorkProgress(totalTasks, doneTasks),
    );
  }

  //status button for submit status
  Widget _buildSubmitButton() {
    final isSubmitted = _assignment.status == 'submitted';

    return Consumer<AssignmentProvider>(
      builder: (context, provider, child) {
        return SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: provider.isSaving ? null : _updateStatus,
            //disable if process
            child: provider.isSaving
                ? const CircularProgressIndicator()
                : Text(
                    isSubmitted ? 'Mark as Unsubmitted' : 'Mark as Submitted',
                  ),
          ),
        );
      },
    );
  }

  // tabs for tasks and references
  Widget _buildTabs() {
    //tasks and references require a server ID
    if (_assignment.sId == null) {
      return const Center(
        child: Text('Sync this assignment first'),
      );
    }
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'To-do'),
              Tab(text: 'References'),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TabBarView(
              children: [
                TaskTab(
                  assignmentId: _assignment.sId!,
                  onTaskChanged:
                      _refreshAssignmentProgress, //refresh assignment progress
                ),
                ReferenceTab(assignmentId: _assignment.sId!),
              ],
            ),
          ),
        ],
      ),
    );
  }

  //** Assignment edit delete update status fuction **//
  //open the assignment edit form
  Future<void> _editAssignment() async {
    final success = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddAssignmentScreen(assignment: _assignment), //pass assignment
      ),
    );

    if (!mounted || success != true) return;

    final provider = context.read<AssignmentProvider>();
    final updatedAssignment =
        provider.selectedAssignment; //get updated assignment details

    // update screen assignment after a successful edit
    if (updatedAssignment != null) {
      setState(() {
        _assignment = updatedAssignment;
      });
    }
  }

  //deletion
  Future<void> _deleteAssignment() async {
    final id = _assignment.assignmentId;
    if (id == null) return;

    final provider = context.read<AssignmentProvider>();

    //show dialog box and confirm
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Assignment'),
          content: Text(
            'Are you sure you want to delete "${_assignment.title}"? '
            'All related tasks and references will also be deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted || provider.isSaving) {
      return;
    }

    final success = await provider.deleteAssignment(id);
    if (!mounted) return;

    if (success) {
      context.read<DashboardProvider>().loadDashboardStats();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Assignment deleted successfully')),
      );

      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.saveError ?? 'Failed to delete assignment'),
        ),
      );
    }
  }

  //mark as submit status mannualy
  Future<void> _updateStatus() async {
    final id = _assignment.assignmentId;
    if (id == null) return;

    final provider = context.read<AssignmentProvider>();

    // toggle between submitted and not started status
    final newStatus = _assignment.status == 'submitted'
        ? 'not_started'
        : 'submitted';

    final success = await provider.updateAssignmentStatus(id, newStatus);

    if (!mounted) return;

    if (success) {
      //if success get updates assignment and load dashboard
      final updatedAssignment = provider.selectedAssignment;
      if (updatedAssignment != null) {
        setState(() {
          _assignment = updatedAssignment;
        });
      }

      context.read<DashboardProvider>().loadDashboardStats();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Assignment status updated successfully')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.saveError ?? 'Failed to update status'),
        ),
      );
    }
  }

  //refresh assignment progress
  void _refreshAssignmentProgress() {
    final provider = context.read<AssignmentDetailsProvider>();

    setState(() {
      if (_assignment.status == 'not_started' && provider.doneTasks > 0) {
        _assignment.status = 'in_progress';
      }
    });

    context.read<AssignmentProvider>().getAllAssignments();
    context.read<DashboardProvider>().loadDashboardStats();
  }
}
