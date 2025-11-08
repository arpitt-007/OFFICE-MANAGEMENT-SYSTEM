import 'package:flutter/material.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Widgets/bar_chart.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Widgets/header_parts.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Widgets/report_db.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Widgets/side_drawer_menu.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Config/responsive.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Config/size_config.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Utils/colors.dart';

class ReportPage extends StatefulWidget {
  final String username;
  final String clientId;

  const ReportPage({super.key, required this.username, required this.clientId});

  @override
  _ReportPageState createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  Map<String, dynamic>? balanceSheetData;

  @override
  void initState() {
    super.initState();
    _fetchBalanceSheetData();
  }

  Future<void> _fetchBalanceSheetData() async {
    final data = await DBrpHelper.instance.getBalanceSheet(widget.clientId);
    setState(() {
      balanceSheetData = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return Scaffold(
      backgroundColor: MyAppColor.backgroundColor,
      drawer: SizedBox(
        width: 100,
        child: SideDrawerMenu(
          username: widget.username,
          clientId: widget.clientId,
          selectedIndex: 1,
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
                icon:
                    const Icon(Icons.menu, color: Color.fromARGB(255, 0, 0, 0)),
              ),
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
                  username: widget.username,
                  clientId: widget.clientId,
                  selectedIndex: 1,
                ),
              ),
            Expanded(
              flex: 10,
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const HeaderParts(),
                    SizedBox(height: SizeConfig.blockSizeVertical * 4),
                    const Text(
                      'Report Summary',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: MyAppColor.primary,
                        height: 1.3,
                      ),
                    ),
                    // SizedBox(height: SizeConfig.blockSizeVertical * 3),
                    // const Text(
                    //   'Income vs Expense Trend',
                    //   style: TextStyle(
                    //     fontSize: 25,
                    //     fontWeight: FontWeight.w600,
                    //     color: MyAppColor.primary,
                    //   ),
                    // ),
                    SizedBox(height: SizeConfig.blockSizeVertical * 3),
                    const SizedBox(
                      height: 350,
                      child: LineChartApp(),
                    ),
                    SizedBox(height: SizeConfig.blockSizeVertical * 5),
                    const Text(
                      'Financial Insights',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: MyAppColor.primary,
                      ),
                    ),
                    SizedBox(height: SizeConfig.blockSizeVertical * 3),
                    if (balanceSheetData != null) ...[
                      _buildInsightRow(
                          'Profit Margin',
                          '${balanceSheetData!['profit_margin']}%',
                          Colors.green.shade50),
                      _buildInsightRow(
                          'Operating Costs',
                          'Rs.${balanceSheetData!['operating_costs']}',
                          Colors.blue.shade50),
                      _buildInsightRow(
                          'Non Operating Costs',
                          'Rs.${balanceSheetData!['non_operating_costs']}',
                          Colors.red.shade50),
                      _buildInsightRow(
                          'Revenue Growth',
                          'Rs.${balanceSheetData!['revenue_growth']}',
                          Colors.purple.shade50),
                      _buildInsightRow(
                          'Borrowings',
                          'Rs.${balanceSheetData!['borrowings']}',
                          Colors.green.shade50),
                      _buildInsightRow(
                          'Customer Retention',
                          '${balanceSheetData!['customer_retention']}%',
                          Colors.orange.shade50),
                      _buildInsightRow(
                          'Budget',
                          'Rs.${balanceSheetData!['budget']}',
                          Colors.red.shade50),
                    ],
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Company Balance Sheet',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: MyAppColor.primary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Assets',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: MyAppColor.primary,
                      ),
                    ),
                    if (balanceSheetData != null) ...[
                      _buildColoredBalanceSheetRow(
                          'Property, Plant & Equipment',
                          'Rs.${balanceSheetData!['property_plant_equipment'].toStringAsFixed(2)}',
                          backgroundColor: Colors.lightBlue.shade50),
                      _buildColoredBalanceSheetRow('Intangible Assets',
                          'Rs.${balanceSheetData!['intangible_assets'].toStringAsFixed(2)}'),
                      _buildColoredBalanceSheetRow('Biological Assets',
                          'Rs.${balanceSheetData!['biological_assets'].toStringAsFixed(2)}',
                          backgroundColor: Colors.lightBlue.shade50),
                      _buildColoredBalanceSheetRow('Investment Property',
                          'Rs.${balanceSheetData!['investment_property'].toStringAsFixed(2)}'),
                      _buildColoredBalanceSheetRow('Investments in Associates',
                          'Rs.${balanceSheetData!['investments_in_associates'].toStringAsFixed(2)}',
                          backgroundColor: Colors.lightBlue.shade50),
                      _buildColoredBalanceSheetRow('Other Investments',
                          'Rs.${balanceSheetData!['other_investments'].toStringAsFixed(2)}'),
                      _buildColoredBalanceSheetRow('Deferred Tax Assets',
                          'Rs.${balanceSheetData!['deferred_tax_assets'].toStringAsFixed(2)}',
                          backgroundColor: Colors.lightBlue.shade50),
                      _buildColoredBalanceSheetRow('Other Receivables',
                          'Rs.${balanceSheetData!['other_receivables'].toStringAsFixed(2)}'),
                      _buildColoredBalanceSheetRow('Fixed Assets',
                          'Rs.${balanceSheetData!['fixed_assets'].toStringAsFixed(2)}',
                          backgroundColor: Colors.lightBlue.shade50),
                      _buildColoredBalanceSheetRow('Current Assets',
                          'Rs.${balanceSheetData!['current_assets'].toStringAsFixed(2)}'),
                      _buildColoredBalanceSheetRow('Debtors',
                          'Rs.${balanceSheetData!['debtors'].toStringAsFixed(2)}',
                          backgroundColor: Colors.lightBlue.shade50),
                      _buildColoredBalanceSheetRow('Other Assets',
                          'Rs.${balanceSheetData!['other_assets'].toStringAsFixed(2)}'),
                      const SizedBox(height: 20),
                      const Text(
                        'Liabilities',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: MyAppColor.primary,
                        ),
                      ),
                      _buildColoredBalanceSheetRow(
                          'Loans and Borrowings (Non-Current)',
                          'Rs.${balanceSheetData!['loans_and_borrowings_non_current'].toStringAsFixed(2)}',
                          backgroundColor: Colors.red.shade50),
                      _buildColoredBalanceSheetRow(
                          'Employee Benefits (Non-Current)',
                          'Rs.${balanceSheetData!['employee_benefits_non_current'].toStringAsFixed(2)}'),
                      _buildColoredBalanceSheetRow('Deferred Government Grants',
                          'Rs.${balanceSheetData!['deferred_government_grants'].toStringAsFixed(2)}',
                          backgroundColor: Colors.red.shade50),
                      _buildColoredBalanceSheetRow(
                          'Derivative Financial Liabilities',
                          'Rs.${balanceSheetData!['derivative_financial_liabilities'].toStringAsFixed(2)}'),
                      _buildColoredBalanceSheetRow('Provisions (Non-Current)',
                          'Rs.${balanceSheetData!['provisions_non_current'].toStringAsFixed(2)}',
                          backgroundColor: Colors.red.shade50),
                      _buildColoredBalanceSheetRow('Deferred Tax Liabilities',
                          'Rs.${balanceSheetData!['deferred_tax_liabilities'].toStringAsFixed(2)}'),
                      _buildColoredBalanceSheetRow(
                          'Loans and Borrowings (Current)',
                          'Rs.${balanceSheetData!['loans_and_borrowings_current'].toStringAsFixed(2)}',
                          backgroundColor: Colors.red.shade50),
                      _buildColoredBalanceSheetRow('Creditors',
                          'Rs.${balanceSheetData!['creditors'].toStringAsFixed(2)}'),
                      _buildColoredBalanceSheetRow('Debentures',
                          'Rs.${balanceSheetData!['debentures'].toStringAsFixed(2)}',
                          backgroundColor: Colors.red.shade50),
                      _buildColoredBalanceSheetRow('Reserves',
                          'Rs.${balanceSheetData!['reserves'].toStringAsFixed(2)}'),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColoredBalanceSheetRow(String label, String value,
      {Color backgroundColor = Colors.white, Color textColor = Colors.black}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            blurRadius: 5,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightRow(String metric, String value, Color backgroundColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 12.0),
      margin: const EdgeInsets.symmetric(vertical: 6.0),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            blurRadius: 5,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            metric,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
