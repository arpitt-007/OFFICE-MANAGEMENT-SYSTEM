import 'package:flutter/material.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Config/responsive.dart';
import 'side_drawer_menu.dart';


class AboutUsPage extends StatelessWidget {
  final String username;
  final String clientId;
  const AboutUsPage(
      {super.key, required this.username, required this.clientId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: SizedBox(
        width: 100,
        child: SideDrawerMenu(
          username: username,
          clientId: clientId,
          selectedIndex: 4,
        ),
      ),
      appBar: !Responsive.isDesktop(context)
          ? AppBar(
              elevation: 0,
              backgroundColor: Colors.white,
              leading: IconButton(
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
                icon: const Icon(Icons.menu, color: Colors.black),
              ),
            )
          : const PreferredSize(
              preferredSize: Size.zero,
              child: SizedBox(),
            ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Responsive.isDesktop(context)
                  ? Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: SideDrawerMenu(
                            username: username,
                            clientId: clientId,
                            selectedIndex: 4,
                          ),
                        ),
                        Expanded(
                          flex: 15,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(30.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildStaffSection(),
                                const SizedBox(height: 50),
                                _buildVisionSection(),
                                const SizedBox(height: 50),
                                _buildValuesSection(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(30.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildStaffSection(),
                          const SizedBox(height: 50),
                          _buildVisionSection(),
                          const SizedBox(height: 50),
                          _buildValuesSection(),
                        ],
                      ),
                    ),
            ),
            // Copyright notice at the bottom
            _buildCopyrightSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildStaffSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Meet Our Team',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0D47A1),
          ),
        ),
        const SizedBox(height: 30),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Column(
              children: [
                CircleAvatar(
                  radius: 100,
                  backgroundImage: AssetImage('assets/dashoboard/CEO.svg'),
                ),
                SizedBox(height: 15),
                Text(
                  'CEO',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 30),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(5, (index) {
            return Column(
              children: [
                const CircleAvatar(
                  radius: 70,
                  //backgroundImage: AssetImage('assets/employee.jpg'),
                ),
                const SizedBox(height: 15),
                Text(
                  'Employee ${index + 1}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }

  Widget _buildVisionSection() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Our Vision',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0D47A1),
          ),
        ),
        SizedBox(height: 15),
        Text(
          "Our vision is to create a platform that bridges the gap between technology and people, fostering a community of growth, learning, and inspiration.",
          style: TextStyle(
            fontSize: 20,
            height: 1.8,
            color: Colors.black87,
          ),
          textAlign: TextAlign.justify,
        ),
      ],
    );
  }

  Widget _buildValuesSection() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Our Values',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0D47A1),
          ),
        ),
        SizedBox(height: 15),
        Text(
          "1. We believe in the power of creativity and constantly look for new ways to make life better.\n"
          "2. Honesty matters to us. We’re committed to being transparent in everything we do.\n"
          "3. Excellence isn’t just a word—it’s a promise to give our best in every step we take.\n"
          "4. People are at the heart of what we do. Building a warm, inclusive, and supportive community is our top priority.",
          style: TextStyle(
            fontSize: 20,
            height: 1.8,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildCopyrightSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2196F3), Color(0xFF64B5F6)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: const Text(
        '© 2025 OMS Company. All Rights Reserved.',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          fontStyle: FontStyle.italic,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
