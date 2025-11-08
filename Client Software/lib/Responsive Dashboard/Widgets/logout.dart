import 'package:flutter/material.dart';
import 'package:flutter_ui_design/login.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/dashboard.dart';

class LogoutDialog {
  static void showLogoutDialog(
      BuildContext context, String username, String clientId) {
    showDialog(
      context: context,
      barrierDismissible: true, // Allows dismissing by tapping outside
      barrierColor:
          Colors.transparent, // Set to transparent to show the background
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor:
              Colors.transparent, // Make the dialog background transparent
          child: AlertDialog(
            backgroundColor: Colors.white, // Dialog background
            title: const Text('Logout'),
            content: const Text('Are you sure you want to logout?'),
            actions: <Widget>[
              TextButton(
                child: const Text('Cancel'),
                onPressed: () {
                  // Navigate back to the dashboard if "Cancel" is clicked
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MyDashboard(
                        username: username,
                        clientId: clientId,
                        selectedIndex: 0, // Pass the selectedIndex if needed
                      ),
                    ),
                    (route) => false, // Remove all previous routes
                  );
                },
              ),
              TextButton(
                child: const Text('Yes'),
                onPressed: () {
                  // Navigate to the login page if "Yes" is clicked
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => LoginPage()),
                    (route) => false, // Remove all previous routes
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
