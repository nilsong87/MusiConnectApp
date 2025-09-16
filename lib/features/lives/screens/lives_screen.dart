import 'package:flutter/material.dart';
import 'package:musiconnect/features/lives/repository/live_stream_repository.dart';
import 'package:musiconnect/features/lives/models/live_stream_model.dart' as model;
import 'package:musiconnect/features/lives/screens/start_live_screen.dart';
import 'package:musiconnect/features/lives/screens/live_viewer_screen.dart';

class LivesScreen extends StatelessWidget {
  const LivesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LiveStreamRepository liveStreamRepository = LiveStreamRepository();

    return Scaffold(
      appBar: AppBar(
        title: const Text('LIVES'),
      ),
      body: StreamBuilder<List<model.LiveStream>>(
        stream: liveStreamRepository.getActiveLiveStreams(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No live streams active. Be the first to go live!'));
          }

          final liveStreams = snapshot.data!;

          return ListView.builder(
            itemCount: liveStreams.length,
            itemBuilder: (context, index) {
              final liveStream = liveStreams[index];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.live_tv)),
                title: Text(liveStream.title),
                subtitle: Text('Host: ${liveStream.hostName} - Viewers: ${liveStream.viewerCount}'),
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (ctx) => LiveViewerScreen(liveStreamId: liveStream.id),
                  ));
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (ctx) => const StartLiveScreen(),
          ));
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}