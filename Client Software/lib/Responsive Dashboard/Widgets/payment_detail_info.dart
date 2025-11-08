import 'package:flutter/material.dart';
import 'package:flutter_ui_design/Responsive Dashboard/Config/size_config.dart';
import 'package:flutter_ui_design/Responsive Dashboard/Utils/colors.dart';
import 'user_db.dart';

class PaymentDetailInfo extends StatefulWidget {
  final String username;
  final String clientId;

  const PaymentDetailInfo(
      {super.key, required this.username, required this.clientId});

  @override
  _PaymentDetailInfoState createState() => _PaymentDetailInfoState();
}

class _PaymentDetailInfoState extends State<PaymentDetailInfo> {
  Map<String, dynamic>? userData;
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    fetchLatestUserData();
  }

  /// Fetch the latest user data based on the timestamp.
  void fetchLatestUserData() async {
    try {
      // Fetch the latest data for the clientId
      final data = await DBHelper.instance.fetchLatestUserData(widget.clientId);
      if (data != null) {
        setState(() {
          userData = data;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'No data found for the user.';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load data: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage.isNotEmpty) {
      return Center(
        child: Text(
          errorMessage,
          style: const TextStyle(fontSize: 16, color: Colors.red),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: SizeConfig.blockSizeVertical * 10,
        ),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.grey[400]!,
                blurRadius: 15,
                offset: const Offset(10, 15),
              )
            ],
          ),
          child: Image.asset("assets/dashoboard/card.png"),
        ),
        SizedBox(
          height: SizeConfig.blockSizeVertical * 6,
        ),
        const Text(
          "Financial Summary",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: MyAppColor.primary,
          ),
        ),
        SizedBox(height: SizeConfig.blockSizeVertical * 3),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Monthly Overview",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: SizeConfig.blockSizeVertical * 3),
              buildInsightRow("Total Income", "Rs. ${userData!['income']}",
                  MyAppColor.primary),
              buildInsightRow("Total Expenses",
                  "Rs. ${userData!['expenditure']}", MyAppColor.primary),
              buildInsightRow(
                  "VAT Amount", "Rs. ${userData!['vat']}", Colors.green),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          "User Manual",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        Card(
          elevation: 5,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: const Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "This section provides a brief user manual to help you navigate the financial summary dashboard. ",
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 10),
                Text(
                  "1. Review the Monthly Overview for a quick glance at your income, expenses, and VAT.",
                  style: TextStyle(fontSize: 14),
                ),
                SizedBox(height: 5),
                Text(
                  "2. Use the detailed charts and summaries to analyze financial trends.",
                  style: TextStyle(fontSize: 14),
                ),
                SizedBox(height: 5),
                Text(
                  "3. Contact support for further assistance if needed.",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget buildInsightRow(String title, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 14, color: MyAppColor.secondary),
          ),
          Text(
            value,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}
