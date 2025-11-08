import 'package:flutter_ui_design/Responsive Dashboard/Widgets/user_db.dart';

class InfoCardModel {
  final String icon;
  final String title;
  final String amount;

  InfoCardModel({
    required this.icon,
    required this.title,
    required this.amount,
  });
}

// Function to fetch the latest data from the database based on timestamp
Future<List<InfoCardModel>> fetchInfoCardData(String clientId) async {
  DBHelper dbHelper = DBHelper.instance;

  // Fetch the latest user data ordered by timestamp in descending order
  Map<String, dynamic>? latestUserData =
      await dbHelper.fetchLatestUserData(clientId);

  if (latestUserData != null) {
    return [
      InfoCardModel(
        icon: 'assets/dashoboard/income.svg',
        title: 'INCOME',
        amount: 'Rs.${latestUserData['income']}',
      ),
      InfoCardModel(
        icon: 'assets/dashoboard/expenses.svg',
        title: 'EXPENDITURE',
        amount: 'Rs.${latestUserData['expenditure']}',
      ),
      InfoCardModel(
        icon: 'assets/dashoboard/tax.svg',
        title: 'INCOME TAX PAID',
        amount: 'Rs.${latestUserData['tax']}',
      ),
      InfoCardModel(
        icon: 'assets/dashoboard/vat.svg',
        title: 'VAT AMOUNT PAID',
        amount: 'Rs.${latestUserData['vat']}',
      ),
    ];
  } else {
    // Return default data in case no records are found
    return [
      InfoCardModel(
        icon: 'assets/dashoboard/income.svg',
        title: 'INCOME',
        amount: 'Rs.0',
      ),
      InfoCardModel(
        icon: 'assets/dashoboard/expenses.svg',
        title: 'EXPENDITURE',
        amount: 'Rs.0',
      ),
      InfoCardModel(
        icon: 'assets/dashoboard/tax.svg',
        title: 'INCOME TAX PAID',
        amount: 'Rs.0',
      ),
      InfoCardModel(
        icon: 'assets/dashoboard/vat.svg',
        title: 'VAT AMOUNT PAID',
        amount: 'Rs.0',
      ),
    ];
  }
}

const menuIcons = [
  'assets/dashoboard/home.svg',
  'assets/dashoboard/pie-chart.svg',
  'assets/dashoboard/clipboard.svg',
  'assets/dashoboard/credit-card.svg',
  'assets/dashoboard/about.svg',
  'assets/dashoboard/logout.svg',
];
