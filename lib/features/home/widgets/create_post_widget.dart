import 'package:flutter/material.dart';

class CreatePostWidget extends StatelessWidget {
  const CreatePostWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    // Placeholder for user's profile picture
                    radius: 20,
                    child: Icon(Icons.person),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        // Navigate to post creation screen
                        debugPrint('Abrir tela de criação de post');
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: const Text('O que você está pensando, músico?', style: TextStyle(color: Colors.grey)),
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 20, thickness: 1),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      debugPrint('Adicionar Foto');
                    },
                    icon: const Icon(Icons.photo_library, color: Colors.green),
                    label: const Text('Foto'),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      debugPrint('Adicionar Vídeo');
                    },
                    icon: const Icon(Icons.videocam, color: Colors.red),
                    label: const Text('Vídeo'),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      debugPrint('Adicionar Música');
                    },
                    icon: const Icon(Icons.music_note, color: Colors.purple),
                    label: const Text('Música'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
