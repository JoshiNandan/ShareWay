import 'package:flutter/material.dart';

class JoinRidePage extends StatefulWidget {
  const JoinRidePage({super.key});

  @override
  State<JoinRidePage> createState() => _JoinRidePageState();
}

class _JoinRidePageState extends State<JoinRidePage> {
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  List<RideOffer> _searchResults = [];
  bool _isSearching = false;
  String _selectedSortBy = 'Price';

  // Mock data for demonstration
  final List<RideOffer> _mockRides = [
    RideOffer(
      id: '1',
      driverName: 'Rajesh Kumar',
      from: 'Vadodara Railway Station',
      to: 'Ahmedabad SG Highway',
      departureTime: '09:00 AM',
      date: '20/09/2025',
      availableSeats: 3,
      fare: 250,
      vehicleType: 'Sedan',
      vehicleNumber: 'GJ-06-AB-1234',
      rating: 4.8,
      preferences: ['No Smoking', 'Music OK'],
      driverImage: null,
    ),
    RideOffer(
      id: '2',
      driverName: 'Priya Shah',
      from: 'Vadodara University',
      to: 'Surat Diamond Market',
      departureTime: '02:30 PM',
      date: '20/09/2025',
      availableSeats: 2,
      fare: 300,
      vehicleType: 'SUV',
      vehicleNumber: 'GJ-06-CD-5678',
      rating: 4.9,
      preferences: ['No Pets', 'AC Available'],
      driverImage: null,
    ),
    RideOffer(
      id: '3',
      driverName: 'Amit Patel',
      from: 'Vadodara Central',
      to: 'Mumbai Bandra',
      departureTime: '06:00 AM',
      date: '21/09/2025',
      availableSeats: 1,
      fare: 800,
      vehicleType: 'Hatchback',
      vehicleNumber: 'GJ-06-EF-9012',
      rating: 4.5,
      preferences: ['Pets OK', 'No Smoking'],
      driverImage: null,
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

  void _searchRides() {
    if (_fromController.text.isEmpty || _toController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter both from and to locations'),
        ),
      );
      return;
    }

    setState(() {
      _isSearching = true;
    });

    // Simulate API call delay
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _searchResults = _mockRides.where((ride) {
          return ride.from.toLowerCase().contains(
                _fromController.text.toLowerCase(),
              ) ||
              ride.to.toLowerCase().contains(_toController.text.toLowerCase());
        }).toList();
        _isSearching = false;
        _sortResults();
      });
    });
  }

  void _sortResults() {
    switch (_selectedSortBy) {
      case 'Price':
        _searchResults.sort((a, b) => a.fare.compareTo(b.fare));
        break;
      case 'Time':
        _searchResults.sort(
          (a, b) => a.departureTime.compareTo(b.departureTime),
        );
        break;
      case 'Rating':
        _searchResults.sort((a, b) => b.rating.compareTo(a.rating));
        break;
    }
  }

  void _requestRide(RideOffer ride) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Request Ride'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Driver: ${ride.driverName}'),
            Text('From: ${ride.from}'),
            Text('To: ${ride.to}'),
            Text('Time: ${ride.departureTime}'),
            Text('Fare: ₹${ride.fare}'),
            const SizedBox(height: 16),
            const Text('Send a request to join this ride?'),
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
                  content: Text('Ride request sent to ${ride.driverName}'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('Send Request'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Join Ride'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      resizeToAvoidBottomInset: true, // ensures keyboard doesn't overflow
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Search Section
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.blue[50],
                      child: Column(
                        children: [
                          TextField(
                            controller: _fromController,
                            decoration: const InputDecoration(
                              labelText: 'From Location',
                              prefixIcon: Icon(Icons.location_on, color: Colors.blue),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _toController,
                            decoration: const InputDecoration(
                              labelText: 'To Location',
                              prefixIcon: Icon(Icons.location_on_outlined, color: Colors.blue),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _dateController,
                            decoration: const InputDecoration(
                              labelText: 'Travel Date (Optional)',
                              prefixIcon: Icon(Icons.calendar_today, color: Colors.blue),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            readOnly: true,
                            onTap: _selectDate,
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isSearching ? null : _searchRides,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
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
                                'Search Rides',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Sort Section
                    if (_searchResults.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Row(
                          children: [
                            Text('${_searchResults.length} rides found'),
                            const Spacer(),
                            DropdownButton<String>(
                              value: _selectedSortBy,
                              items: ['Price', 'Time', 'Rating'].map((String value) {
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
                    if (_isSearching)
                      const Center(child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(),
                      ))
                    else if (_searchResults.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(40.0),
                        child: Column(
                          children: const [
                            Icon(Icons.search, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('Search for available rides',
                                style: TextStyle(fontSize: 18, color: Colors.grey)),
                            SizedBox(height: 8),
                            Text('Enter your pickup and drop locations to find rides',
                                style: TextStyle(color: Colors.grey), textAlign: TextAlign.center),
                          ],
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _searchResults.length,
                        padding: const EdgeInsets.all(16),
                        itemBuilder: (context, index) {
                          return _buildRideCard(_searchResults[index]);
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildRideCard(RideOffer ride) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Driver Info
            Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.blue[100],
                  child: Text(
                    ride.driverName[0].toUpperCase(),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[700],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ride.driverName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber[600], size: 16),
                          const SizedBox(width: 4),
                          Text('${ride.rating}'),
                          const SizedBox(width: 8),
                          Text(
                            '${ride.vehicleType} • ${ride.vehicleNumber}',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text(
                      '₹${ride.fare}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const Text('per person', style: TextStyle(fontSize: 12)),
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
                        ride.from,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ride.to,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Trip Details
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text('${ride.date} at ${ride.departureTime}'),
                const SizedBox(width: 16),
                Icon(
                  Icons.airline_seat_recline_normal,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text('${ride.availableSeats} seats'),
              ],
            ),

            const SizedBox(height: 8),

            // Preferences
            Wrap(
              spacing: 8,
              children: ride.preferences
                  .map(
                    (pref) => Chip(
                  label: Text(pref, style: const TextStyle(fontSize: 10)),
                  backgroundColor: Colors.blue[50],
                  side: BorderSide(color: Colors.blue[200]!),
                ),
              )
                  .toList(),
            ),

            const SizedBox(height: 16),

            // Action Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _requestRide(ride),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Request to Join'),
              ),
            ),
          ],
        ),
      ),
    );
  }


  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    _dateController.dispose();
    super.dispose();
  }
}

class RideOffer {
  final String id;
  final String driverName;
  final String from;
  final String to;
  final String departureTime;
  final String date;
  final int availableSeats;
  final int fare;
  final String vehicleType;
  final String vehicleNumber;
  final double rating;
  final List<String> preferences;
  final String? driverImage;

  RideOffer({
    required this.id,
    required this.driverName,
    required this.from,
    required this.to,
    required this.departureTime,
    required this.date,
    required this.availableSeats,
    required this.fare,
    required this.vehicleType,
    required this.vehicleNumber,
    required this.rating,
    required this.preferences,
    this.driverImage,
  });
}
