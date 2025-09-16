import 'package:flutter/material.dart';
import 'package:musiconnect/features/auth/models/user_model.dart';
import 'package:musiconnect/features/auth/services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  final UserModel user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _usernameController;
  late TextEditingController _bioController;
  late bool _isBand;
  late String? _bandStatus;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _usernameController = TextEditingController(text: widget.user.username);
    _bioController = TextEditingController(text: widget.user.bio);
    _isBand = widget.user.isBand;
    _bandStatus = widget.user.bandStatus;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _updateProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      Map<String, dynamic> updatedData = {
        'name': _nameController.text.trim(),
        'username': _usernameController.text.trim(),
        'bio': _bioController.text.trim(),
        'isBand': _isBand,
        'bandStatus': _bandStatus,
      };

      try {
        await _authService.updateUserData(widget.user.uid, updatedData);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perfil atualizado com sucesso!')),
        );
        if (!mounted) return;
        Navigator.pop(context); // Go back to profile screen
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao atualizar perfil: $e')),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Perfil'),
        actions: [
          _isLoading
              ? const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : TextButton(
                  onPressed: _updateProfile,
                  child: const Text(
                    'Salvar',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Profile Image Picker (Placeholder)
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundImage: widget.user.profileImageUrl != null
                          ? NetworkImage(widget.user.profileImageUrl!) as ImageProvider
                          : null,
                      child: widget.user.profileImageUrl == null ? const Icon(Icons.person, size: 60) : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: IconButton(
                        icon: const Icon(Icons.camera_alt, color: Colors.blueAccent),
                        onPressed: () {
                          // Implement image picking logic here
                          debugPrint('Pick new profile image');
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24.0),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nome',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val!.isEmpty ? 'O nome não pode ser vazio' : null,
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Nome de Usuário (@apelido)',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val!.isEmpty ? 'O nome de usuário não pode ser vazio' : null,
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _bioController,
                decoration: const InputDecoration(
                  labelText: 'Biografia',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16.0),
              SwitchListTile(
                title: const Text('Sou uma Banda'),
                value: _isBand,
                onChanged: (bool value) {
                  setState(() {
                    _isBand = value;
                  });
                },
              ),
              if (_isBand) // Show band status only if it's a band
                DropdownButtonFormField<String>(
                  initialValue: _bandStatus,
                  decoration: const InputDecoration(
                    labelText: 'Status da Banda',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'in_band', child: Text('Em Banda')),
                    DropdownMenuItem(value: 'available', child: Text('Disponível para Tocar')),
                  ],
                  onChanged: (String? newValue) {
                    setState(() {
                      _bandStatus = newValue;
                    });
                  },
                  validator: (val) => _isBand && val == null ? 'Selecione o status da banda' : null,
                ),
              const SizedBox(height: 24.0),
              ElevatedButton(
                onPressed: _updateProfile,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Salvar Alterações'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
