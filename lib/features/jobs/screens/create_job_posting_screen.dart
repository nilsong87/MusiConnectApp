
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:musiconnect/features/jobs/models/job_posting_model.dart';
import 'package:musiconnect/features/jobs/repository/jobs_repository.dart';
import 'package:uuid/uuid.dart';

class CreateJobPostingScreen extends StatefulWidget {
  const CreateJobPostingScreen({super.key});

  @override
  State<CreateJobPostingScreen> createState() => _CreateJobPostingScreenState();
}

class _CreateJobPostingScreenState extends State<CreateJobPostingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isLoading = false;

  JobType _selectedType = JobType.bandSeeking;
  final List<String> _selectedRoles = [];

  final List<String> _availableRoles = [
    'vocal', 'backvocal', 'guitarra', 'violão', 
    'contrabaixo', 'bateria', 'tecladista', 
    'sopro', 'percussão'
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Você precisa estar logado para criar um anúncio.')),
      );
      return;
    }

    if (_formKey.currentState!.validate() && !_isLoading) {
      if (_selectedRoles.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor, selecione pelo menos uma função.')),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        final newJob = JobPostingModel(
          id: const Uuid().v4(),
          authorUid: user.uid,
          authorName: user.displayName ?? 'Usuário Anônimo', // Ou buscar do seu perfil de usuário
          authorPhotoUrl: user.photoURL,
          title: _titleController.text,
          description: _descriptionController.text,
          type: _selectedType,
          roles: _selectedRoles,
          createdAt: Timestamp.now(),
        );

        await JobsRepository().createJobPosting(newJob);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Anúncio publicado com sucesso!')),
          );
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erro ao publicar anúncio: ${e.toString()}')),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Anunciar Vaga'),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(12.0),
              child: Center(child: CircularProgressIndicator(color: Colors.white,)),
            )
          else
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _submitForm,
              tooltip: 'Publicar',
            )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Eu sou...', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SegmentedButton<JobType>(
                segments: const [
                  ButtonSegment(value: JobType.bandSeeking, label: Text('Banda procurando')),
                  ButtonSegment(value: JobType.musicianAvailable, label: Text('Músico disponível')),
                ],
                selected: {_selectedType},
                onSelectionChanged: (newSelection) {
                  setState(() {
                    _selectedType = newSelection.first;
                  });
                },
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Título do Anúncio'),
                validator: (value) => value!.isEmpty ? 'Por favor, insira um título' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Descrição Detalhada'),
                maxLines: 5,
                validator: (value) => value!.isEmpty ? 'Por favor, insira uma descrição' : null,
              ),
              const SizedBox(height: 24),
              const Text('Função(ões)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8.0,
                children: _availableRoles.map((role) {
                  return FilterChip(
                    label: Text(role),
                    selected: _selectedRoles.contains(role),
                    onSelected: (isSelected) {
                      setState(() {
                        if (isSelected) {
                          _selectedRoles.add(role);
                        } else {
                          _selectedRoles.remove(role);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
