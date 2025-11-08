import 'package:flutter/material.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/dashboard.dart';
//import 'package:input/main.dart';
import 'package:sqflite/sqflite.dart';
// ignore: depend_on_referenced_packages
import 'package:path/path.dart';
import 'package:url_launcher/url_launcher.dart';
// import 'logout.dart';

class LoginPage extends StatelessWidget {
  LoginPage({super.key});

  final TextEditingController userName = TextEditingController();
  final TextEditingController password = TextEditingController();

  Future<Map<String, dynamic>?> authenticate(
      String username, String password) async {
    // Database path
    String dbPath = join(await getDatabasesPath(), 'login.db');
    Database db = await openDatabase(dbPath);

    // Query the database to check for username and password match
    List<Map<String, dynamic>> result = await db.query(
      'login',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    await db.close();
    return result.isNotEmpty
        ? result.first
        : null; // Returns the first match or null
  }

  void _login(BuildContext context) async {
    String username = userName.text.trim();
    String pass = password.text.trim();

    if (username.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter both username and password'),
          backgroundColor: Color.fromARGB(255, 255, 0, 0),
        ),
      );
      return;
    }

    Map<String, dynamic>? user = await authenticate(username, pass);

    if (user != null) {
      int selectedIndex = 0;
      String clientId = user['clientId']
          .toString(); // Assuming clientId exists in the database
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login Successful'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MyDashboard(
              username: username,
              clientId: clientId,
              selectedIndex: selectedIndex),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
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
      body: SafeArea(
        child: Center(
          child: Container(
            width: 400,
            height: 500,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(15),
              boxShadow: const [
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
                Text("Login", style: theme.textTheme.titleLarge),
                const SizedBox(height: 20),
                SizedBox(
                  width: 250,
                  child: ExcludeSemantics(
                    child: TextField(
                      controller: userName,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: "Username",
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: 250,
                  child: ExcludeSemantics(
                    child: TextField(
                      obscureText: true,
                      controller: password,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Password',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: 250,
                  height: 40,
                  child: ElevatedButton(
                    onPressed: () => _login(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                    ),
                    child: const Text("Login", style: TextStyle(fontSize: 20)),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      child: const Text('Contact Us'),
                      onTap: () =>
                          launchUrl(Uri.parse('https://example.com/contact')),
                    ),
                    const Text(' | ',
                        style: TextStyle(color: Colors.grey, fontSize: 16)),
                    InkWell(
                      child: const Text('Legal Info'),
                      onTap: () =>
                          launchUrl(Uri.parse('https://example.com/legal')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: const Center(child: Text('Welcome to the Home Page!')),
    );
  }
}
