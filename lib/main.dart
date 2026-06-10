import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'screens/home_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/search_results_screen.dart';
import 'screens/planner_screen.dart';
import 'screens/seat_selection_screen.dart';
import 'screens/create_plan_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/ar_screen.dart';
import 'firebase_options.dart';

// Global notifier for theme management
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(const TravelPlannerBootstrap());
}

class TravelPlannerBootstrap extends StatefulWidget {
  const TravelPlannerBootstrap({super.key});

  @override
  State<TravelPlannerBootstrap> createState() => _TravelPlannerBootstrapState();
}

class _TravelPlannerBootstrapState extends State<TravelPlannerBootstrap> {
  late final Future<FirebaseApp> _firebaseInitFuture;

  Future<FirebaseApp> _initFirebase() async {
    return await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  @override
  void initState() {
    super.initState();
    _firebaseInitFuture = _initFirebase();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FirebaseApp>(
      future: _firebaseInitFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        if (snapshot.hasError) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(
                    'Firebase initialization failed:\n${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          );
        }

        return const TravelPlannerApp();
      },
    );
  }
}

class TravelPlannerApp extends StatelessWidget {
  const TravelPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, child) {
        return MaterialApp(
          title: 'AI Travel Planner',
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF00E5FF),
              primary: const Color(0xFF00E5FF),
              secondary: const Color(0xFFFF007F),
              tertiary: const Color(0xFFFFEA00),
            ),
            fontFamily: 'Roboto',
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF121212),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF00E5FF),
              brightness: Brightness.dark,
              primary: const Color(0xFF00E5FF),
              secondary: const Color(0xFFFF007F),
              tertiary: const Color(0xFFFFEA00),
              surface: const Color(0xFF1E1E1E),
            ),
            fontFamily: 'Roboto',
          ),
          initialRoute: FirebaseAuth.instance.currentUser == null ? '/login' : '/',
          routes: {
            '/login': (context) => const LoginScreen(),
            '/signup': (context) => const SignupScreen(),
            '/': (context) => const HomeScreen(),
            '/chat': (context) => const ChatScreen(),
            '/profile': (context) => const ProfileScreen(),
            '/planner': (context) => const PlannerScreen(),
            '/create-plan': (context) => const CreatePlanScreen(),
            '/ar': (context) => const ArScreen(),
          },
          onGenerateRoute: (settings) {
            if (settings.name == '/search') {
              final destination = settings.arguments as String;
              return MaterialPageRoute(
                builder: (context) => SearchResultsScreen(destination: destination),
              );
            }
            if (settings.name == '/seats') {
              final flightTitle = settings.arguments as String;
              return MaterialPageRoute(
                builder: (context) => SeatSelectionScreen(flightTitle: flightTitle),
              );
            }
            return null;
          },
        );
      },
    );
  }
}
