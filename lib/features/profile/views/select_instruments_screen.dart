import 'package:flutter/material.dart';
import 'package:musiconnect/features/auth/models/user_model.dart';
import 'package:musiconnect/features/auth/services/auth_service.dart'; // Assuming AuthService handles user updates

class SelectInstrumentsScreen extends StatefulWidget {
  final UserModel user;

  const SelectInstrumentsScreen({super.key, required this.user});

  @override
  State<SelectInstrumentsScreen> createState() => _SelectInstrumentsScreenState();
}

class _SelectInstrumentsScreenState extends State<SelectInstrumentsScreen> {
  final AuthService _authService = AuthService();
  late List<String> _selectedInstruments;

  final List<String> _availableInstruments = [
    'Guitarra',
    'Baixo',
    'Bateria',
    'Teclado',
    'Vocal',
    'Violão',
    'Saxofone',
    'Trompete',
    'Violino',
    'Flauta',
    'Bateria Eletrônica',
    'DJ',
    'Outro',
  ];

  @override
  void initState() {
    super.initState();
    _selectedInstruments = List.from(widget.user.instruments);
  }

  void _toggleInstrument(String instrument) {
    setState(() {
      if (_selectedInstruments.contains(instrument)) {
        _selectedInstruments.remove(instrument);
      } else {
        _selectedInstruments.add(instrument);
      }
    });
  }

  Future<void> _saveInstruments() async {
    try {
      // Assuming AuthService has an updateUserData method
      await _authService.updateUserData(
        widget.user.uid,
        {'instruments': _selectedInstruments},
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Instrumentos salvos com sucesso!')),
        );
        Navigator.pop(context, _selectedInstruments); // Return selected instruments
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao salvar instrumentos: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Selecionar Instrumentos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveInstruments,
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: _availableInstruments.length,
        itemBuilder: (context, index) {
          final instrument = _availableInstruments[index];
          final isSelected = _selectedInstruments.contains(instrument);
          return CheckboxListTile(
            title: Text(instrument),
            value: isSelected,
            onChanged: (bool? value) {
              _toggleInstrument(instrument);
            },
          );
        },
      ),
    );
  }
}
