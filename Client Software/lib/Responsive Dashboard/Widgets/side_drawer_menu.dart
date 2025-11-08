import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Widgets/about_us.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Widgets/logout.dart';
import '../Model/model.dart';
import '../Utils/colors.dart';
import 'myreport.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/dashboard.dart';
import 'help.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Widgets/news.dart';

// import 'logout.dart';
class SideDrawerMenu extends StatelessWidget {
  final String username;
  final String clientId;
  final int selectedIndex;

  const SideDrawerMenu({
    super.key,
    required this.username,
    required this.clientId,
    required this.selectedIndex,
  });

  void _navigateWithFade(BuildContext context, Widget page, int index) {
    Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
    ));

    // Update selected index using the parent widget
    // This is done by having selectedIndex passed from the parent (main screen)
  }

  @override
  Widget build(BuildContext context) {
    final String username = this.username;
    final String clientId = this.clientId;

    // Limit the menu icons to 5
    final List<String> limitedMenuIcons =
        menuIcons.length > 6 ? menuIcons.sublist(0, 6) : menuIcons;

    return Drawer(
      elevation: 0,
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(color: MyAppColor.secondaryBg),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Container(
                height: 100,
                alignment: Alignment.topCenter,
                width: double.infinity,
                padding: const EdgeInsets.only(top: 20),
                child: SizedBox(
                  width: 35,
                  height: 20,
                  child: SvgPicture.asset('assets/dashoboard/three_color.svg'),
                ),
              ),
              ...List.generate(limitedMenuIcons.length, (index) {
                return GestureDetector(
                  onTap: () {
                    // Close the drawer before navigating
                    Navigator.pop(context);
                    // Navigate to the corresponding page
                    switch (index) {
                      case 0:
                        _navigateWithFade(
                          context,
                          MyDashboard(
                            username: username,
                            clientId: clientId,
                            selectedIndex: selectedIndex,
                          ),
                          index,
                        );
                        break;
                      case 1:
                        _navigateWithFade(
                          context,
                          ReportPage(
                            username: username,
                            clientId: clientId,
                          ),
                          index,
                        );
                        break;
                      case 2:
                        _navigateWithFade(
                          context,
                          const HelpScreen(),
                          index,
                        );
                        break;
                      case 3:
                        _navigateWithFade(
                          context,
                          NewsPage(),
                          index,
                        );
                        break;
                      case 4:
                        _navigateWithFade(
                          context,
                          AboutUsPage(
                            username: username,
                            clientId: clientId,
                          ),
                          index,
                        );
                        break;
                      case 5:
                        // Show the LogoutDialog as a popup
                        LogoutDialog.showLogoutDialog(
                            context, username, clientId);
                        break;
                      default:
                        throw UnimplementedError('No widget for $index');
                    }
                  },
                  child: Container(
                    color: Colors.transparent,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20.0),
                          child: SvgPicture.asset(
                            limitedMenuIcons[index],
                            color: selectedIndex == index
                                ? Colors.black
                                : MyAppColor.iconGray,
                            fit: BoxFit.cover,
                            height: 30,
                            width: 30,
                          ),
                        ),
                        Container(
                          height: 40,
                          width: 3,
                          decoration: BoxDecoration(
                            color: selectedIndex == index
                                ? Colors.black
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        )
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
