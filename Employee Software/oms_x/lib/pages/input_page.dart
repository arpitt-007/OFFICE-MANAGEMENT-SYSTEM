import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../db_helper.dart';

class RecordInputPage extends StatefulWidget {
  final String clientName;
  final int clientId;

  const RecordInputPage(
      {super.key, required this.clientName, required this.clientId});

  @override
  _RecordInputPageState createState() => _RecordInputPageState();
}

class _RecordInputPageState extends State<RecordInputPage> {
  final TextEditingController incomeController = TextEditingController();
  final TextEditingController expenditureController = TextEditingController();
  final TextEditingController taxController = TextEditingController();
  final TextEditingController vatController = TextEditingController();
  final TextEditingController tdsController = TextEditingController();
  final TextEditingController paymentDetailsController =
      TextEditingController();
  final TextEditingController remarksController = TextEditingController();
  String? _fileName;
  String selectedMonth = "January";
  String selectedYear = DateTime.now().year.toString();

  final List<String> months = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December"
  ];

  final List<String> years = List.generate(
      20, (index) => (DateTime.now().year - 10 + index).toString());

  @override
  void dispose() {
    incomeController.dispose();
    expenditureController.dispose();
    taxController.dispose();
    vatController.dispose();
    tdsController.dispose();
    paymentDetailsController.dispose();
    remarksController.dispose();
    super.dispose();
  }

  void _saveData() async {
    final dbHelper = DBHelper();
    String formattedMonth = months.indexOf(selectedMonth) + 1 < 10
        ? "0${months.indexOf(selectedMonth) + 1}"
        : (months.indexOf(selectedMonth) + 1).toString();
    String monthYearFormatted = "$formattedMonth-$selectedYear";

    Map<String, dynamic> data = {
      'income': incomeController.text,
      'expenditure': expenditureController.text,
      'tax': taxController.text,
      'vat': vatController.text,
      'tds': tdsController.text,
      'paymentDetails': paymentDetailsController.text,
      'remarks': remarksController.text,
      'clientId': widget.clientId,
      'timeStamp': monthYearFormatted,
    };

    try {
      await dbHelper.insertData(data);
      _showSnackbar('Data Saved/Updated Successfully');
      _clearFields();
    } catch (e) {
      _showSnackbar('Error: $e');
    }
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _clearFields() {
    incomeController.clear();
    expenditureController.clear();
    taxController.clear();
    vatController.clear();
    tdsController.clear();
    paymentDetailsController.clear();
    remarksController.clear();
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if (result != null) {
      setState(() {
        _fileName = result.files.single.name;
      });
    } else {
      setState(() {
        _fileName = null;
      });
    }
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.grey[200],
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.clientName}: Add Record'),
      ),
      resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Select Month and Year'),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: selectedMonth,
                      items: months
                          .map((month) => DropdownMenuItem(
                                value: month,
                                child: Text(month),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedMonth = value!;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'Select Month',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: selectedYear,
                      items: years
                          .map((year) => DropdownMenuItem(
                                value: year,
                                child: Text(year),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedYear = value!;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'Select Year',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              _buildSectionTitle('Income Details'),
              _buildTextField(incomeController, 'Enter Income (Rs.)',
                  isNumber: true),
              _buildSectionTitle('Expenditure Details'),
              _buildTextField(expenditureController, 'Enter Expenditure (Rs.)',
                  isNumber: true),
              _buildSectionTitle('Tax Details'),
              _buildTextField(taxController, 'Enter Tax (Rs.)', isNumber: true),
              _buildSectionTitle('VAT Details'),
              _buildTextField(vatController, 'Enter VAT (Rs.)', isNumber: true),
              _buildSectionTitle('TDS Details'),
              _buildTextField(tdsController, 'Enter TDS (Rs.)', isNumber: true),
              _buildSectionTitle('Payment Details'),
              _buildTextField(
                  paymentDetailsController, 'Enter Payment Details (Rs.)'),
              _buildSectionTitle('Remarks'),
              _buildTextField(remarksController, 'Enter Remarks'),
              _buildSectionTitle('Attach Audit Report'),
              ElevatedButton.icon(
                onPressed: _pickFile,
                icon: const Icon(Icons.attach_file),
                label: const Text('Attach File'),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              if (_fileName != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    'Attached: $_fileName',
                    style: const TextStyle(fontSize: 14, color: Colors.black54),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              SizedBox(height: 40),
              Center(
                child: ElevatedButton(
                  onPressed: _saveData,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: Colors.blueAccent,
                  ),
                  child: const Text('Submit',
                      style: TextStyle(fontSize: 16, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BalanceSheetInputPage extends StatefulWidget {
  final String clientName;
  final int clientId;

  const BalanceSheetInputPage(
      {super.key, required this.clientName, required this.clientId});

  @override
  _BalanceSheetInputPageState createState() => _BalanceSheetInputPageState();
}

class _BalanceSheetInputPageState extends State<BalanceSheetInputPage> {
  final BalanceSheetDbHelper _dbHelper = BalanceSheetDbHelper();
  final Map<String, TextEditingController> controllers = {};
  Map<String, double> _assetData = {};
  Map<String, double> _liabilityData = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    bool clientExists = await _dbHelper.doesClientExist(widget.clientId);

    if (!clientExists) {
      await _dbHelper.insertNewClient(widget.clientId);
    }

    _assetData = await _dbHelper.getAssets(widget.clientId);
    _liabilityData = await _dbHelper.getLiabilities(widget.clientId);

    setState(() {
      _assetData.forEach((key, value) {
        controllers[key] = TextEditingController(text: value.toString());
      });

      _liabilityData.forEach((key, value) {
        controllers[key] = TextEditingController(text: value.toString());
      });
    });
  }

  Future<void> _saveData() async {
    Map<String, double> updatedData = {};

    _assetData.forEach((key, value) {
      double val = double.tryParse(controllers[key]?.text ?? '') ?? 0.0;
      updatedData[key] = val;
    });

    _liabilityData.forEach((key, value) {
      double val = double.tryParse(controllers[key]?.text ?? '') ?? 0.0;
      updatedData[key] = val;
    });

    await _dbHelper.updateBalanceSheet(widget.clientId, updatedData);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Balance Sheet Data Saved Successfully!')),
    );
  }

  @override
  void dispose() {
    for (var controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: '$label (Rs.)',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          filled: true,
          fillColor: Colors.grey[200],
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.clientName}: Balance Sheet'),
      ),
      body: _assetData.isEmpty || _liabilityData.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_assetData.isNotEmpty)
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Assets',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 10),
                                ..._assetData.keys.map((key) {
                                  return _buildTextField(
                                      key, controllers[key]!);
                                }),
                              ],
                            ),
                          ),
                        const SizedBox(width: 20),
                        if (_liabilityData.isNotEmpty)
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Liabilities',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 10),
                                ..._liabilityData.keys.map((key) {
                                  return _buildTextField(
                                      key, controllers[key]!);
                                }),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: ElevatedButton(
                        onPressed: _saveData,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: Colors.blueAccent,
                        ),
                        child: const Text('Submit',
                            style:
                                TextStyle(fontSize: 16, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
