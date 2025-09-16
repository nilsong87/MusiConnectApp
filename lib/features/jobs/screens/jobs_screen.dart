import 'package:flutter/material.dart';
import 'package:musiconnect/features/jobs/models/job_posting_model.dart';
import 'package:musiconnect/features/jobs/repository/jobs_repository.dart';
import 'package:musiconnect/features/jobs/screens/create_job_posting_screen.dart';

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  final JobsRepository _jobsRepository = JobsRepository();
  List<String> _selectedRoles = [];

  void _showFilterDialog() async {
    final availableRoles = ['vocal', 'backvocal', 'guitarra', 'violão', 'contrabaixo', 'bateria', 'tecladista', 'sopro', 'percussão'];
    final selected = await showDialog<List<String>>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Filtrar por Função'),
          content: StatefulBuilder(
            builder: (context, setState) {
              return Wrap(
                spacing: 8.0,
                children: availableRoles.map((role) {
                  final isSelected = _selectedRoles.contains(role);
                  return FilterChip(
                    label: Text(role),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedRoles.add(role);
                        } else {
                          _selectedRoles.remove(role);
                        }
                      });
                    },
                  );
                }).toList(),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(_selectedRoles),
              child: const Text('Aplicar'),
            ),
          ],
        );
      },
    );

    if (selected != null) {
      setState(() {
        _selectedRoles = selected;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Vagas'),
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: _showFilterDialog,
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Bandas Procurando'),
              Tab(text: 'Músicos Disponíveis'),
            ],
          ),
        ),
        body: StreamBuilder<List<JobPostingModel>>(
          stream: _jobsRepository.getJobPostings(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Erro: ${snapshot.error}'));
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('Nenhum anúncio encontrado.'));
            }

            var allJobs = snapshot.data!;

            if (_selectedRoles.isNotEmpty) {
              allJobs = allJobs.where((job) {
                return _selectedRoles.any((role) => job.roles.contains(role));
              }).toList();
            }

            final bandsSeeking = allJobs.where((job) => job.type == JobType.bandSeeking).toList();
            final musiciansAvailable = allJobs.where((job) => job.type == JobType.musicianAvailable).toList();

            return TabBarView(
              children: [
                _buildJobsList(bandsSeeking),
                _buildJobsList(musiciansAvailable),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (ctx) => const CreateJobPostingScreen()),
            );
          },
          tooltip: 'Anunciar Vaga',
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildJobsList(List<JobPostingModel> jobs) {
    if (jobs.isEmpty) {
      return const Center(child: Text('Nenhum anúncio deste tipo.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80), // Espaço para o FAB não cobrir o último item
      itemCount: jobs.length,
      itemBuilder: (context, index) {
        final job = jobs[index];
        return _JobPostingCard(job: job);
      },
    );
  }
}

// Widget para o card de cada vaga
class _JobPostingCard extends StatelessWidget {
  final JobPostingModel job;

  const _JobPostingCard({required this.job});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: job.authorPhotoUrl != null && job.authorPhotoUrl!.isNotEmpty
              ? NetworkImage(job.authorPhotoUrl!)
              : null,
          child: job.authorPhotoUrl == null || job.authorPhotoUrl!.isEmpty
              ? const Icon(Icons.music_note)
              : null,
        ),
        title: Text(job.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(job.authorName, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (job.roles.isNotEmpty)
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: job.roles.map((role) => Chip(label: Text(role))).toList(),
              ),
          ],
        ),
        onTap: () {
          // TODO: Navegar para a tela de detalhes da vaga
        },
      ),
    );
  }
}
