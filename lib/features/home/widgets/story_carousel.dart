import 'package:flutter/material.dart';

class StoryCarousel extends StatelessWidget {
  const StoryCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      color: Colors.grey[100],
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 10, // Placeholder for number of stories
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.blueGrey,
                  child: Text('S${index + 1}', style: const TextStyle(color: Colors.white)),
                ),
                const SizedBox(height: 4),
                Text('Story ${index + 1}'),
              ],
            ),
          );
        },
      ),
    );
  }
}
