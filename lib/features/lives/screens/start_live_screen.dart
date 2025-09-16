import 'package:flutter/material.dart';
import 'package:musiconnect/features/lives/repository/live_stream_repository.dart';

class StartLiveScreen extends StatefulWidget {
  const StartLiveScreen({super.key});

  @override
  State<StartLiveScreen> createState() => _StartLiveScreenState();
}

class _StartLiveScreenState extends State<StartLiveScreen> {
  final TextEditingController _titleController = TextEditingController();
  String _audienceType = 'global'; // Default to global
  final LiveStreamRepository _liveStreamRepository = LiveStreamRepository();
  bool _isLoading = false;

  void _startLiveStream() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title for your live stream.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    String result = await _liveStreamRepository.startLiveStream(
      _titleController.text,
      _audienceType,
    );

    setState(() {
      _isLoading = false;
    });

    if (!mounted) return;

    if (result == 'success') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Live stream started successfully!')),
      );
      Navigator.pop(context); // Go back to previous screen
      // TODO: Navigate to LiveViewerScreen for the host
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to start live stream: $result')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Start a Live Stream'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Live Stream Title',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Audience:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      Radio<String>(
                        value: 'global',
                        // ignore: deprecated_member_use
                        groupValue: _audienceType,
                        // ignore: deprecated_member_use
                        onChanged: (value) {
                          setState(() {
                            _audienceType = value!;
                          });
                        },
                      ),
                      const Text('Global (Anyone can watch)'),
                    ],
                  ),
                  Row(
                    children: [
                      Radio<String>(
                        value: 'friends_only',
                        // ignore: deprecated_member_use
                        groupValue: _audienceType,
                        // ignore: deprecated_member_use
                        onChanged: (value) {
                          setState(() {
                            _audienceType = value!;
                          });
                        },
                      ),
                      const Text('Friends Only'),
                    ],
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: _startLiveStream,
                    child: const Text('Go Live!'),
                  ),
                ],
              ),
            ),
    );
  }
}