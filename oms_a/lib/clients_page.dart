import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:oms_a/db_helper.dart';

class ClientsPage extends StatefulWidget {
  const ClientsPage({Key? key}) : super(key: key);

  @override
  State<ClientsPage> createState() => _ClientsPageState();
}

class _ClientsPageState extends State<ClientsPage> {
  List<Map<String, dynamic>> clients = [];
  List<Map<String, dynamic>> filteredClients = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchClients();
  }

  Future<void> _fetchClients() async {
    final data = await ClientDBHelper.fetchClients();
    setState(() {
      clients = data;
      filteredClients = data;
    });
  }

  void _showAddClientDialog() {
    final nameController = TextEditingController();
    final logoUrlController = TextEditingController();
    final usernameController = TextEditingController();
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Client'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: logoUrlController,
                decoration: const InputDecoration(labelText: 'Logo URL'),
              ),
              TextField(
                controller: usernameController,
                decoration: const InputDecoration(labelText: 'Username'),
              ),
              TextField(
                controller: passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await ClientDBHelper.addClient(
                  nameController.text,
                  logoUrlController.text,
                );

                final List<Map<String, dynamic>> clientsList =
                    await ClientDBHelper.fetchClients();
                final clientId = clientsList.last['clientId'];
                print(clientId);

                await LoginDBHelper.addLoginDetails(
                  clientId,
                  usernameController.text,
                  passwordController.text,
                );

                _fetchClients();
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _showEditClientDialog(Map<String, dynamic> client) {
    final nameController = TextEditingController(text: client['name']);
    final logoUrlController = TextEditingController(text: client['logoUrl']);
    final usernameController = TextEditingController();
    final passwordController = TextEditingController();

    LoginDBHelper.fetchLoginDetails(client['clientId']).then((details) {
      if (details != null) {
        usernameController.text = details['username'];
        passwordController.text = details['password'];
      }
    });

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Client'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: logoUrlController,
                decoration: const InputDecoration(labelText: 'Logo URL'),
              ),
              TextField(
                controller: usernameController,
                decoration: const InputDecoration(labelText: 'Username'),
              ),
              TextField(
                controller: passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                ClientDBHelper.modifyClient(
                  client['clientId'],
                  nameController.text,
                  logoUrlController.text,
                );

                LoginDBHelper.modifyLoginDetails(
                  client['clientId'],
                  usernameController.text,
                  passwordController.text,
                );

                _fetchClients();
                Navigator.pop(context);
              },
              child: const Text('Save Changes'),
            ),
          ],
        );
      },
    );
  }

  void _deleteClient(int clientId) {
    ClientDBHelper.deleteClient(clientId);
    LoginDBHelper.deleteLoginDetails(clientId);
    _fetchClients();
  }

  void _searchClients(String query) {
    final filtered = clients.where((client) {
      final name = client['name'].toLowerCase();
      final searchQuery = query.toLowerCase();
      return name.contains(searchQuery);
    }).toList();

    setState(() {
      filteredClients = filtered;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.blueGrey[800],
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Clients',
                style: TextStyle(
                    fontSize: 24,
                    color: Colors.white,
                    fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: _showAddClientDialog,
                icon: const Icon(Icons.add, color: Colors.white),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: searchController,
            onChanged: _searchClients,
            decoration: const InputDecoration(
              labelText: 'Search Clients',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: filteredClients.length,
            itemBuilder: (context, index) {
              final client = filteredClients[index];
              return Card(
                margin: EdgeInsets.fromLTRB(16, 4, 16, 4),
                color: Colors.blueGrey[50],
                child: ListTile(
                  leading:
                      client['logoUrl'] != null && client['logoUrl'].isNotEmpty
                          ? Image.network(
                              client['logoUrl'],
                              width: 50,
                              height: 50,
                              errorBuilder: (BuildContext context, Object error,
                                  StackTrace? stackTrace) {
                                return const Icon(
                                  Icons.error,
                                  size: 50,
                                  color: Colors.red,
                                );
                              },
                            )
                          : const Icon(Icons.person, size: 50),
                  title: Text(client['name']),
                  subtitle: Text('Profit/Loss: ${client['profitLoss']}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showEditClientDialog(client),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _deleteClient(client['clientId']),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
