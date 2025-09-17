import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:musiconnect/features/profile/models/profile_model.dart';
import 'package:musiconnect/features/profile/repository/profile_repository.dart';
import 'package:musiconnect/repositories/storage_repository.dart';

class EditProfileScreen extends StatefulWidget {
  final ProfileModel profile;

  const EditProfileScreen({super.key, required this.profile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _aliasController;
  late String _selectedStatus; // Changed to String to hold selected value

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  File? _selectedImage;

  final List<String> _availableStatuses = [
    'Disponível para tocar',
    'Em uma banda',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _aliasController = TextEditingController(text: widget.profile.alias);
    _selectedStatus = widget.profile.status; // Initialize with current status
  }

  @override
  void dispose() {
    _nameController.dispose();
    _aliasController.dispose();
    super.dispose(); // Removed _statusController.dispose()
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate() && !_isLoading) {
      setState(() {
        _isLoading = true;
      });

      try {
        String? newPhotoUrl = widget.profile.photoUrl;

        // 1. Se uma nova imagem foi selecionada, faça o upload primeiro
        if (_selectedImage != null) {
          newPhotoUrl = await StorageRepository().uploadProfileImage(
            uid: widget.profile.uid,
            file: _selectedImage!,
          );
        }

        // 2. Crie o modelo atualizado com a nova URL da foto (se houver) e os dados do formulário
        final updatedProfile = widget.profile.copyWith(
          name: _nameController.text,
          alias: _aliasController.text,
          status: _selectedStatus, // Use selected status
          photoUrl: newPhotoUrl,
        );

        // 3. Atualize os dados no Firestore
        await ProfileRepository().updateProfile(updatedProfile);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Perfil atualizado com sucesso!')),
          );
          Navigator.of(context).pop(updatedProfile); // Volta para a tela de perfil com os dados atualizados
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erro ao atualizar o perfil: ${e.toString()}')),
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
        title: const Text('Editar Perfil'),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.only(right: 16.0),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveProfile,
              tooltip: 'Salvar',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    // Exibe a nova imagem selecionada, se houver. Caso contrário, a imagem antiga.
                    backgroundImage: _selectedImage != null
                        ? FileImage(_selectedImage!)
                        : (widget.profile.photoUrl != null
                            ? NetworkImage(widget.profile.photoUrl!)
                            : null) as ImageProvider?,
                    child: _selectedImage == null && widget.profile.photoUrl == null
                        ? const Icon(Icons.person, size: 60)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: IconButton(
                      icon: const CircleAvatar(
                        radius: 20,
                        child: Icon(Icons.camera_alt, size: 22),
                      ),
                      onPressed: _pickImage,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nome',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, insira um nome.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _aliasController,
                decoration: const InputDecoration(
                  labelText: 'Apelido (@)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, insira um apelido.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Status de Disponibilidade',
                  border: OutlineInputBorder(),
                ),
                items: _availableStatuses.map((String status) {
                  return DropdownMenuItem<String>(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedStatus = newValue!;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, selecione um status.';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
