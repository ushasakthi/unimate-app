import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:unimate_app/core/app_colors.dart';
import 'package:unimate_app/providers/assignment_provider.dart';
import 'package:unimate_app/providers/auth_provider.dart';
import 'package:unimate_app/providers/dashboard_provider.dart';
import 'package:unimate_app/screens/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile'), centerTitle: true),

      body: SafeArea(
        child: Consumer<AuthProvider>( //listen authentication provider changes
          builder: (context, provider, child) {
            final user = provider.user; //get logged in user

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildUserDetails(user?.name ?? '', user?.email ?? ''),
                  const SizedBox(height: 24),
                  _buildSyncStatus(),
                  const SizedBox(height: 24),
                  _buildLogoutButton(context),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  //display user details
  Widget _buildUserDetails(String name, String email) {
    final initial = name
        .trim()
        .isNotEmpty ? name.trim()[0].toUpperCase() : '?';

    return Column(
      children: [
        CircleAvatar( //circle avatar using first letter
          radius: 45,
          backgroundColor: AppColors.primary,
          child: Text(
            initial,
            style: const TextStyle(fontSize: 32, color: AppColors.textOnPrimary),
          ),
        ),

        const SizedBox(height: 16),

        //display name
        Text(
          name.isEmpty ? 'Not logged in' : name,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 6),
        Text(email, style: const TextStyle(color: AppColors.secondaryText)),
        //user email
      ],
    );
  }

  //synchronisation status card
  Widget _buildSyncStatus() {
    return Card(
      elevation: 0,
      color: AppColors.progressBackground,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sync status',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            //sync code
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: null,
                icon: const Icon(Icons.sync),
                label: const Text('Sync now'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  //logout button
  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: () => _confirmLogout(context), //confirmation dialog
        icon: const Icon(Icons.logout),
        label: const Text('Log out'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.error,
          side: const BorderSide(color: AppColors.error),
        ),
      ),
    );
  }

  //logout confirmation
  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Log out'),
          content: const Text('Are you sure you want to log out?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Log out',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    await context.read<AuthProvider>().logout();

    //reset users assignment dashboard data
    if (!context.mounted) return;
    context.read<AssignmentProvider>().reset();
    context.read<DashboardProvider>().reset();

    //navigate to login
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
    );
  }

}