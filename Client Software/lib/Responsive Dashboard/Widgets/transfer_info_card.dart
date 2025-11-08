import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Model/model.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Utils/colors.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/config/responsive.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/config/size_config.dart';

class TransferInfoCard extends StatelessWidget {
  final InfoCardModel infoCardModel;
  final String title;

  const TransferInfoCard({
    super.key,
    required this.infoCardModel,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Container(
      width: Responsive.isDesktop(context)
          ? MediaQuery.of(context).size.width / 6.75
          : SizeConfig.screenWidth / 2 - 40,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            infoCardModel.icon,
            width: 50,
          ),
          SizedBox(height: SizeConfig.blockSizeVertical * 1),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: MyAppColor.secondary,
            ),
          ),
          SizedBox(height: SizeConfig.blockSizeVertical * 2),
          Text(
            infoCardModel.amount,
            style: const TextStyle(
              fontSize: 18,
              height: 1.3,
              color: Colors.black,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
