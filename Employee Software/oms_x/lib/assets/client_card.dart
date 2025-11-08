import 'package:flutter/material.dart';
import 'package:oms_x/main.dart';
import '../pages/client_details_page.dart';
import '../db_helper.dart';

class ClientCard extends StatefulWidget {
  final int clientId;

  const ClientCard({
    super.key,
    required this.clientId,
  });

  @override
  _ClientCardState createState() => _ClientCardState();
}

class _ClientCardState extends State<ClientCard> {
  bool _isHovered = false;
  late Future<Map<String, dynamic>> _clientData;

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
    return client;
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ClientDetailsPage(
                clientId: widget.clientId,
                aboutClient: 'Private Educational Institute',
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: _isHovered ? Colors.grey.shade200 : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      spreadRadius: 2,
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      spreadRadius: 1,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: FutureBuilder<Map<String, dynamic>>(
            future: _clientData,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (snapshot.hasData) {
                var client = snapshot.data!;
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              client['name'],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Last Updated: ${client['lastUpdated']}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Profit/Loss: ${client['profitLoss']}',
                              style: TextStyle(
                                fontSize: 14,
                                color: client['profitLoss'].startsWith('-')
                                    ? Colors.red
                                    : Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          client['logoUrl'],
                          width: 150,
                          height: 150,
                          //fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 150,
                              height: 150,
                              color: Colors.grey[300],
                              child: Icon(Icons.broken_image,
                                  size: 50, color: Colors.grey[700]),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              } else {
                return Center(child: Text('No client data found.'));
              }
            },
          ),
        ),
      ),
    );
  }
}
