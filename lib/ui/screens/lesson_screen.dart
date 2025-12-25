import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/session/session_manager.dart';
import '../../core/models/concept.dart';
import '../../features/lessons/lesson_service.dart';
import '../../core/models/lesson.dart';
import 'assessment_screen.dart';

class LessonScreen extends StatefulWidget {
  final Concept concept;

  const LessonScreen({super.key, required this.concept});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  final LessonService _lessonService = LessonService();
  LessonPayload? _lessonPayload;
  bool _isLoading = true;
  bool _showSimplified = false;

  @override
  void initState() {
    super.initState();
    _loadLesson();
  }

  Future<void> _loadLesson() async {
    setState(() => _isLoading = true);
    try {
      final sessionManager = Provider.of<SessionManager>(context, listen: false);
      final student = sessionManager.currentStudent;
      
      if (student == null) {
        throw Exception('No active student session');
      }

      final payload = await _lessonService.loadLesson(widget.concept.id, student);
      setState(() {
        _lessonPayload = payload;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading lesson: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessionManager = Provider.of<SessionManager>(context);
    final student = sessionManager.currentStudent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lesson'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _lessonPayload == null || student == null
              ? const Center(child: Text('Lesson not available'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Prerequisite warning
                      if (_lessonPayload!.hasPrerequisites &&
                          _lessonPayload!.missingPrerequisites != null)
                        Card(
                          color: Colors.orange.shade50,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Prerequisite Notice',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'This concept requires prerequisite knowledge. '
                                  'Consider reviewing prerequisites first.',
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      // Language toggle
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            icon: Icon(_showSimplified ? Icons.lightbulb : Icons.lightbulb_outline),
                            label: Text(_showSimplified ? 'Show Full' : 'Simplify'),
                            onPressed: () {
                              setState(() => _showSimplified = !_showSimplified);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Lesson content
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Explanation',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _getLessonText(_lessonPayload!.lesson, student, _showSimplified),
                                style: const TextStyle(fontSize: 16, height: 1.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Start assessment button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AssessmentScreen(concept: widget.concept),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('Start Assessment'),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  String _getLessonText(Lesson lesson, student, bool simplified) {
    final variant = simplified
        ? _lessonService.getSimplifiedVariant(lesson, student.preferredLanguage)
        : _lessonService.getLessonVariant(lesson, student);
    
    return variant?.explanation ?? 'Content not available';
  }
}

