import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'homescreen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _vehicleController = TextEditingController();
  final TextEditingController _vehicleNumberController = TextEditingController();
  final TextEditingController _idNumberController = TextEditingController();

  String _selectedIdType = "Aadhaar Card";
  String _selectedGender = "Male";

  File? _profileImage;
  File? _idProofFile;

  /// Pick profile photo
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  /// Pick ID proof (image or PDF)
  Future<void> _pickIdProof() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'png', 'pdf'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _idProofFile = File(result.files.single.path!);
      });
    }
  }

  /// Validators
  String? validateName(String? val) {
    if (val == null || val.isEmpty) return "Enter your name";
    if (!RegExp(r"^[a-zA-Z\s]+$").hasMatch(val)) return "Name must contain only letters";
    return null;
  }

  String? validateEmail(String? val) {
    if (val == null || val.isEmpty) return "Enter your email";
    if (!RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$").hasMatch(val)) return "Enter a valid email";
    return null;
  }

  String? validatePhone(String? val) {
    if (val == null || val.isEmpty) return "Enter your phone number";
    if (!RegExp(r"^[6-9]\d{9}$").hasMatch(val)) return "Enter a valid 10-digit phone number";
    return null;
  }

  String? validateAadhaar(String? val) {
    if (_selectedIdType == "Aadhaar Card") {
      if (val == null || val.isEmpty) return "Enter Aadhaar number";
      if (!RegExp(r"^\d{12}$").hasMatch(val)) return "Enter a valid 12-digit Aadhaar number";
    }
    return null;
  }

  String? validateVehicleNumber(String? val) {
    if (val == null || val.isEmpty) return "Enter vehicle number";
    if (!RegExp(r"^[A-Z]{2}[0-9]{2}[A-Z]{1,2}[0-9]{4}$").hasMatch(val.toUpperCase())) {
      return "Enter a valid vehicle number (e.g. MH12AB1234)";
    }
    return null;
  }

  /// Save user details
  Future<void> _saveUser() async {
    if (_formKey.currentState!.validate()) {
      if (_profileImage == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please upload a profile photo")),
        );
        return;
      }
      if (_idProofFile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please upload ID proof")),
        );
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("name", _nameController.text);
      await prefs.setString("email", _emailController.text);
      await prefs.setString("phone", _phoneController.text);
      await prefs.setString("gender", _selectedGender);
      await prefs.setString("idType", _selectedIdType);
      await prefs.setString("idNumber", _idNumberController.text);
      await prefs.setString("vehicle", _vehicleController.text);
      await prefs.setString("vehicleNumber", _vehicleNumberController.text);
      await prefs.setString("profileImagePath", _profileImage!.path);
      await prefs.setString("idProofPath", _idProofFile!.path);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 50),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile avatar
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.blue.shade100,
                backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                child: _profileImage == null ? const Icon(Icons.person_add, size: 40, color: Colors.blue) : null,
              ),
            ),
            const SizedBox(height: 30),

            Form(
              key: _formKey,
              child: Column(
                children: [
                  // Name
                  _buildTextField(_nameController, "Full Name", validateName, Icons.person),
                  const SizedBox(height: 15),
                  // Email
                  _buildTextField(_emailController, "Email or Username", validateEmail, Icons.email),
                  const SizedBox(height: 15),
                  // Phone
                  _buildTextField(_phoneController, "Phone Number", validatePhone, Icons.phone),
                  const SizedBox(height: 15),

                  // Gender Dropdown
                  DropdownButtonFormField<String>(
                    value: _selectedGender,
                    decoration: InputDecoration(
                      labelText: "Select Gender",
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                    items: ["Male", "Female", "Other"]
                        .map((gender) => DropdownMenuItem(value: gender, child: Text(gender)))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedGender = val!),
                  ),
                  const SizedBox(height: 15),

                  // ID Type Dropdown
                  DropdownButtonFormField<String>(
                    value: _selectedIdType,
                    decoration: InputDecoration(
                      labelText: "Select ID Type",
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                    items: ["Aadhaar Card", "Driving License"]
                        .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedIdType = val!),
                  ),
                  const SizedBox(height: 15),

                  // ID Number
                  _buildTextField(
                    _idNumberController,
                    _selectedIdType == "Aadhaar Card" ? "Aadhaar Number" : "Driving License Number",
                    validateAadhaar,
                    Icons.credit_card,
                  ),
                  const SizedBox(height: 15),
                  // Vehicle Type
                  _buildTextField(_vehicleController, "Vehicle Type", (val) => val!.isEmpty ? "Enter vehicle type" : null, Icons.directions_car),
                  const SizedBox(height: 15),
                  // Vehicle Number
                  _buildTextField(_vehicleNumberController, "Vehicle Number", validateVehicleNumber, Icons.confirmation_number),
                  const SizedBox(height: 15),

                  // ID Proof Upload
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _idProofFile != null ? "ID Proof: ${_idProofFile!.path.split('/').last}" : "Upload ID Proof",
                          style: TextStyle(color: Colors.grey.shade700),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.upload_file, color: Colors.blue),
                        onPressed: _pickIdProof,
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // Register button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveUser,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text("Register", style: TextStyle(fontSize: 18, color: Colors.white)),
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

  Widget _buildTextField(TextEditingController controller, String label, String? Function(String?) validator, IconData icon) {
    return TextFormField(
      controller: controller,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.grey.shade100,
        prefixIcon: Icon(icon, color: Colors.blue),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }
}
