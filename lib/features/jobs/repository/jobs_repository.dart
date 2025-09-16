
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:musiconnect/features/jobs/models/job_posting_model.dart';
import 'package:flutter/foundation.dart';

class JobsRepository {
  final FirebaseFirestore _firestore;

  JobsRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // Referência para a coleção de vagas
  CollectionReference get _jobs => _firestore.collection('job_postings');

  /// Cria um novo anúncio de vaga no Firestore
  Future<void> createJobPosting(JobPostingModel job) async {
    try {
      await _jobs.doc(job.id).set(job.toMap());
    } catch (e) {
      debugPrint('Erro ao criar anúncio de vaga: $e');
      rethrow;
    }
  }

  /// Retorna um Stream com a lista de todos os anúncios de vagas
  Stream<List<JobPostingModel>> getJobPostings({
    String? location,
    String? experienceLevel,
    List<String>? genres,
    int? bandSize,
    bool? isAvailable,
  }) {
    Query query = _jobs;

    if (location != null && location.isNotEmpty) {
      query = query.where('location', isEqualTo: location);
    }
    if (experienceLevel != null && experienceLevel.isNotEmpty) {
      query = query.where('experienceLevel', isEqualTo: experienceLevel);
    }
    if (genres != null && genres.isNotEmpty) {
      query = query.where('genres', arrayContainsAny: genres);
    }
    if (bandSize != null) {
      query = query.where('bandSize', isEqualTo: bandSize);
    }
    if (isAvailable != null) {
      query = query.where('isAvailable', isEqualTo: isAvailable);
    }

    return query.orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return JobPostingModel.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }
}
