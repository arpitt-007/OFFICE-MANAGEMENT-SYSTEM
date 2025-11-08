import 'package:oms_x/db_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import 'assets/client_card.dart';
import 'login.dart';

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

  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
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
  Map<String, dynamic>? employeeData;
  String currentPage = 'Dashboard';

  final Map<String, Widget> pages = {
    'Dashboard': Dashboard(),
    'Clients': ClientsPage(),
  };

  @override
  void initState() {
    super.initState();
    _loadEmployeeData();
  }

  Future<void> _loadEmployeeData() async {
    final data =
        await EmployeeDBHelper.getEmployeeInfo(EmployeeData().employeeId);
    setState(() {
      employeeData = data;
    });
  }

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
                      children: [
                        Text(
                          employeeData?['name'] ?? 'Employee',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          employeeData?['position'] ?? 'Loading...',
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

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  _DashboardState createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  Map<String, dynamic>? employeeData;
  List<Map<String, dynamic>> tasks = [];
  int totalClients = 0;

  @override
  void initState() {
    super.initState();
    _loadEmployeeData();
    _loadTasks();
    _loadTotalClients();
  }

  Future<void> _loadEmployeeData() async {
    final data =
        await EmployeeDBHelper.getEmployeeInfo(EmployeeData().employeeId);
    setState(() {
      employeeData = data;
    });
  }

  Future<void> _loadTasks() async {
    final fetchedTasks =
        await EmployeeDBHelper.getTasksByEmployee(EmployeeData().employeeId);
    setState(() {
      tasks = fetchedTasks;
    });
    // print(fetchedTasks);
  }

  Future<void> _loadTotalClients() async {
    final total =
        await ClientDBHelper().getTotalClients(EmployeeData().employeeId);
    setState(() {
      totalClients = total;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, ${employeeData?['name'] ?? 'Employee'}!',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSummaryCard(
                  title: 'Total Clients',
                  value: '$totalClients',
                  icon: Icons.people,
                  color: Colors.green,
                ),
                _buildSummaryCard(
                  title: 'Work to be done',
                  value: '${tasks.length}',
                  icon: Icons.work,
                  color: Colors.orange,
                ),
                _buildSummaryCard(
                  title: 'Salary',
                  value:
                      'Rs.${employeeData?['salary']?.toStringAsFixed(2) ?? '0.00'}',
                  icon: Icons.attach_money,
                  color: Colors.blue,
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              '\nPending Tasks',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildRecentActivities(),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade300,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivities() {
    if (tasks.isEmpty) {
      return const Center(
        child: Text(
          'No tasks for today',
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        final isDone = task['isDone'] == 1;

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            // contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              backgroundColor: isDone ? Colors.green : Colors.orange,
              child: Icon(
                isDone ? Icons.check : Icons.pending,
                color: Colors.white,
              ),
            ),
            title: Text(
              task['taskDescription'],
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(task['taskDate'],
                    style: const TextStyle(color: Colors.grey)),
              ],
            ),
            trailing: IconButton(
              icon: Icon(
                isDone ? Icons.undo : Icons.done,
                color: isDone ? Colors.blue : Colors.green,
              ),
              onPressed: () async {
                await EmployeeDBHelper.updateTaskStatus(
                    task['taskId'], !isDone);
                _loadTasks();
              },
            ),
          ),
        );
      },
    );
  }
}

class ClientsPage extends StatefulWidget {
  const ClientsPage({super.key});

  @override
  _ClientsPageState createState() => _ClientsPageState();
}

class _ClientsPageState extends State<ClientsPage> {
  final ClientDBHelper _dbHelper = ClientDBHelper();

  Future<List<Client>> _fetchClients() async {
    final clientMaps = await _dbHelper.getClients(EmployeeData().employeeId);
    var x = clientMaps
        .map((map) => Client(
              map['clientId'] as int,
              map['name'] as String,
              map['logoUrl'] as String? ?? '',
              map['lastUpdated'] as String? ?? '',
              map['profitLoss'] as String? ?? '',
            ))
        .toList();
    // print(clientMaps);
    return x;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Client>>(
      future: _fetchClients(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No clients found.'));
        }

        final clients = snapshot.data!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[800],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16.0),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 3 / 1,
                    ),
                    itemCount: clients.length,
                    itemBuilder: (context, index) {
                      final client = clients[index];
                      return ClientCard(
                        clientId: client.id,
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class Client {
  final int id;
  final String name;
  final String logoUrl;
  final String lastUpdated;
  final String profitLoss;

  Client(this.id, this.name, this.logoUrl, this.lastUpdated, this.profitLoss);
}

class EmployeeData {
  static final EmployeeData _instance = EmployeeData._internal();
  int employeeId = 0;

  factory EmployeeData() {
    return _instance;
  }

  EmployeeData._internal();
}
