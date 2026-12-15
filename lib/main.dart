import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:unimate_app/core/api_constants.dart';
import 'package:unimate_app/core/app_theme.dart';
import 'package:unimate_app/providers/assignment_provider.dart';
import 'package:unimate_app/providers/auth_provider.dart';
import 'package:unimate_app/providers/dashboard_provider.dart';
import 'package:unimate_app/screens/login_screen.dart';
import 'package:unimate_app/screens/main_screen.dart';
import 'package:unimate_app/providers/sync_provider.dart';

// main method
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); //initialize flutter
  final authProvider = AuthProvider();
  final isLoggedIn = await authProvider.loadCurrentUser(); //get the current user boolean value

  runApp(MyApp(isLoggedIn: isLoggedIn, authProvider:authProvider)); //start the application
}


class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  final AuthProvider authProvider;

  const MyApp({super.key, required this.isLoggedIn,  required this.authProvider,});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider( //wraps whole app
        providers: [
          ChangeNotifierProvider.value(value: authProvider), //loaded user
          ChangeNotifierProvider(create: (context) => DashboardProvider()),
          ChangeNotifierProvider(create: (context) => AssignmentProvider()),
          ChangeNotifierProvider(create: (context) => SyncProvider())
        ],
        child : MaterialApp(
          title: appName,
          theme: AppTheme.lightTheme,
          home: isLoggedIn //if user already login navigate to main screen
              ? const MainScreen()
              : const LoginScreen(),
          debugShowCheckedModeBanner: false,
        )
    );
  }
}