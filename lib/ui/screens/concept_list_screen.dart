import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/session/session_manager.dart';
import '../../core/models/chapter.dart';
import '../../core/models/concept.dart';
import '../../features/curriculum/curriculum_service.dart';
import 'lesson_screen.dart';

class ConceptListScreen extends StatefulWidget {
  final Chapter chapter;

  const ConceptListScreen({super.key, required this.chapter});

  @override
  State<ConceptListScreen> createState() => _ConceptListScreenState();
}

class _ConceptListScreenState extends State<ConceptListScreen> {
  final CurriculumService _curriculumService = CurriculumService();
  List<Concept> _concepts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConcepts();
  }

  Future<void> _loadConcepts() async {
    setState(() => _isLoading = true);
    try {
      final concepts = await _curriculumService.getConceptsByChapter(widget.chapter.id);
      setState(() {
        _concepts = concepts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading concepts: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chapter.title),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _concepts.isEmpty
              ? const Center(child: Text('No concepts available'))
              : ListView.builder(
                  itemCount: _concepts.length,
                  itemBuilder: (context, index) {
                    final concept = _concepts[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: ListTile(
                        title: Text('Concept ${index + 1}'),
                        subtitle: Text(
                          'Difficulty: ${concept.difficultyLevel} | '
                          'Prerequisites: ${concept.prerequisites.length}',
                        ),
                        trailing: const Icon(Icons.arrow_forward),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LessonScreen(concept: concept),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}

