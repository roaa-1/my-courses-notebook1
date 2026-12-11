import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/course_provider.dart';
import 'providers/entry_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';

void main() {
  runApp(const MyCoursesApp());
}

class MyCoursesApp extends StatelessWidget {
  const MyCoursesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CourseProvider()..load()),
        ChangeNotifierProvider(create: (_) => EntryProvider()..load()),
      ],
      child: MaterialApp(
        title: 'My Courses Notebook',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.indigo,
          useMaterial3: true,
        ),
        home: Consumer<AuthProvider>(
          builder: (context, auth, _) =>
              auth.isLoggedIn ? const MainShell() : const LoginScreen(),
        ),
      ),
    );
  }
}