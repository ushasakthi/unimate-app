import 'package:material_ui/material_ui.dart';
import 'package:unimate_app/core/api_constants.dart';
import 'package:unimate_app/core/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      theme: AppTheme.lightTheme,
      home: Scaffold(),
      debugShowCheckedModeBanner: false,
    );
  }
}