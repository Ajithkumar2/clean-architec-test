import 'package:auto_route/auto_route.dart';
import 'package:cchelper/core/dio_client.dart';
import 'package:cchelper/core/router/app_router.dart';
import 'package:cchelper/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:cchelper/features/auth/presentation/bloc/auth_event.dart';
import 'package:cchelper/features/auth/presentation/bloc/auth_state.dart';
import 'package:cchelper/features/auth/presentation/pages/login_page.dart';
import 'package:cchelper/features/weekly_meal_planner/presentation/bloc/week_menu_bloc.dart';
import 'package:cchelper/features/weekly_meal_planner/presentation/bloc/week_menu_event.dart';
import 'package:cchelper/features/weekly_meal_planner/presentation/pages/account_settings_page.dart';
import 'package:cchelper/features/weekly_meal_planner/presentation/pages/weekly_meal_planner_page.dart';
import 'package:cchelper/locator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  await configureDependencies();
  locator<DioClient>().init();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final _appRouter = AppRouter();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => locator<AuthBloc>()..add(const AuthCheckRequested()),
        ),
        BlocProvider<WeekMenuBloc>(
          create: (_) => locator<WeekMenuBloc>(),
        ),
      ],
      child: MaterialApp.router(
        title: 'CcHelper',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.teal,
        ),
        routerConfig: _appRouter.config(),
      ),
    );
  }
}

@RoutePage()
class AuthGatePage extends StatelessWidget {
  const AuthGatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Authenticated) {
          context.read<WeekMenuBloc>().add(const LoadWeekMenuEvent());
        } else if (state is Unauthenticated) {
          context.read<WeekMenuBloc>().add(const ClearWeekMenuEvent());
        }
      },
      buildWhen: (previous, current) {
        if ((previous is Unauthenticated || previous is AuthError) &&
            current is AuthLoading) {
          return false;
        }
        return true;
      },
      builder: (context, state) {
        if (state is Authenticated) {
          return const MainScreen();
        }
        if (state is Unauthenticated || state is AuthError) {
          return const LoginPage();
        }
        return const _SplashLoader();
      },
    );
  }
}

class _SplashLoader extends StatelessWidget {
  const _SplashLoader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.restaurant_menu_rounded,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    WeeklyMealPlannerPage(showAppBar: true),
    AccountSettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Weekly Meal',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Account Settings',
          ),
        ],
      ),
    );
  }
}
