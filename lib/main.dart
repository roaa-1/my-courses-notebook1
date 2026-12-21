import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'providers/auth_provider.dart';
import 'providers/course_provider.dart';
import 'providers/entry_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://rbvbpkwzmoatlqflgtsk.supabase.co',
    publishableKey: 'sb_publishable_sFZQ0nG3d_0uz1vQvQOJKA_yhrSPNRG',
  );

  runApp(const MyCoursesApp());
}

class MyCoursesApp extends StatelessWidget {
  const MyCoursesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CourseProvider()),
        ChangeNotifierProvider(create: (_) => EntryProvider()),
      ],
      child: MaterialApp(
        title: 'My Courses Notebook',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.indigo,
          useMaterial3: true,
        ),
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  String? _loadedUserId;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isLoggedIn) {
      final uid = auth.userId;
      if (uid != null && _loadedUserId != uid) {
        _loadedUserId = uid;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          context.read<CourseProvider>().load();
          context.read<EntryProvider>().load();
        });
      }
      return const MainShell();
    } else {
      _loadedUserId = null;
      return const LoginScreen();
    }
  }
}