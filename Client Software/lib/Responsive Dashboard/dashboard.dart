import 'package:flutter/material.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Utils/colors.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Widgets/bar_chart.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Widgets/header_action_items.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Widgets/header_parts.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Widgets/payment_detail_info.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Widgets/side_drawer_menu.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Widgets/transfer_info_card.dart';
import 'Config/responsive.dart';
import 'Config/size_config.dart';
import 'Model/model.dart';

class MyDashboard extends StatelessWidget {
  final String username;
  final String clientId;
  final int selectedIndex; // Add username parameter to the dashboard
  final GlobalKey<ScaffoldState> drawerKey = GlobalKey();

  // Constructor to pass username dynamically
  MyDashboard(
      {super.key,
      required this.username,
      required this.clientId,
      required this.selectedIndex});

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 217, 227, 239),
      key: drawerKey,
      drawer: SizedBox(
        width: 100,
        child: SideDrawerMenu(
          username: username,
          clientId: clientId,
          selectedIndex: selectedIndex,
        ), // Pass username to SideDrawerMenu
      ),
      appBar: !Responsive.isDesktop(context)
          ? AppBar(
              elevation: 0,
              backgroundColor: Colors.white,
              leading: IconButton(
                onPressed: () {
                  drawerKey.currentState!.openDrawer();
                },
                icon: const Icon(Icons.menu, color: Colors.black),
              ),
              actions: const [HeaderActionItems()],
            )
          : const PreferredSize(
              preferredSize: Size.zero,
              child: SizedBox(),
            ),
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (Responsive.isDesktop(context))
              Expanded(
                flex: 1,
                child: SideDrawerMenu(
                  username: username,
                  clientId: clientId,
                  selectedIndex: 0,
                ), // Pass username to SideDrawerMenu here for desktop layout
              ),
            Expanded(
              flex: 12,
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    vertical: 30,
                    horizontal: 15,
                  ),
                  child: FutureBuilder<List<InfoCardModel>>(
                    future:
                        fetchInfoCardData(clientId), // Fetch data for the user
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      } else if (snapshot.hasData) {
                        final infoCards = snapshot.data!;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const HeaderParts(),
                            SizedBox(height: SizeConfig.blockSizeVertical * 4),
                            SizedBox(
                              width: SizeConfig.screenWidth,
                              child: Wrap(
                                spacing: 20,
                                runSpacing: 20,
                                alignment: WrapAlignment.spaceBetween,
                                children: infoCards.map((info) {
                                  return TransferInfoCard(
                                    infoCardModel: info,
                                    title: info.title,
                                  );
                                }).toList(),
                              ),
                            ),
                            SizedBox(height: SizeConfig.blockSizeVertical * 4),
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Text(
                                    //   "Balance",
                                    //   style: TextStyle(
                                    //     fontSize: 16,
                                    //     color: Color.fromARGB(255, 23, 24, 27),
                                    //   ),
                                    // ),
                                    // Text(
                                    //   ' Rs.1100', // You can adjust this balance based on the user data if needed.
                                    //   style: TextStyle(
                                    //     fontSize: 30,
                                    //     color: MyAppColor.primary,
                                    //     fontWeight: FontWeight.w800,
                                    //   ),
                                    // ),
                                  ],
                                ),
                                // Text(
                                //   'Past 30 DAYS',
                                //   style: TextStyle(
                                //     fontSize: 16,
                                //     color: MyAppColor.secondary,
                                //   ),
                                // ),
                              ],
                            ),
                            const SizedBox(
                              height: 600,
                              child: LineChartApp(),
                            ),
                            //const ShowHistory(),
                            if (!Responsive.isDesktop(context))
                              PaymentDetailInfo(
                                username: username,
                                clientId: clientId,
                              ), // Pass username to PaymentDetailInfo
                          ],
                        );
                      } else {
                        return const Center(child: Text('No data available'));
                      }
                    },
                  ),
                ),
              ),
            ),
            if (Responsive.isDesktop(context))
              Expanded(
                flex: 4,
                child: SafeArea(
                  child: Container(
                    decoration:
                        const BoxDecoration(color: MyAppColor.secondaryBg),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          vertical: 30, horizontal: 30),
                      child: Column(
                        children: [
                          const HeaderActionItems(),
                          PaymentDetailInfo(
                            username: username,
                            clientId: clientId,
                          ), // Pass username to PaymentDetailInfo
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
