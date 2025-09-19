import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shareway/registerscreen.dart';
import 'package:shareway/createride.dart';
import 'package:shareway/joinride.dart';
import 'package:shareway/transportgood.dart';
import 'package:shareway/receivegood.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  String name = "";
  String email = "";
  String phone = "";
  String gender = "";
  String vehicleType = "";
  String vehicleNumber = "";
  File? profileImage;
  File? idProofFile;

  @override
  void initState() {
    super.initState();
    _loadUserDetails();
  }

  Future<void> _loadUserDetails() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      name = prefs.getString("name") ?? "";
      email = prefs.getString("email") ?? "";
      phone = prefs.getString("phone") ?? "";
      gender = prefs.getString("gender") ?? "";
      vehicleType = prefs.getString("vehicle") ?? "";
      vehicleNumber = prefs.getString("vehicleNumber") ?? "";
      final profilePath = prefs.getString("profileImagePath");
      final idProofPath = prefs.getString("idProofPath");
      if (profilePath != null) profileImage = File(profilePath);
      if (idProofPath != null) idProofFile = File(idProofPath);
    });
  }

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => RegisterScreen()),
      );
    }
  }

  Widget _buildDashboardButton({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        width: 120,
        margin: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 40),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: const EdgeInsets.all(0),
        children: [
          UserAccountsDrawerHeader(
            currentAccountPicture: CircleAvatar(
              backgroundImage: profileImage != null
                  ? FileImage(profileImage!)
                  : null,
              child: profileImage == null
                  ? const Icon(Icons.person, size: 60)
                  : null,
            ),
            accountName: Text(name.isNotEmpty ? name : "Guest User"),
            accountEmail: Text(email.isNotEmpty ? email : "No Email"),
            decoration: const BoxDecoration(color: Colors.blue),
          ),
          ListTile(
            leading: const Icon(Icons.phone),
            title: Text("Phone: $phone"),
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: Text("Gender: $gender"),
          ),
          ListTile(
            leading: const Icon(Icons.directions_car),
            title: Text("Vehicle: $vehicleType \n$vehicleNumber"),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout"),
            onTap: () => _logout(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Home")),
      drawer: _buildDrawer(context),
      body: Column(
        children: [
          // 🔹 Header Banner
          Container(
            width: double.infinity,
            height: 280,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/hands.png"), // your banner
                fit: BoxFit.fill,
              ),
            ),
          ),

          // 🔹 Curved Container for Dashboard + Tagline
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // 🔹 Tagline
                  Column(
                    children: [
                      Text(
                        "One vibe, one ride, one nation",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade700,
                          letterSpacing: 1.2,
                          shadows: const [
                            Shadow(
                              color: Colors.black26,
                              offset: Offset(1, 1),
                              blurRadius: 2,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "#TogetherForGreenIndia",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.green.shade400,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 7),

                  // 🔹 Grid Buttons
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      padding: const EdgeInsets.all(40),
                      children: [
                        _buildDashboardButton(
                          title: "Create Ride",
                          icon: Icons.add_road,
                          color: Colors.green,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CreateRidePage(),
                              ),
                            );
                          },
                        ),
                        _buildDashboardButton(
                          title: "Join Ride",
                          icon: Icons.directions_car,
                          color: Colors.blue,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const JoinRidePage(),
                              ),
                            );
                          },
                        ),
                        _buildDashboardButton(
                          title: "Transport Goods",
                          icon: Icons.local_shipping,
                          color: Colors.orange,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const TransportGoodsPage(),
                              ),
                            );
                          },
                        ),
                        _buildDashboardButton(
                          title: "Receive Goods",
                          icon: Icons.inventory,
                          color: Colors.purple,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ReceiveGoodsPage(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
