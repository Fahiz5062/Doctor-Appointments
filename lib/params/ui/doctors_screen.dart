import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _filteredDoctors = [];

  Future<void> searchDoctorBySpecialist(String query) async {
    if (query.isEmpty) {
      setState(() => _filteredDoctors = []);
      return;
    }

    final snapshot = await FirebaseFirestore.instance
        .collection('doctors')
        .where('specialist', isGreaterThanOrEqualTo: query)
        .where('specialist', isLessThanOrEqualTo: '$query\uf8ff')
        .get();

    final doctors = snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();

    setState(() {
      _filteredDoctors = List<Map<String, dynamic>>.from(doctors);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                "Searching Doctor by Specialist",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              SizedBox(
                height: 50,
                width: double.infinity,
                child: Card(
                  elevation: 2,
                  child: TextField(
                    controller: _searchController,
                    onSubmitted: (value) {
                      searchDoctorBySpecialist(value.trim());
                    },
                    decoration: InputDecoration(
                      hintText: "Search by Specialist...",
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.search),
                        onPressed: () {
                          searchDoctorBySpecialist(_searchController.text.trim());
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              if (_filteredDoctors.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Search Results",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    ..._filteredDoctors.map((doctor) {
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundImage: doctor['imageUrl'] != null
                                ? NetworkImage(doctor['imageUrl'])
                                : const AssetImage("assets/images/doctor1.jpg") as ImageProvider,
                            radius: 30,
                          ),
                          title: Text(doctor['name'] ?? "Unknown"),
                          subtitle: Text("Specialist: ${doctor['specialist']}"),
                        ),
                      );
                    }).toList(),
                  ],
                )

              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Active now",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 100,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: 10,
                        itemBuilder: (context, index) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10.0),
                            child: Column(
                              children: [
                                CircleAvatar(
                                  backgroundImage:
                                      AssetImage("assets/images/doctor1.jpg"),
                                  radius: 40,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
