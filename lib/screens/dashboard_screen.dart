import 'package:material_ui/material_ui.dart';
import 'package:unimate_app/core/app_colors.dart';
import 'package:unimate_app/models/dashboard.dart';
import 'package:provider/provider.dart';
import 'package:unimate_app/providers/dashboard_provider.dart';
import 'package:unimate_app/screens/assignment_details_screen.dart';
import 'package:unimate_app/widgets/deadline_progress_card.dart';
import 'package:unimate_app/core/assignment_helper.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  //init state --> when we load the screen this is starting point
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      //wait until initial screen build
      if (!mounted) return; // screen still exsit?
      Provider.of<DashboardProvider>(
            context,
            listen: false,
          ) //access provider and get response
          .loadDashboardStats();
    });
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('UniMate'), centerTitle: true),
      body: SafeArea(
        child: Consumer<DashboardProvider>(
          builder: (context, provider, child) {
            // loader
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
                        provider.loadDashboardStats();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            // show no data
            if (provider.dashboard == null) {
              return const Center(child: Text('No data available'));
            }
            //get values
            final dueSoon = provider.dashboard?.dueSoon ?? [];
            final activeAssignments =
                provider.dashboard?.activeAssignments ?? [];

            return SingleChildScrollView( //scroller view
              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //due soon
                    const Text(
                      'Due Soon',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.progressBackground,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: dueSoon.isEmpty // if empty no data else show list card
                          ? const Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('No upcoming assignments'),
                            )
                          : Column(
                              children: dueSoon.map((assignment) {
                                return ListTile(
                                  title: Text(
                                    assignment.title ?? '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(assignment.moduleName ?? ''),
                                  trailing: Text(
                                    AssignmentHelper.getDeadlineText(assignment.deadline),
                                  ),
                                  onTap: () => AssignmentDetailsScreen.open(context, assignment),
                                );
                              }).toList(), // loop map and show result in list
                            ),
                    ),

                    const SizedBox(height: 24),

                    // active assignments section
                    const Text(
                      'Active Assignments',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    activeAssignments.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('No active assignments'),
                          )
                        : Column(
                            children: activeAssignments.map((assignment) { //loop assignment
                              // get assignment status
                              final status = AssignmentHelper.getStatus(assignment.startDate, assignment.deadline,   assignment.targetFinishDate, assignment.totalTasks ?? 0, assignment.doneTasks ?? 0,);

                              // show custom assignment card
                              return DeadlineProgressCard(
                                title: assignment.title ?? '',
                                moduleName: assignment.moduleName ?? '',
                                priority: assignment.priority ?? '',
                                daysLeft: AssignmentHelper.getDeadlineText(assignment.deadline),
                                deadline: AssignmentHelper.formatDeadline(assignment.deadline),
                                status: status,timeProgress:
                              AssignmentHelper.getTimeProgress(
                                assignment.startDate,
                                assignment.targetFinishDate ?? assignment.deadline,
                              ),
                                workProgress: AssignmentHelper.getWorkProgress(
                                  assignment.totalTasks ?? 0,
                                  assignment.doneTasks ?? 0,
                                ),
                                onTap: () => AssignmentDetailsScreen.open(context, assignment),
                              );
                            }).toList(),
                          ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
