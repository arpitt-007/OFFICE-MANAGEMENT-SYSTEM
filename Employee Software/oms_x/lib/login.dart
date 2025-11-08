import 'package:flutter/material.dart';
import 'main.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginPage extends StatelessWidget {
  LoginPage({super.key});

  final TextEditingController userName = TextEditingController();
  final TextEditingController password = TextEditingController();

  Future<int?> authenticate(String username, String password) async {
    try {
      String dbPath = join(await getDatabasesPath(), 'login.db');
      print('DB Path: $dbPath');
      Database db = await openDatabase(dbPath);

      List<Map<String, dynamic>> result = await db.query(
        'details',
        where: 'username = ? AND password = ?',
        whereArgs: [username, password],
      );

      await db.close();
      if (result.isNotEmpty) {
        return result[0]['employeeId'] as int;
      } else {
        return null;
      }
    } catch (e) {
      print('Error during authentication: $e');
      return null;
    }
  }

  void _login(BuildContext context) async {
    String username = userName.text.trim();
    String pass = password.text.trim();

    if (username.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter both username and password')),
      );
      return;
    }

    int? employeeId = await authenticate(username, pass);

    if (employeeId != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login Successful'),
          backgroundColor: Colors.green,
        ),
      );
      EmployeeData().employeeId = employeeId;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => WindowWithControls()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Username or Password Incorrect'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Scaffold(
      body: Column(
        children: [
          TitleBar(),
          Spacer(),
          SafeArea(
            child: Center(
              child: Container(
                width: 400,
                height: 500,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Login", style: theme.textTheme.headlineMedium),
                    SizedBox(height: 20),
                    SizedBox(
                      width: 250,
                      child: ExcludeSemantics(
                        child: TextField(
                          controller: userName,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: "Username",
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    SizedBox(
                      width: 250,
                      child: ExcludeSemantics(
                        child: TextField(
                          obscureText: true,
                          controller: password,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: 'Password',
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    SizedBox(
                      width: 250,
                      height: 40,
                      child: ElevatedButton(
                        onPressed: () => _login(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: theme.colorScheme.onPrimary,
                        ),
                        child: Text("Login", style: TextStyle(fontSize: 20)),
                      ),
                    ),
                    SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        InkWell(
                          child: Text('Contact Us'),
                          onTap: () =>
                              _launchURL('https://example.com/contact'),
                        ),
                        Text(' | ',
                            style: TextStyle(color: Colors.grey, fontSize: 16)),
                        InkWell(
                          child: Text('Legal Info'),
                          onTap: () => _launchURL('https://example.com/legal'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Spacer()
        ],
      ),
    );
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }
}
