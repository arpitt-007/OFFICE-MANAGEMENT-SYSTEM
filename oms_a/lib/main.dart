import 'dart:ui';
import 'package:oms_a/clients_page.dart';
import 'package:oms_a/dashboard.dart';
import 'package:oms_a/employees_page.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import 'login.dart';
import 'db_helper.dart';
import 'package:intl/intl.dart';

void main() async {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  WindowOptions windowOptions = WindowOptions(
    size: Size(1200, 800),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.hidden,
  );

  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
    await windowManager.setResizable(true);
  });

  runApp(MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
        textTheme: TextTheme(
          bodyMedium: TextStyle(fontFamily: 'Roboto', color: Colors.black),
          bodySmall: TextStyle(fontFamily: 'Roboto', color: Colors.black54),
          displayLarge: TextStyle(
              fontFamily: 'Roboto', fontSize: 24, fontWeight: FontWeight.bold),
          displayMedium: TextStyle(
              fontFamily: 'Roboto', fontSize: 18, fontWeight: FontWeight.w500),
        ),
      ),
      home: LoginPage(),
    );
  }
}

class WindowWithControls extends StatefulWidget {
  const WindowWithControls({super.key});

  @override
  _WindowWithControlsState createState() => _WindowWithControlsState();
}

class _WindowWithControlsState extends State<WindowWithControls> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TitleBar(),
          StatusBar(navigatorKey: _navigatorKey),
          ActivePage(navigatorKey: _navigatorKey),
        ],
      ),
    );
  }
}

class TitleBar extends StatefulWidget {
  const TitleBar({super.key});

  @override
  _TitleBarState createState() => _TitleBarState();
}

class _TitleBarState extends State<TitleBar> {
  bool _isMaximized = false;

  @override
  void initState() {
    super.initState();
    _initializeWindowState();
  }

  void _initializeWindowState() async {
    bool isMaximized = await windowManager.isMaximized();
    setState(() {
      _isMaximized = isMaximized;
    });
  }

  void _toggleMaximizeRestore() async {
    if (_isMaximized) {
      await windowManager.unmaximize();
    } else {
      await windowManager.maximize();
    }
    setState(() {
      _isMaximized = !_isMaximized;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (_) {
        windowManager.startDragging();
      },
      child: Container(
        color: Colors.black87,
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            const Spacer(),
            const Text(
              'Office Management System',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.normal,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove, color: Colors.white),
                  onPressed: () async {
                    await windowManager.minimize();
                  },
                ),
                IconButton(
                  icon: Icon(
                    _isMaximized ? Icons.fullscreen_exit : Icons.fullscreen,
                    color: Colors.white,
                  ),
                  onPressed: _toggleMaximizeRestore,
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () async {
                    await windowManager.close();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ActivePage extends StatelessWidget {
  const ActivePage({
    super.key,
    required GlobalKey<NavigatorState> navigatorKey,
  }) : _navigatorKey = navigatorKey;

  final GlobalKey<NavigatorState> _navigatorKey;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Navigator(
        key: _navigatorKey,
        onGenerateRoute: (settings) {
          return MaterialPageRoute(
            builder: (context) => HomePage(),
          );
        },
      ),
    );
  }
}

class StatusBar extends StatelessWidget {
  const StatusBar({
    super.key,
    required GlobalKey<NavigatorState> navigatorKey,
  }) : _navigatorKey = navigatorKey;

  final GlobalKey<NavigatorState> _navigatorKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.blueGrey[700],
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: () {
              _navigatorKey.currentState?.pushAndRemoveUntil(
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      HomePage(),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                    const begin = 0.0;
                    const end = 1.0;
                    const curve = Curves.easeInOut;

                    final tween = Tween(begin: begin, end: end).chain(
                      CurveTween(curve: curve),
                    );

                    final fadeAnimation = animation.drive(tween);

                    return FadeTransition(
                      opacity: fadeAnimation,
                      child: child,
                    );
                  },
                ),
                (route) => false,
              );
            },
            child: Row(
              children: [
                Icon(
                  Icons.local_post_office,
                  color: Colors.white,
                  size: 32,
                ),
                const SizedBox(width: 8),
                Text(
                  'OMS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              TextButton(
                onPressed: () {},
                child: const Text('Contact',
                    style: TextStyle(color: Colors.white)),
              ),
              IconButton(
                onPressed: () {},
                icon: Icon(
                  Icons.settings,
                  color: Colors.white,
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: Icon(
                  Icons.person_2,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String currentPage = 'Dashboard';

  final Map<String, Widget> pages = {
    'Dashboard': Dashboard(),
    'Clients': ClientsPage(),
    'Employees': EmployeesPage(),
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 250,
          color: Colors.blueGrey[800],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.blueGrey[700],
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(12)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.white,
                      radius: 24,
                      child: Icon(Icons.person,
                          size: 32, color: Colors.blueGrey[900]),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Admin',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Online',
                          style: TextStyle(
                              color: Colors.greenAccent, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: const Text(
                  'Menu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.dashboard,
                    color: currentPage == 'Dashboard'
                        ? Colors.blue
                        : Colors.white),
                title: Text(
                  'Dashboard',
                  style: TextStyle(
                      color: currentPage == 'Dashboard'
                          ? Colors.blue
                          : Colors.white),
                ),
                onTap: () {
                  setState(() {
                    currentPage = 'Dashboard';
                  });
                },
              ),
              ListTile(
                leading: Icon(Icons.people,
                    color:
                        currentPage == 'Clients' ? Colors.blue : Colors.white),
                title: Text(
                  'Clients',
                  style: TextStyle(
                      color: currentPage == 'Clients'
                          ? Colors.blue
                          : Colors.white),
                ),
                onTap: () {
                  setState(() {
                    currentPage = 'Clients';
                  });
                },
              ),
              ListTile(
                leading: Icon(Icons.people,
                    color: currentPage == 'Employees'
                        ? Colors.blue
                        : Colors.white),
                title: Text(
                  'Employees',
                  style: TextStyle(
                      color: currentPage == 'Employees'
                          ? Colors.blue
                          : Colors.white),
                ),
                onTap: () {
                  setState(() {
                    currentPage = 'Employees';
                  });
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: pages[currentPage] ?? Center(child: Text('Page not found')),
        ),
      ],
    );
  }
}
