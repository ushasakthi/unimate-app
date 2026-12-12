import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:unimate_app/core/api_constants.dart';
import 'package:unimate_app/core/app_theme.dart';
import 'package:unimate_app/providers/auth_provider.dart';
import 'package:unimate_app/screens/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider( //wraps whole app
        providers: [
          ChangeNotifierProvider(create: (context) => AuthProvider())
        ],
        child : MaterialApp(
          title: appName,
          theme: AppTheme.lightTheme,
          home: const LoginScreen(),
          debugShowCheckedModeBanner: false,
        )
    );
  }
}