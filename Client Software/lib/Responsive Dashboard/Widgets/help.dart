import 'package:flutter/material.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Widgets/side_drawer_menu.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Config/responsive.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const SizedBox(
        width: 100,
        child: SideDrawerMenu(
          username: 'user1',
          clientId: '1',
          selectedIndex: 2,
        ),
      ),
      appBar: !Responsive.isDesktop(context)
          ? AppBar(
              title: const Text('Help & Support'),
              backgroundColor: const Color(0xFF4A90E2),
              elevation: 5,
              leading: IconButton(
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
                icon: const Icon(Icons.menu, color: Colors.white),
              ),
            )
          : const PreferredSize(
              preferredSize: Size.zero,
              child: SizedBox(),
            ),
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade50, Colors.blue.shade100],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (Responsive.isDesktop(context))
              const Expanded(
                flex: 1,
                child: SideDrawerMenu(
                  username: 'user1',
                  clientId: '1',
                  selectedIndex: 2,
                ),
              ),
            Expanded(
              flex: 15,
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Section
                    _buildHeader(),
                    const SizedBox(height: 20),

                    // Contact Information
                    _buildContactInfo(),
                    const SizedBox(height: 30),

                    // Frequently Asked Questions (FAQ) Section
                    _buildFAQSection(),
                    const SizedBox(height: 30),

                    // Footer Section
                    _buildFooterMessage(),
                  ],
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purpleAccent.shade200, Colors.blueAccent.shade400],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.shade100,
            blurRadius: 8,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome to Help & Support',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'We are here to assist you. Explore FAQs or contact us for further help.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Contact Support',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4A90E2),
          ),
        ),
        const SizedBox(height: 20),
        _ContactCard(
          icon: Icons.email,
          title: 'Email Support',
          subtitle: 'oms@gmail.com',
          color: Colors.orangeAccent,
        ),
        _ContactCard(
          icon: Icons.phone,
          title: 'Call Support',
          subtitle: '+976483*****',
          color: Colors.greenAccent,
        ),
      ],
    );
  }

  Widget _ContactCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Card(
      elevation: 8,
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 32),
        ),
        title: Text(
          title,
          style: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Colors.black54),
        ),
      ),
    );
  }

  Widget _buildFAQSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Frequently Asked Questions (FAQs)',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4A90E2),
          ),
        ),
        const SizedBox(height: 20),
        _buildFAQItem(
          'How can I reset my password?',
          'To reset your password, contact customer support.',
        ),
        _buildFAQItem(
          'Where can I update my profile information?',
          'You can update your profile information by contacting our employee.',
        ),
        _buildFAQItem(
          'How can I deactivate my account?',
          'To deactivate your account, please contact our support team through email or phone.',
        ),
        _buildFAQItem(
          'What should I do if I encounter a bug?',
          'If you encounter a bug, please report it via e-mail, providing as much detail as possible.',
        ),
        _buildFAQItem(
          'Is my data secure?',
          'Yes, your data is secured with end-to-end encryption and complies with industry standards for data protection.',
        ),
      ],
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 6,
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          title: Text(
            question,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.blue.shade800,
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                answer,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooterMessage() {
    return const Center(
      child: Text(
        'For more assistance, feel free to reach out to us via email or phone.',
        style: TextStyle(
          fontSize: 16,
          color: Colors.black54,
          height: 1.5,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
