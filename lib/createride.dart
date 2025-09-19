import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CreateRidePage extends StatefulWidget {
  const CreateRidePage({super.key});

  @override
  State<CreateRidePage> createState() => _CreateRidePageState();
}

class _CreateRidePageState extends State<CreateRidePage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for form fields
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _departureDateController =
      TextEditingController();
  final TextEditingController _departureTimeController =
      TextEditingController();
  final TextEditingController _availableSeatsController =
      TextEditingController();
  final TextEditingController _fareController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String _vehicleType = '';
  String _vehicleNumber = '';
  String _rideType = 'One-time';
  bool _smokingAllowed = false;
  bool _petsAllowed = false;
  bool _musicAllowed = true;

  @override
  void initState() {
    super.initState();
    _loadVehicleDetails();
  }

  Future<void> _loadVehicleDetails() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _vehicleType = prefs.getString('vehicle') ?? '';
      _vehicleNumber = prefs.getString('vehicleNumber') ?? '';
    });
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      _departureDateController.text =
          "${picked.day}/${picked.month}/${picked.year}";
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      _departureTimeController.text = picked.format(context);
    }
  }

  void _createRide() {
    if (_formKey.currentState!.validate()) {
      // Here you would typically save to database or API
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ride created successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Ride'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Trip Details Section
              _buildSectionHeader('Trip Details'),
              _buildTextField(
                controller: _fromController,
                label: 'From Location',
                icon: Icons.location_on,
                validator: (value) => value?.isEmpty == true
                    ? 'Please enter starting location'
                    : null,
              ),
              _buildTextField(
                controller: _toController,
                label: 'To Location',
                icon: Icons.location_on_outlined,
                validator: (value) =>
                    value?.isEmpty == true ? 'Please enter destination' : null,
              ),

              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _departureDateController,
                      label: 'Date',
                      icon: Icons.calendar_today,
                      readOnly: true,
                      onTap: _selectDate,
                      validator: (value) =>
                          value?.isEmpty == true ? 'Please select date' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTextField(
                      controller: _departureTimeController,
                      label: 'Time',
                      icon: Icons.access_time,
                      readOnly: true,
                      onTap: _selectTime,
                      validator: (value) =>
                          value?.isEmpty == true ? 'Please select time' : null,
                    ),
                  ),
                ],
              ),

              // Vehicle Details Section
              const SizedBox(height: 20),
              _buildSectionHeader('Vehicle Details'),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.directions_car, color: Colors.green),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _vehicleType.isNotEmpty
                              ? _vehicleType
                              : 'No vehicle registered',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          _vehicleNumber.isNotEmpty
                              ? _vehicleNumber
                              : 'Register your vehicle in profile',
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

              // Ride Details Section
              const SizedBox(height: 20),
              _buildSectionHeader('Ride Details'),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _availableSeatsController,
                      label: 'Available Seats',
                      icon: Icons.airline_seat_recline_normal,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isEmpty == true)
                          return 'Please enter available seats';
                        if (int.tryParse(value!) == null)
                          return 'Please enter a valid number';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTextField(
                      controller: _fareController,
                      label: 'Fare per Person (₹)',
                      icon: Icons.currency_rupee,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isEmpty == true) return 'Please enter fare';
                        if (double.tryParse(value!) == null)
                          return 'Please enter a valid amount';
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              // Ride Type
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _rideType,
                decoration: const InputDecoration(
                  labelText: 'Ride Type',
                  prefixIcon: Icon(Icons.repeat),
                  border: OutlineInputBorder(),
                ),
                items: ['One-time', 'Daily', 'Weekly'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _rideType = newValue!;
                  });
                },
              ),

              // Preferences Section
              const SizedBox(height: 20),
              _buildSectionHeader('Preferences'),
              _buildSwitchTile(
                'Smoking Allowed',
                Icons.smoke_free,
                _smokingAllowed,
                (value) {
                  setState(() {
                    _smokingAllowed = value;
                  });
                },
              ),
              _buildSwitchTile('Pets Allowed', Icons.pets, _petsAllowed, (
                value,
              ) {
                setState(() {
                  _petsAllowed = value;
                });
              }),
              _buildSwitchTile(
                'Music Allowed',
                Icons.music_note,
                _musicAllowed,
                (value) {
                  setState(() {
                    _musicAllowed = value;
                  });
                },
              ),

              // Additional Notes
              const SizedBox(height: 16),
              _buildTextField(
                controller: _notesController,
                label: 'Additional Notes (Optional)',
                icon: Icons.note,
                maxLines: 3,
              ),

              const SizedBox(height: 30),

              // Create Ride Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _createRide,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    'Create Ride',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.green[700],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool readOnly = false,
    VoidCallback? onTap,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        readOnly: readOnly,
        onTap: onTap,
        validator: validator,
        keyboardType: keyboardType,
        maxLines: maxLines,
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    IconData icon,
    bool value,
    Function(bool) onChanged,
  ) {
    return Card(
      child: SwitchListTile(
        title: Text(title),
        secondary: Icon(icon, color: Colors.green),
        value: value,
        onChanged: onChanged,
        activeColor: Colors.green,
      ),
    );
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    _departureDateController.dispose();
    _departureTimeController.dispose();
    _availableSeatsController.dispose();
    _fareController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
