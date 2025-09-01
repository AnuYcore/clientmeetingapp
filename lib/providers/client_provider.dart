import 'package:flutter/foundation.dart';
import '../models/client_model.dart';

class ClientProvider with ChangeNotifier {
  final List<Client> _clients = [];

  List<Client> get clients {
    return [..._clients];
  }

  // Initialize with sample data
  void initializeWithSampleData() {
    if (_clients.isEmpty) {
      _clients.addAll([
        Client(
          id: 'client-1',
          name: 'John Doe',
          email: 'john.doe@example.com',
          phone: '+1234567890',
          company: 'Tech Solutions Inc.',
          status: ClientStatus.active,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          createdBy: 'user-1',
        ),
        Client(
          id: 'client-2',
          name: 'Jane Smith',
          email: 'jane.smith@example.com',
          phone: '+0987654321',
          company: 'Digital Innovations',
          status: ClientStatus.active,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          createdBy: 'user-1',
        ),
      ]);
      notifyListeners();
    }
  }

  Client findById(String id) {
    return _clients.firstWhere((client) => client.id == id);
  }

  void addClient(Client client) {
    _clients.add(client);
    notifyListeners();
  }

  void updateClient(String id, Client newClient) {
    final index = _clients.indexWhere((client) => client.id == id);
    if (index >= 0) {
      _clients[index] = newClient;
      notifyListeners();
    }
  }

  void deleteClient(String id) {
    _clients.removeWhere((client) => client.id == id);
    notifyListeners();
  }
}