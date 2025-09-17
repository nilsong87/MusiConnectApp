import 'package:flutter/material.dart';
import 'dart:async';
import 'package:cloud_functions/cloud_functions.dart';

enum ReportReason {
  hateSpeech,
  nudity,
  spam,
  harassment,
  violence,
  other,
}

class ReportContentDialog extends StatefulWidget {
  final String contentId;
  final String contentType; // e.g., 'post', 'comment', 'profile', 'group'

  const ReportContentDialog({
    super.key,
    required this.contentId,
    required this.contentType,
  });

  @override
  State<ReportContentDialog> createState() => _ReportContentDialogState();
}

class _ReportContentDialogState extends State<ReportContentDialog> {
  ReportReason? _selectedReason;
  final TextEditingController _otherReasonController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _otherReasonController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    if (_selectedReason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecione um motivo para a denúncia.')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    String reasonText = _selectedReason == ReportReason.other
        ? 'Outro: ${_otherReasonController.text}'
        : _selectedReason!.toString().split('.').last;

    try {
      final HttpsCallable callable = FirebaseFunctions.instance.httpsCallable('reportContent');
      final result = await callable.call<Map<String, dynamic>>({
        'contentId': widget.contentId,
        'contentType': widget.contentType,
        'reason': reasonText,
      });

      if (result.data['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Conteúdo denunciado com sucesso!')),
          );
          Navigator.of(context).pop(true); // Pop with true to indicate success
        }
      } else {
        throw Exception(result.data['message'] ?? 'Falha ao denunciar conteúdo.');
      }
    } on FirebaseFunctionsException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao denunciar: ${e.message}')),
        );
      }
      // print('FirebaseFunctionsException: ${e.code} - ${e.message}');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro inesperado ao denunciar: ${e.toString()}')),
        );
      }
      // print('Unexpected error: ${e.toString()}');
    }

    setState(() {
      _isSubmitting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Denunciar Conteúdo Impróprio'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Por favor, selecione o motivo da denúncia:'),
            ...ReportReason.values.map((reason) {
              String reasonDisplay;
              switch (reason) {
                case ReportReason.hateSpeech:
                  reasonDisplay = 'Discurso de Ódio';
                  break;
                case ReportReason.nudity:
                  reasonDisplay = 'Nudez ou Conteúdo Sexual';
                  break;
                case ReportReason.spam:
                  reasonDisplay = 'Spam ou Enganoso';
                  break;
                case ReportReason.harassment: 
                  reasonDisplay = 'Assédio ou Bullying';
                  break;
                case ReportReason.violence:
                  reasonDisplay = 'Violência ou Ameaças';
                  break;
                case ReportReason.other:
                  reasonDisplay = 'Outro (especifique)';
                  break;
              }
              return RadioListTile<ReportReason>(
                title: Text(reasonDisplay),
                value: reason,
                groupValue: _selectedReason,
                onChanged: (ReportReason? value) {
                  setState(() {
                    _selectedReason = value;
                  });
                },
              );
            }),
            if (_selectedReason == ReportReason.other)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: TextField(
                  controller: _otherReasonController,
                  decoration: const InputDecoration(
                    hintText: 'Descreva o motivo...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false), // Pop with false to indicate cancellation
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submitReport,
          child: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Text('Denunciar'),
        ),
      ],
    );
  }
}