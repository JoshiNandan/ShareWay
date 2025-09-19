import 'package:flutter/material.dart';

// Model class for transport requests
class TransportRequest {
  final String id;
  final String senderName;
  final String itemName;
  final String itemType;
  final String from;
  final String to;
  final String weight;
  final String dimensions;
  final int value;
  final String pickupDate;
  final String pickupTime;
  final String urgency;
  final int offeredPrice;
  final String contactPerson;
  final String contactNumber;
  final bool isFragile;
  final bool requiresInsurance;
  final bool requiresSignature;
  final String description;

  TransportRequest({
    required this.id,
    required this.senderName,
    required this.itemName,
    required this.itemType,
    required this.from,
    required this.to,
    required this.weight,
    required this.dimensions,
    required this.value,
    required this.pickupDate,
    required this.pickupTime,
    required this.urgency,
    required this.offeredPrice,
    required this.contactPerson,
    required this.contactNumber,
    required this.isFragile,
    required this.requiresInsurance,
    required this.requiresSignature,
    required this.description,
  });
}

class ReceiveGoodsPage extends StatefulWidget {
  const ReceiveGoodsPage({super.key});

  @override
  State<ReceiveGoodsPage> createState() => _ReceiveGoodsPageState();
}

class _ReceiveGoodsPageState extends State<ReceiveGoodsPage> {
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  List<TransportRequest> _searchResults = [];
  bool _isSearching = false;
  String _selectedSortBy = 'Price';
  String _selectedFilter = 'All';

