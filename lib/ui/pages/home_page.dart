import 'package:flutter/material.dart';
import '../services/appointments_service.dart';
import 'appointment_page.dart';
import 'appointment_list_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AppointmentService _appointmentService = AppointmentService();
  int _currentIndex = 0;

  String searchQuery = ""; //   search filter

  final List<Map<String, String>> doctors = [
    {"name": "Dr. Ataur Rahman", "specialist": "Cardiologist", "image": "assets/images/doc1.jpg"},
    {"name": "Dr. Rokibul Alam", "specialist": "Neurologist", "image": "assets/images/doc2.jpg"},
    {"name": "Dr. Ahmed Khan", "specialist": "Dentist", "image": "assets/images/doc3.jpg"},
    {"name": "Dr. Mariya", "specialist": "Dentist", "image": "assets/images/doc4.jpg"},
    {"name": "Dr. Rajdeep Dey", "specialist": "Dermatologist", "image": "assets/images/doc5.jpg"},
    {"name": "Dr. Ar Rohim", "specialist": "Medicine", "image": "assets/images/doc6.jpg"},
  ];

  @override
  Widget build(BuildContext context) {
    // 🔹 filter doctors by search query
    final filteredDoctors = doctors
        .where((doc) => doc["name"]!
        .toLowerCase()
        .contains(searchQuery.toLowerCase()))
        .toList();

    final pages = [
      _buildDoctorPage(filteredDoctors),
      AppointmentListPage(userId: "testUser123"),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        elevation: 0,
        title: const Text("Your Doctor"),
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: "Appointments"),
        ],
      ),
    );
  }

  Widget _buildDoctorPage(List<Map<String, String>> doctorList) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Find your doctor",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          // 🔹 Search bar
          TextField(
            onChanged: (val) => setState(() => searchQuery = val),
            decoration: InputDecoration(
              hintText: "Search doctor...",
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
            ),
          ),
          const SizedBox(height: 20),
          // 🔹 Categories
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const [
              _CategoryItem(icon: Icons.favorite, label: "Heart"),
              _CategoryItem(icon: Icons.child_care, label: "Teeth"),
              _CategoryItem(icon: Icons.medical_services, label: "Stomach"),
              _CategoryItem(icon: Icons.health_and_safety, label: "Brain"),
            ],
          ),
          const SizedBox(height: 20),
          const Text("Top Doctors",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          ListView.builder(
            itemCount: doctorList.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final doc = doctorList[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: CircleAvatar(
                    radius: 30,
                    backgroundImage: AssetImage(doc["image"]!),
                  ),
                  title: Text(doc["name"]!),
                  subtitle: Text(doc["specialist"]!),
                  trailing: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AppointmentPage(
                            doctorName: doc["name"]!,
                            specialist: doc["specialist"]!,
                          ),
                        ),
                      );
                    },
                    child: const Text("Book"),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final IconData icon;
  final String label;
  const _CategoryItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: Colors.blue.shade100,
          child: Icon(icon, color: Colors.blue, size: 28),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 14)),
      ],
    );
  }
}
