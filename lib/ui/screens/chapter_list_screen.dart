import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/session/session_manager.dart';
import '../../features/curriculum/curriculum_service.dart';
import '../../core/models/chapter.dart';
import 'concept_list_screen.dart';

class ChapterListScreen extends StatefulWidget {
  const ChapterListScreen({super.key});

  @override
  State<ChapterListScreen> createState() => _ChapterListScreenState();
}

class _ChapterListScreenState extends State<ChapterListScreen> {
  final CurriculumService _curriculumService = CurriculumService();
  List<Chapter> _chapters = [];
  bool _isLoading = true;
  String _selectedSubject = 'mathematics';
  int _selectedGrade = 8;

  @override
  void initState() {
    super.initState();
    _loadChapters();
  }

  Future<void> _loadChapters() async {
    setState(() => _isLoading = true);
    try {
      final chapters = await _curriculumService.getChapters(
        subject: _selectedSubject,
        grade: _selectedGrade,
      );
      setState(() {
        _chapters = chapters;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading chapters: ${e.toString()}')),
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
        title: const Text('Chapters'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await sessionManager.endSession();
              if (mounted) {
                Navigator.pushReplacementNamed(context, '/');
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Subject and Grade selector
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButton<String>(
                    value: _selectedSubject,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(value: 'mathematics', child: Text('Mathematics')),
                      DropdownMenuItem(value: 'science', child: Text('Science')),
                      DropdownMenuItem(value: 'english', child: Text('English')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedSubject = value);
                        _loadChapters();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButton<int>(
                    value: _selectedGrade,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(value: 8, child: Text('Grade 8')),
                      DropdownMenuItem(value: 9, child: Text('Grade 9')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedGrade = value);
                        _loadChapters();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          // Chapter list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _chapters.isEmpty
                    ? const Center(child: Text('No chapters available'))
                    : ListView.builder(
                        itemCount: _chapters.length,
                        itemBuilder: (context, index) {
                          final chapter = _chapters[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: ListTile(
                              title: Text(chapter.title),
                              subtitle: Text('${chapter.subject} - Grade ${chapter.grade}'),
                              trailing: const Icon(Icons.arrow_forward),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ConceptListScreen(chapter: chapter),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

