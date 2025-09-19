import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TransportGoodsPage extends StatefulWidget {
  const TransportGoodsPage({super.key});

  @override
  State<TransportGoodsPage> createState() => _TransportGoodsPageState();
}

class _TransportGoodsPageState extends State<TransportGoodsPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for form fields
  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _pickupLocationController =
      TextEditingController();
  final TextEditingController _dropLocationController = TextEditingController();
  final TextEditingController _pickupDateController = TextEditingController();
  final TextEditingController _pickupTimeController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _dimensionsController = TextEditingController();
  final TextEditingController _valueController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _contactPersonController =
      TextEditingController();
  final TextEditingController _contactNumberController =
      TextEditingController();
  final TextEditingController _specialInstructionsController =
      TextEditingController();

  String _itemType = 'Documents';
  String _urgency = 'Normal';
  String _vehicleType = '';
  bool _fragileItem = false;
  bool _insuranceRequired = false;
  bool _signatureRequired = true;

  @override
  void initState() {
    super.initState();
    _loadUserDetails();
  }

  Future<void> _loadUserDetails() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _vehicleType = prefs.getString('vehicle') ?? '';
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
      _pickupDateController.text =
          "${picked.day}/${picked.month}/${picked.year}";
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      _pickupTimeController.text = picked.format(context);
    }
  }

  void _createTransportRequest() {
    if (_formKey.currentState!.validate()) {
      // Here you would typically save to database or API
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transport request created successfully!'),
          backgroundColor: Colors.orange,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transport Goods'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Item Details Section
              _buildSectionHeader('Item Details'),
              _buildTextField(
                controller: _itemNameController,
                label: 'Item Name',
                icon: Icons.inventory,
                validator: (value) =>
                    value?.isEmpty == true ? 'Please enter item name' : null,
              ),

              DropdownButtonFormField<String>(
                value: _itemType,
                decoration: const InputDecoration(
                  labelText: 'Item Type',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                items:
                    [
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
                    _itemType = newValue!;
                  });
                },
              ),

              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _weightController,
                      label: 'Weight (kg)',
                      icon: Icons.scale,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isEmpty == true)
                          return 'Please enter weight';
                        if (double.tryParse(value!) == null)
                          return 'Please enter valid weight';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTextField(
                      controller: _dimensionsController,
                      label: 'Dimensions (LxWxH cm)',
                      icon: Icons.straighten,
                      validator: (value) => value?.isEmpty == true
                          ? 'Please enter dimensions'
                          : null,
                    ),
                  ),
                ],
              ),

              _buildTextField(
                controller: _valueController,
                label: 'Item Value (₹)',
                icon: Icons.currency_rupee,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value?.isEmpty == true) return 'Please enter item value';
                  if (double.tryParse(value!) == null)
                    return 'Please enter valid amount';
                  return null;
                },
              ),

              _buildTextField(
                controller: _descriptionController,
                label: 'Item Description',
                icon: Icons.description,
                maxLines: 3,
                validator: (value) =>
                    value?.isEmpty == true ? 'Please enter description' : null,
              ),

              // Pickup & Drop Details Section
              const SizedBox(height: 20),
              _buildSectionHeader('Pickup & Drop Details'),
              _buildTextField(
                controller: _pickupLocationController,
                label: 'Pickup Location',
                icon: Icons.location_on,
                validator: (value) => value?.isEmpty == true
                    ? 'Please enter pickup location'
                    : null,
              ),
              _buildTextField(
                controller: _dropLocationController,
                label: 'Drop Location',
                icon: Icons.location_on_outlined,
                validator: (value) => value?.isEmpty == true
                    ? 'Please enter drop location'
                    : null,
              ),

              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _pickupDateController,
                      label: 'Pickup Date',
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
                      controller: _pickupTimeController,
                      label: 'Pickup Time',
                      icon: Icons.access_time,
                      readOnly: true,
                      onTap: _selectTime,
                      validator: (value) =>
                          value?.isEmpty == true ? 'Please select time' : null,
                    ),
                  ),
                ],
              ),

              // Contact Details Section
              const SizedBox(height: 20),
              _buildSectionHeader('Contact Details'),
              _buildTextField(
                controller: _contactPersonController,
                label: 'Contact Person at Drop Location',
                icon: Icons.person,
                validator: (value) => value?.isEmpty == true
                    ? 'Please enter contact person'
                    : null,
              ),
              _buildTextField(
                controller: _contactNumberController,
                label: 'Contact Number',
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value?.isEmpty == true)
                    return 'Please enter contact number';
                  if (value!.length < 10)
                    return 'Please enter valid contact number';
                  return null;
                },
              ),

              // Transport Preferences Section
              const SizedBox(height: 20),
              _buildSectionHeader('Transport Preferences'),
              DropdownButtonFormField<String>(
                value: _urgency,
                decoration: const InputDecoration(
                  labelText: 'Urgency',
                  prefixIcon: Icon(Icons.speed),
                  border: OutlineInputBorder(),
                ),
                items: ['Normal', 'Urgent', 'Express'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _urgency = newValue!;
                  });
                },
              ),

              // Item Handling Options
              const SizedBox(height: 20),
              _buildSectionHeader('Handling Options'),
              _buildSwitchTile('Fragile Item', Icons.warning, _fragileItem, (
                value,
              ) {
                setState(() {
                  _fragileItem = value;
                });
              }),
              _buildSwitchTile(
                'Insurance Required',
                Icons.security,
                _insuranceRequired,
                (value) {
                  setState(() {
                    _insuranceRequired = value;
                  });
                },
              ),
              _buildSwitchTile(
                'Signature Required on Delivery',
                Icons.edit,
                _signatureRequired,
                (value) {
                  setState(() {
                    _signatureRequired = value;
                  });
                },
              ),

              // Special Instructions
              const SizedBox(height: 16),
              _buildTextField(
                controller: _specialInstructionsController,
                label: 'Special Instructions (Optional)',
                icon: Icons.note,
                maxLines: 3,
              ),

              // Price Estimation
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.calculate, color: Colors.orange[700]),
                        const SizedBox(width: 8),
                        const Text(
                          'Estimated Price',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '₹150 - ₹300',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                    const Text(
                      'Final price will be determined by transporters',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Create Request Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _createTransportRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    'Create Transport Request',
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
          color: Colors.orange[700],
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
        secondary: Icon(icon, color: Colors.orange),
        value: value,
        onChanged: onChanged,
        activeColor: Colors.orange,
      ),
    );
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _pickupLocationController.dispose();
    _dropLocationController.dispose();
    _pickupDateController.dispose();
    _pickupTimeController.dispose();
    _weightController.dispose();
    _dimensionsController.dispose();
    _valueController.dispose();
    _descriptionController.dispose();
    _contactPersonController.dispose();
    _contactNumberController.dispose();
    _specialInstructionsController.dispose();
    super.dispose();
  }
}