  // Mock data for demonstration
  final List<TransportRequest> _mockRequests = [
    TransportRequest(
      id: '1',
      senderName: 'Ravi Sharma',
      itemName: 'Important Documents',
      itemType: 'Documents',
      from: 'Vadodara Central',
      to: 'Ahmedabad Navrangpura',
      weight: '0.5',
      dimensions: '30x20x5',
      value: 5000,
      pickupDate: '20/09/2025',
      pickupTime: '10:00 AM',
      urgency: 'Urgent',
      offeredPrice: 200,
      contactPerson: 'Meera Shah',
      contactNumber: '+91 98765 43210',
      isFragile: false,
      requiresInsurance: true,
      requiresSignature: true,
      description: 'Legal documents for property registration',
    ),
    TransportRequest(
      id: '2',
      senderName: 'Anjali Patel',
      itemName: 'Birthday Gift Package',
      itemType: 'Others',
      from: 'Vadodara University Area',
      to: 'Surat City Center',
      weight: '2.0',
      dimensions: '40x30x15',
      value: 8000,
      pickupDate: '21/09/2025',
      pickupTime: '02:00 PM',
      urgency: 'Normal',
      offeredPrice: 350,
      contactPerson: 'Kiran Desai',
      contactNumber: '+91 87654 32109',
      isFragile: true,
      requiresInsurance: true,
      requiresSignature: true,
      description: 'Gift items for daughter\'s birthday party',
    ),
    TransportRequest(
      id: '3',
      senderName: 'Vikram Singh',
      itemName: 'Electronic Components',
      itemType: 'Electronics',
      from: 'Vadodara GIDC',
      to: 'Mumbai Andheri',
      weight: '5.0',
      dimensions: '50x40x25',
      value: 25000,
      pickupDate: '22/09/2025',
      pickupTime: '09:00 AM',
      urgency: 'Express',
      offeredPrice: 800,
      contactPerson: 'Rohit Kumar',
      contactNumber: '+91 76543 21098',
      isFragile: true,
      requiresInsurance: true,
      requiresSignature: true,
      description: 'Sensitive electronic components for manufacturing',
    ),
  ];

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      _dateController.text = "${picked.day}/${picked.month}/${picked.year}";
    }
  }

  void _searchRequests() {
    setState(() {
      _isSearching = true;
    });

    // Simulate API call delay
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _searchResults = _mockRequests.where((request) {
          bool matchesRoute = true;
          if (_fromController.text.isNotEmpty) {
            matchesRoute =
                matchesRoute &&
                request.from.toLowerCase().contains(
                  _fromController.text.toLowerCase(),
                );
          }
          if (_toController.text.isNotEmpty) {
            matchesRoute =
                matchesRoute &&
                request.to.toLowerCase().contains(
                  _toController.text.toLowerCase(),
                );
          }

          bool matchesFilter = true;
          if (_selectedFilter != 'All') {
            matchesFilter = request.itemType == _selectedFilter;
          }

          return matchesRoute && matchesFilter;
        }).toList();
        _isSearching = false;
        _sortResults();
      });
    });
  }

  void _sortResults() {
    switch (_selectedSortBy) {
      case 'Price':
        _searchResults.sort((a, b) => b.offeredPrice.compareTo(a.offeredPrice));
        break;
      case 'Urgency':
        _searchResults.sort((a, b) {
          const urgencyOrder = {'Express': 3, 'Urgent': 2, 'Normal': 1};
          return urgencyOrder[b.urgency]!.compareTo(urgencyOrder[a.urgency]!);
        });
        break;
      case 'Weight':
        _searchResults.sort(
          (a, b) => double.parse(a.weight).compareTo(double.parse(b.weight)),
        );
        break;
    }
  }

  void _acceptTransportRequest(TransportRequest request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Accept Transport Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Item: ${request.itemName}'),
            Text('From: ${request.from}'),
            Text('To: ${request.to}'),
            Text('Pickup: ${request.pickupDate} at ${request.pickupTime}'),
            Text('Payment: ₹${request.offeredPrice}'),
            const SizedBox(height: 16),
            const Text('Accept this transport request?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Transport request accepted! Contact ${request.senderName}',
                  ),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
            child: const Text('Accept Request'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Receive Goods'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search Section
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.purple[50],
            child: Column(
              children: [
                TextField(
                  controller: _fromController,
                  decoration: const InputDecoration(
                    labelText: 'From Location (Optional)',
                    prefixIcon: Icon(Icons.location_on, color: Colors.purple),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _toController,
                  decoration: const InputDecoration(
                    labelText: 'To Location (Optional)',
                    prefixIcon: Icon(
                      Icons.location_on_outlined,
                      color: Colors.purple,
                    ),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _dateController,
                        decoration: const InputDecoration(
                          labelText: 'Pickup Date (Optional)',
                          prefixIcon: Icon(
                            Icons.calendar_today,
                            color: Colors.purple,
                          ),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        readOnly: true,
                        onTap: _selectDate,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedFilter,
                        decoration: const InputDecoration(
                          labelText: 'Item Type',
                          prefixIcon: Icon(
                            Icons.category,
                            color: Colors.purple,
                          ),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        items:
                            [
                              'All',
                              'Documents',
                              'Electronics',
                              'Clothing',
                              'Food Items',
                              'Furniture',
                              'Books',
                              'Medicines',
                              'Others',
                            ].map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedFilter = newValue!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSearching ? null : _searchRequests,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _isSearching
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Search Transport Requests',
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
                ),
              ],
            ),
          ),

          // Sort and Filter Section
          if (_searchResults.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Text('${_searchResults.length} requests found'),
                  const Spacer(),
                  DropdownButton<String>(
                    value: _selectedSortBy,
                    items: ['Price', 'Urgency', 'Weight'].map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text('Sort by $value'),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedSortBy = newValue!;
                        _sortResults();
                      });
                    },
                  ),
                ],
              ),
            ),

          // Results Section
          Expanded(
            child: _isSearching
                ? const Center(child: CircularProgressIndicator())
                : _searchResults.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.local_shipping,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Find transport requests',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Help people transport their goods and earn money',
                          style: TextStyle(color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _searchResults.length,
                    padding: const EdgeInsets.all(16),
                    itemBuilder: (context, index) {
                      return _buildRequestCard(_searchResults[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(TransportRequest request) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Price and Urgency
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.itemName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'By ${request.senderName}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: request.urgency == 'Express'
                            ? Colors.red[100]
                            : request.urgency == 'Urgent'
                            ? Colors.orange[100]
                            : Colors.green[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        request.urgency,
                        style: TextStyle(
                          fontSize: 12,
                          color: request.urgency == 'Express'
                              ? Colors.red[700]
                              : request.urgency == 'Urgent'
                              ? Colors.orange[700]
                              : Colors.green[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${request.offeredPrice}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Route Info
            Row(
              children: [
                Column(
                  children: [
                    Icon(Icons.circle, color: Colors.green[600], size: 12),
                    Container(height: 20, width: 2, color: Colors.grey[400]),
                    Icon(Icons.location_on, color: Colors.red[600], size: 16),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.from,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        request.to,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Item Details
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              Icons.scale,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 4),
                            Text('${request.weight} kg'),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              Icons.straighten,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 4),
                            Text(request.dimensions),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 4),
                            Text('${request.pickupDate} ${request.pickupTime}'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Description
            Text(
              request.description,
              style: TextStyle(color: Colors.grey[700], fontSize: 14),
            ),

            const SizedBox(height: 12),

            // Special Requirements
            if (request.isFragile ||
                request.requiresInsurance ||
                request.requiresSignature)
              Wrap(
                spacing: 8,
                children: [
                  if (request.isFragile)
                    Chip(
                      label: const Text(
                        'Fragile',
                        style: TextStyle(fontSize: 10),
                      ),
                      backgroundColor: Colors.red[50],
                      side: BorderSide(color: Colors.red[200]!),
                    ),
                  if (request.requiresInsurance)
                    Chip(
                      label: const Text(
                        'Insured',
                        style: TextStyle(fontSize: 10),
                      ),
                      backgroundColor: Colors.blue[50],
                      side: BorderSide(color: Colors.blue[200]!),
                    ),
                  if (request.requiresSignature)
                    Chip(
                      label: const Text(
                        'Signature Required',
                        style: TextStyle(fontSize: 10),
                      ),
                      backgroundColor: Colors.orange[50],
                      side: BorderSide(color: Colors.orange[200]!),
                    ),
                ],
              ),

            const SizedBox(height: 16),

            // Contact Info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.purple[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.person, color: Colors.purple[700], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Delivery Contact: ${request.contactPerson}',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        Text(
                          request.contactNumber,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
