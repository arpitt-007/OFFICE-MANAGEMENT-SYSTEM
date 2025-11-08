import 'package:flutter/material.dart';
import 'package:oms_x/main.dart';
import 'input_page.dart';
import '../db_helper.dart';

class ClientDetailsPage extends StatefulWidget {
  final int clientId;
  final String aboutClient;

  const ClientDetailsPage({
    super.key,
    required this.clientId,
    required this.aboutClient,
  });

  @override
  _ClientDetailsPageState createState() => _ClientDetailsPageState();
}

class _ClientDetailsPageState extends State<ClientDetailsPage> {
  late Future<Map<String, dynamic>> _clientData;
  String? _clientName;

  @override
  void initState() {
    super.initState();
    _clientData = _fetchClientData();
  }

  Future<Map<String, dynamic>> _fetchClientData() async {
    List<Map<String, dynamic>> clients =
        await ClientDBHelper().getClients(EmployeeData().employeeId);
    var client =
        clients.firstWhere((client) => client['clientId'] == widget.clientId);
    setState(() {
      _clientName = client['name'];
    });
    return client;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _clientName != null ? Text(_clientName!) : Text('Loading...'),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _clientData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            var client = snapshot.data!;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          client['logoUrl'],
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 120,
                              height: 120,
                              color: Colors.grey[300],
                              child: Icon(Icons.broken_image,
                                  size: 50, color: Colors.grey[700]),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildDetailRow(
                                'Last Updated:', client['lastUpdated']),
                            const SizedBox(height: 8),
                            _buildDetailRow(
                              'Recorded Profit/Loss:',
                              client['profitLoss'],
                              color: client['profitLoss'].startsWith('-')
                                  ? Colors.red
                                  : Colors.green,
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PastRecordsPage(
                                  clientId: widget.clientId,
                                  clientName: client['name']),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                              vertical: 16, horizontal: 32),
                          textStyle: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text('Past Record'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'About Client:',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.aboutClient,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  Divider(thickness: 1, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => RecordInputPage(
                                  clientName: client['name'],
                                  clientId: widget.clientId,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 64),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            textStyle: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          child: Text('Add Record'),
                        ),
                        SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BalanceSheetInputPage(
                                  clientId: widget.clientId,
                                  clientName: client['name'],
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 64),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            textStyle: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          child: Text('Add Balance Sheet'),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            );
          } else {
            return Center(child: Text('No client data found.'));
          }
        },
      ),
    );
  }

  Widget _buildDetailRow(String title, String value, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            color: color ?? Colors.black,
          ),
        ),
      ],
    );
  }
}

class PastRecordsPage extends StatefulWidget {
  final int clientId;
  final String clientName;

  const PastRecordsPage(
      {super.key, required this.clientId, required this.clientName});

  @override
  _PastRecordsPageState createState() => _PastRecordsPageState();
}

class _PastRecordsPageState extends State<PastRecordsPage> {
  late Future<List<Map<String, dynamic>>> _pastRecords;

  @override
  void initState() {
    super.initState();
    _pastRecords = _fetchPastRecords();
  }

  Future<List<Map<String, dynamic>>> _fetchPastRecords() async {
    List<Map<String, dynamic>> records =
        await DBHelper().getPastRecords(widget.clientId);
    return records;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.clientName}: Past Records'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _pastRecords,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
                child: Text('Error: ${snapshot.error}',
                    style: TextStyle(color: Colors.red)));
          } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            var records = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: records.length,
              itemBuilder: (context, index) {
                var record = records[index];
                String monthYear = record['timeStamp'] ?? 'Unknown Date';

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 6,
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.teal.shade100, Colors.teal.shade300],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.calendar_today, color: Colors.blue),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Month-Year: $monthYear',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Divider(color: Colors.teal.shade300),
                        Row(
                          children: [
                            Icon(Icons.account_balance_wallet,
                                color: Colors.green),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Income: ${record['income']}',
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade700),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Divider(color: Colors.teal.shade300),
                        Row(
                          children: [
                            Icon(Icons.shopping_cart, color: Colors.orange),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Expenditure: ${record['expenditure']}',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Divider(color: Colors.teal.shade300),
                        Text(
                          'Tax: ${record['tax']}',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          'VAT: ${record['vat']}',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          'TDS: ${record['tds']}',
                          style: TextStyle(fontSize: 16),
                        ),
                        SizedBox(height: 10),
                        Divider(color: Colors.teal.shade300),
                        Text(
                          'Payment Details:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal.shade700,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(record['paymentDetails'].toString() ?? 'N/A'),
                        SizedBox(height: 8),
                        Text(
                          'Remarks:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal.shade700,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(record['remarks'].toString() ?? 'No remarks'),
                      ],
                    ),
                  ),
                );
              },
            );
          } else {
            return Center(child: Text('No past records found.'));
          }
        },
      ),
    );
  }
}
