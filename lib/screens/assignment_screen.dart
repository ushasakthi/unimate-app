import 'package:material_ui/material_ui.dart';
import 'package:unimate_app/core/app_colors.dart';
import 'package:unimate_app/core/assignment_helper.dart';
import 'package:unimate_app/models/assignment.dart';
import 'package:provider/provider.dart';
import 'package:unimate_app/providers/assignment_provider.dart';
import 'package:unimate_app/providers/dashboard_provider.dart';
import 'package:unimate_app/screens/assignment_details_screen.dart';
import 'package:unimate_app/widgets/deadline_progress_card.dart';
import 'package:unimate_app/screens/add_assignment_screen.dart';

class AssignmentScreen extends StatefulWidget {
  const AssignmentScreen({super.key});

  @override
  State<AssignmentScreen> createState() => _AssignmentScreenState();
}

class _AssignmentScreenState extends State<AssignmentScreen> {
  //filter deafult variable
  String _sortOrder = 'earliest';

  //init state --> when we load the screen this is starting point
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      //wait until initial screen build
      if (!mounted) return; // screen still exsit?
      Provider.of<AssignmentProvider>(
            context,
            listen: false,
          ) //access provider and get response
          .getAllAssignments();
    });
  }

  //delete dialog
  Future<bool> _confirmDelete(Assignment assignment) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Assignment'),
          content: Text('Are you sure you want to delete ${assignment.title}?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false); // close the dialog and return false
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true); //close and return true
              },
              child: const Text('Delete', style: TextStyle(color: AppColors.error)),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  Widget _buildContent(AssignmentProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSearchBar(provider),
          const SizedBox(height: 16),

          _buildFilters(provider),
          const SizedBox(height: 20),

          Expanded(
            //remaining height scrollable
            child: _buildAssignmentList(provider),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assignments'), centerTitle: true),
      body: SafeArea(
        child: Consumer<AssignmentProvider>(
          //listens changes in the provider and rebuild
          builder: (context, provider, child) {
            return _buildContent(provider);
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddAssignmentScreen(),
            ),
          );
        },

        child: const Icon(Icons.add, color: AppColors.textOnPrimary),
      ),
    );
  }

  //search field
  Widget _buildSearchBar(AssignmentProvider provider) {
    return TextField(
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search by title or module',
        prefixIcon: const Icon(Icons.search),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
      ),
      onSubmitted: (value) {
        //calls provider search method and get list
        provider.setSearch(value.trim());
      },
    );
  }

  //filter dropdowns
  Widget _buildFilters(AssignmentProvider provider) {
    return Row(
      children: [
        //status dropdown
        Expanded(
          child: DropdownButton<String>(
            isExpanded: true,
            value: provider.status,
            items: const [
              DropdownMenuItem(value: '', child: Text('All statuses')),
              DropdownMenuItem(
                value: 'not_started',
                child: Text('Not started'),
              ),
              DropdownMenuItem(
                value: 'in_progress',
                child: Text('In progress'),
              ),
              DropdownMenuItem(value: 'submitted', child: Text('Submitted')),
            ],
            onChanged: (value) {
              provider.setStatus(value ?? ''); // calls provider method
            },
          ),
        ),

        const SizedBox(width: 12),
        //priority dropdown
        Expanded(
          child: DropdownButton<String>(
            isExpanded: true,
            value: provider.priority,
            items: const [
              DropdownMenuItem(value: '', child: Text('Priority')),
              DropdownMenuItem(value: 'low', child: Text('Low')),
              DropdownMenuItem(value: 'medium', child: Text('Medium')),
              DropdownMenuItem(value: 'high', child: Text('High')),
            ],
            onChanged: (value) {
              provider.setPriority(value ?? '');
            },
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: DropdownButton<String>(
            isExpanded: true,
            value: _sortOrder, //defaule
            items: const [
              DropdownMenuItem(value: 'earliest', child: Text('Earliest')),
              DropdownMenuItem(value: 'latest', child: Text('Latest')),
            ],
            onChanged: (value) {
              setState(() {
                _sortOrder = value ?? 'earliest'; //set value
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAssignmentList(AssignmentProvider provider) {
    //loader
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // show API error message
    if (provider.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(provider.errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                provider.getAllAssignments();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (provider.assignments.isEmpty) {
      return const Center(child: Text('No assignments found'));
    }
    // based on sortorder save assignment list
    final assignments = _sortOrder == 'latest'
        ? provider.assignments.reversed.toList()
        : provider.assignments;

    return ListView.builder(
      itemCount: assignments.length,
      itemBuilder: (context, index) {
        //loops list
        final assignment = assignments[index];
        //get current assignment status
        final status = AssignmentHelper.getStatus(
          assignment.startDate,
          assignment.deadline,
          assignment.targetFinishDate,
          assignment.totalTasks ?? 0,
          assignment.doneTasks ?? 0,
        );

        //allow user to delete
        return Dismissible(
          key: ValueKey(assignment.assignmentId), //seleted assignment id
          direction: DismissDirection.endToStart, //right to left swipe

          background: Container(
            color: AppColors.error,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: AppColors.textOnPrimary),
          ),

          confirmDismiss: (direction) async {
            if (provider.isSaving) return false;
            final confirmed = await _confirmDelete(assignment); //get user response
            if (!confirmed || !mounted) {return false;} //stop process if user cancel or screen not alive

            final id = assignment.assignmentId;
            if (id == null) {return false;} //get assignment id, if not stop

            final success = await provider.deleteAssignment(id); //call deletion
            if (!mounted) {return false;} //check screen alive
            //if success load updated list else show errow
            if (success) {
              context.read<DashboardProvider>().loadDashboardStats();

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Assignment deleted successfully'),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    provider.saveError ?? 'Failed to delete assignment',
                  ),
                ),
              );
            }
            return false;
          },

          child: DeadlineProgressCard(//calls custom widget
            title: assignment.title ?? '',
            moduleName: assignment.moduleName ?? '',
            priority: assignment.priority ?? '',
            daysLeft: AssignmentHelper.getDeadlineText(assignment.deadline),
            deadline: AssignmentHelper.formatDeadline(assignment.deadline),
            status: assignment.status == 'submitted' ? 'Submitted' : status,
            timeProgress: AssignmentHelper.getTimeProgress(
              assignment.startDate,
              assignment.targetFinishDate ?? assignment.deadline,
            ),
            workProgress: AssignmentHelper.getWorkProgress(
              assignment.totalTasks ?? 0,
              assignment.doneTasks ?? 0,
            ),
            onTap: () => AssignmentDetailsScreen.open(
              context,
              assignment,
            ), //when click open detail screen
          ),
        );
      },
    );
  }
}
