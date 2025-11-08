import 'package:flutter/material.dart';
//import 'package:flutter_ui_design/Responsive%20Dashboard/Config/responsive.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Utils/colors.dart';

class HeaderParts extends StatelessWidget {
  const HeaderParts({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "OFFICE MANAGEMENT SYSTEM",
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  height: 1.3,
                  color: MyAppColor.primary,
                ),
              ),
              Text(
                "PAYMENT UPDATES",
                style: TextStyle(
                  fontSize: 16,
                  height: 1.3,
                  color: MyAppColor.secondary,
                ),
              ),
            ],
          ),
        ),
        Spacer(flex: 1),
      ],
    );
  }
}
