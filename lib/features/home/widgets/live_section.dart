import 'package:flutter/material.dart';

class LiveSection extends StatelessWidget {
  const LiveSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      color: Colors.red[50],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Lives Ativas',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 150, // Height for live previews
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 3, // Placeholder for active lives
              itemBuilder: (context, index) {
                return Card(
                  margin: const EdgeInsets.only(right: 10),
                  child: Container(
                    width: 120,
                    color: Colors.red[100],
                    child: Center(child: Text('Live ${index + 1}')),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: ElevatedButton.icon(
              onPressed: () {
                // Action to start a new live stream
                debugPrint('Iniciar Live');
              },
              icon: const Icon(Icons.videocam),
              label: const Text('Iniciar Nova Live'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }
}
