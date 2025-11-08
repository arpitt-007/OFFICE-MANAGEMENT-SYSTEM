import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oms_a/db_helper.dart';

class EmployeesPage extends StatefulWidget {
  const EmployeesPage({super.key});

  @override
  State<EmployeesPage> createState() => _EmployeesPageState();
}

class _EmployeesPageState extends State<EmployeesPage> {
  List<Map<String, dynamic>> employees = [];
  List<Map<String, dynamic>> filteredEmployees = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchEmployees();
  }

  Future<void> _fetchEmployees() async {
    final data = await EmployeeDBHelper.fetchEmployees();
    setState(() {
      employees = data;
      filteredEmployees = data;
    });
  }

  void _showAddEmployeeDialog() {
    final nameController = TextEditingController();
    final positionController = TextEditingController();
    final salaryController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Employee'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: positionController,
                decoration: const InputDecoration(labelText: 'Position'),
              ),
              TextField(
                controller: salaryController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Salary'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                EmployeeDBHelper.addEmployee(
                  nameController.text,
                  positionController.text,
                  double.tryParse(salaryController.text) ?? 0.0,
                );
                _fetchEmployees();
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _showEditEmployeeDialog(Map<String, dynamic> employee) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EmployeeDetailPage(
          employeeId: employee['employeeId'],
          employeeName: employee['name'],
          employeePosition: employee['position'],
          employeeSalary: employee['salary'],
        ),
      ),
    );
  }

  void _deleteEmployee(int employeeId) {
    EmployeeDBHelper.deleteEmployee(employeeId);
    _fetchEmployees();
  }

  void _searchEmployees(String query) {
    final filtered = employees.where((employee) {
      final name = employee['name'].toLowerCase();
      final searchQuery = query.toLowerCase();
      return name.contains(searchQuery);
    }).toList();

    setState(() {
      filteredEmployees = filtered;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.blueGrey[800],
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Employees',
                style: TextStyle(
                    fontSize: 24,
                    color: Colors.white,
                    fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: _showAddEmployeeDialog,
                icon: const Icon(Icons.add, color: Colors.white),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: searchController,
            onChanged: _searchEmployees,
            decoration: const InputDecoration(
              labelText: 'Search Employees',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: filteredEmployees.length,
            itemBuilder: (context, index) {
              final employee = filteredEmployees[index];
              return Card(
                margin: EdgeInsets.fromLTRB(16, 4, 16, 4),
                color: Colors.blueGrey[50],
                child: ListTile(
                  leading: Icon(Icons.person_2),
                  title: Text(employee['name']),
                  subtitle: Text(
                      'Position: ${employee['position']}\nSalary: \$${employee['salary']}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showEditEmployeeDialog(employee),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () =>
                            _deleteEmployee(employee['employeeId']),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class EmployeeDetailPage extends StatefulWidget {
  final int employeeId;
  final String employeeName;
  final String employeePosition;
  final double employeeSalary;

  const EmployeeDetailPage({
    super.key,
    required this.employeeId,
    required this.employeeName,
    required this.employeePosition,
    required this.employeeSalary,
  });

  @override
  State<EmployeeDetailPage> createState() => _EmployeeDetailPageState();
}

class _EmployeeDetailPageState extends State<EmployeeDetailPage> {
  List<Map<String, dynamic>> tasks = [];
  final nameController = TextEditingController();
  final positionController = TextEditingController();
  final salaryController = TextEditingController();
  final taskController = TextEditingController();
  final taskDateController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    nameController.text = widget.employeeName;
    positionController.text = widget.employeePosition;
    salaryController.text = widget.employeeSalary.toString();
    _fetchLoginDetails();
  }

  Future<void> _fetchLoginDetails() async {
    final loginDetails =
        await EmployeeLoginHandler.fetchLoginDetails(widget.employeeId);
    if (loginDetails != null) {
      usernameController.text = loginDetails['username'] ?? '';
      passwordController.text = loginDetails['password'] ?? '';
    }
  }

  void _updateLoginDetails() async {
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill both username and password')),
      );
      return;
    }

    await EmployeeLoginHandler.upsertLoginDetails(
      widget.employeeId,
      usernameController.text,
      passwordController.text,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Login details updated successfully')),
    );
  }

  Future<void> _fetchTasks() async {
    final data = await EmployeeDBHelper.fetchTasks(widget.employeeId);
    setState(() {
      tasks = data;
    });
  }

  void _updateEmployeeInfo() async {
    if (nameController.text.isEmpty ||
        positionController.text.isEmpty ||
        salaryController.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Please fill all the fields')));
      return;
    }
    await EmployeeDBHelper.modifyEmployee(
      widget.employeeId,
      nameController.text,
      positionController.text,
      double.tryParse(salaryController.text) ?? 0.0,
    );
    Navigator.pop(context);
  }

  void _deleteTask(int taskId) async {
    await EmployeeDBHelper.deleteTask(taskId);
    _fetchTasks();
  }

  void _openAddTaskDialog(BuildContext context) {
    final taskController = TextEditingController();
    final taskDateController = TextEditingController();

    final DateFormat dateFormat = DateFormat('yyyy-MM-dd');

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Add Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: taskController,
                decoration:
                    const InputDecoration(labelText: 'Task Description'),
              ),
              TextField(
                controller: taskDateController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Task Date (YYYY-MM-DD)',
                  hintText: 'Select Date',
                  suffixIcon: IconButton(
                    icon: Icon(Icons.calendar_today),
                    onPressed: () async {
                      DateTime? pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2101),
                      );

                      if (pickedDate != null) {
                        String formattedDate = dateFormat.format(pickedDate);
                        taskDateController.text = formattedDate;
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (taskController.text.isNotEmpty &&
                    taskDateController.text.isNotEmpty) {
                  EmployeeDBHelper.addTask(
                    widget.employeeId,
                    taskController.text,
                    taskDateController.text,
                  );

                  taskController.clear();
                  taskDateController.clear();
                  _fetchTasks();

                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(
                            'Please fill both task description and date.')),
                  );
                }
              },
              child: const Text('Add Task'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Employee Details - ${widget.employeeName}'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: positionController,
                decoration: const InputDecoration(labelText: 'Position'),
              ),
              TextField(
                controller: salaryController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Salary'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: ElevatedButton(
                  onPressed: _updateEmployeeInfo,
                  child: const Text('Save Employee Info'),
                ),
              ),
              const Text('Login Details',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              TextField(
                controller: usernameController,
                decoration: const InputDecoration(labelText: 'Username'),
              ),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: ElevatedButton(
                  onPressed: _updateLoginDetails,
                  child: const Text('Save Credentials'),
                ),
              ),
              const Text('Tasks',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              FutureBuilder(
                future: EmployeeDBHelper.fetchTasks(widget.employeeId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  } else if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  } else {
                    final tasks = snapshot.data as List<Map<String, dynamic>>;
                    return ListView.builder(
                      shrinkWrap: true,
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        final task = tasks[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          child: ListTile(
                            title: Text(task['taskDescription']),
                            subtitle: Text('Date: ${task['taskDate']}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () => _deleteTask(task['taskId']),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  }
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: ElevatedButton(
                  onPressed: () {
                    _openAddTaskDialog(context);
                  },
                  child: const Text('Add Task'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
