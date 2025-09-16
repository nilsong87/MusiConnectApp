import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:musiconnect/features/profile/screens/user_profile_screen.dart'; // To view user profiles

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedSearchType = 'musicians'; // 'musicians' or 'jobs'
  final List<String> _selectedInstruments = [];

  final List<String> _allInstruments = [
    'Vocal', 'Backvocal', 'Guitarra', 'Violão', 'Contrabaixo',
    'Bateria', 'Tecladista', 'Sopro', 'Percussão'
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search by name or keyword',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ChoiceChip(
                label: const Text('Musicians'),
                selected: _selectedSearchType == 'musicians',
                onSelected: (selected) {
                  setState(() {
                    _selectedSearchType = 'musicians';
                  });
                },
              ),
              const SizedBox(width: 10),
              ChoiceChip(
                label: const Text('Job Openings'),
                selected: _selectedSearchType == 'jobs',
                onSelected: (selected) {
                  setState(() {
                    _selectedSearchType = 'jobs';
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Instrument filters
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Wrap(
              spacing: 8.0,
              children: _allInstruments.map((instrument) {
                final isSelected = _selectedInstruments.contains(instrument);
                return FilterChip(
                  label: Text(instrument),
                  selected: isSelected,
                  onSelected: (bool selected) {
                    setState(() {
                      if (selected) {
                        _selectedInstruments.add(instrument);
                      } else {
                        _selectedInstruments.remove(instrument);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _buildSearchStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No results found.'));
                }

                return ListView.builder(
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final doc = snapshot.data!.docs[index];
                    if (_selectedSearchType == 'musicians') {
                      // Display musician profile
                      final userData = doc.data() as Map<String, dynamic>;
                      return ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(userData['username'] ?? 'No username'),
                        subtitle: Text(userData['email'] ?? 'No email'),
                        onTap: () {
                          Navigator.of(context).push(MaterialPageRoute(
                            builder: (ctx) => UserProfileScreen(userId: doc.id),
                          ));
                        },
                      );
                    } else {
                      // Display job opening
                      final jobData = doc.data() as Map<String, dynamic>;
                      return ListTile(
                        title: Text(jobData['title'] ?? 'No Title'),
                        subtitle: Text(jobData['description'] ?? 'No Description'),
                        // You might want to navigate to a JobDetailsScreen here
                      );
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Stream<QuerySnapshot> _buildSearchStream() {
    if (_selectedSearchType == 'musicians') {
      Query query = FirebaseFirestore.instance.collection('users').where('userType', isEqualTo: 'musician');
      if (_searchQuery.isNotEmpty) {
        query = query.where('username', isGreaterThanOrEqualTo: _searchQuery).where('username', isLessThanOrEqualTo: '$_searchQuery\uf8ff');
      }
      if (_selectedInstruments.isNotEmpty) {
        query = query.where('instruments', arrayContainsAny: _selectedInstruments);
      }
      return query.snapshots();
    } else {
      Query query = FirebaseFirestore.instance.collection('job_openings');
      if (_searchQuery.isNotEmpty) {
        query = query.where('title', isGreaterThanOrEqualTo: _searchQuery).where('title', isLessThanOrEqualTo: '$_searchQuery\uf8ff');
      }
      if (_selectedInstruments.isNotEmpty) {
        query = query.where('requiredInstruments', arrayContainsAny: _selectedInstruments);
      }
      return query.snapshots();
    }
  }
}
