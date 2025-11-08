import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:oms_a/db_helper.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  _DashboardState createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int actualTotalClients = 0;
  int actualTotalWorksAssigned = 0;
  int actualTotalWorkCompleted = 0;

  @override
  void initState() {
    super.initState();
    _loadActualTotalClients();
    _loadActualTotalWorksAssigned();
    _loadActualTotalWorksDone();
  }

  Future<void> _loadActualTotalClients() async {
    final clients = await ClientDBHelper.fetchClients();
    setState(() {
      actualTotalClients = clients.length;
    });
  }

  Future<void> _loadActualTotalWorksAssigned() async {
    final totalTasks = await EmployeeDBHelper.totalTasks();
    setState(() {
      actualTotalWorksAssigned = totalTasks;
    });
  }

  Future<void> _loadActualTotalWorksDone() async {
    final totalTasks = await EmployeeDBHelper.completedTasks();
    setState(() {
      actualTotalWorkCompleted = totalTasks;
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
            const Text(
              'Admin Dashboard',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSummaryCard(
                  title: 'Total Clients',
                  value: '$actualTotalClients',
                  icon: Icons.people_alt,
                  color: Colors.blue,
                ),
                _buildSummaryCard(
                  title: 'Total Tasks Assigned',
                  value: '$actualTotalWorksAssigned',
                  icon: Icons.assignment,
                  color: Colors.orange,
                ),
                _buildSummaryCard(
                  title: 'Total Tasks Completed',
                  value: '$actualTotalWorkCompleted',
                  icon: Icons.check_circle,
                  color: Colors.green,
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'News & Updates',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildNewsSection(),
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

  Widget _buildNewsSection() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Release 1.0.0',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'The first version of Office Management System has been released. Please expect bugs and report them to us via E-Mail.',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
