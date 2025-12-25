import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/session/session_manager.dart';
import '../../core/models/concept.dart';
import '../../core/models/assessment.dart';
import '../../features/assessment/assessment_service.dart';
import '../../core/models/student.dart';

class AssessmentScreen extends StatefulWidget {
  final Concept concept;

  const AssessmentScreen({super.key, required this.concept});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  final AssessmentService _assessmentService = AssessmentService();
  AssessmentAttempt? _attempt;
  bool _isLoading = true;
  int _retryCount = 0;
  int _hintCount = 0;
  String? _studentAnswer;
  String? _hintText;
  AssessmentEvaluation? _evaluation;

  @override
  void initState() {
    super.initState();
    _startAssessment();
  }

  Future<void> _startAssessment() async {
    setState(() => _isLoading = true);
    try {
      final sessionManager = Provider.of<SessionManager>(context, listen: false);
      final student = sessionManager.currentStudent;
      
      if (student == null) {
        throw Exception('No active student session');
      }

      final attempt = await _assessmentService.startAssessment(
        widget.concept.id,
        student,
      );
      
      setState(() {
        _attempt = attempt;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error starting assessment: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _submitAnswer() async {
    if (_attempt == null || _studentAnswer == null || _studentAnswer!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide an answer')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final sessionManager = Provider.of<SessionManager>(context, listen: false);
      final student = sessionManager.currentStudent!;

      final evaluation = await _assessmentService.submitAnswer(
        _attempt!.assessment,
        _studentAnswer,
        student,
        _retryCount,
        _hintCount,
      );

      setState(() {
        _evaluation = evaluation;
        _isLoading = false;
      });

      if (evaluation.result == AssessmentResult.correct) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Correct! Well done!'),
              backgroundColor: Colors.green,
            ),
          );
          // Navigate back after a delay
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              Navigator.pop(context);
            }
          });
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _getHint() async {
    if (_attempt == null) return;

    setState(() => _isLoading = true);
    try {
      final hint = await _assessmentService.getHint(
        _attempt!.assessment,
        _hintCount,
      );
      setState(() {
        _hintText = hint;
        _hintCount++;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _retry() {
    setState(() {
      _retryCount++;
      _studentAnswer = null;
      _evaluation = null;
      _hintText = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assessment'),
      ),
      body: _isLoading && _attempt == null
          ? const Center(child: CircularProgressIndicator())
          : _attempt == null
              ? const Center(child: Text('Assessment not available'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Question
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Question',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _attempt!.assessment.question,
                                style: const TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Hint display
                      if (_hintText != null)
                        Card(
                          color: Colors.blue.shade50,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Hint',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(_hintText!),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      // Answer input
                      if (_evaluation == null || _evaluation!.canRetry)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Your Answer',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                if (_attempt!.assessment.type == AssessmentType.mcq &&
                                    _attempt!.assessment.options != null)
                                  ..._attempt!.assessment.options!.map((option) {
                                    return RadioListTile<String>(
                                      title: Text(option.text),
                                      value: option.id,
                                      groupValue: _studentAnswer,
                                      onChanged: (value) {
                                        setState(() => _studentAnswer = value);
                                      },
                                    );
                                  }).toList()
                                else
                                  TextField(
                                    decoration: const InputDecoration(
                                      labelText: 'Enter your answer',
                                      border: OutlineInputBorder(),
                                    ),
                                    keyboardType: TextInputType.number,
                                    onChanged: (value) {
                                      setState(() => _studentAnswer = value);
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ),
                      // Evaluation result
                      if (_evaluation != null)
                        Card(
                          color: _evaluation!.result == AssessmentResult.correct
                              ? Colors.green.shade50
                              : Colors.red.shade50,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _evaluation!.feedback ?? '',
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                      // Action buttons
                      if (_evaluation == null || _evaluation!.canRetry)
                        Row(
                          children: [
                            if (_evaluation != null && _evaluation!.canRetry)
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _retry,
                                  child: const Text('Retry'),
                                ),
                              ),
                            if (_evaluation != null && _evaluation!.canRetry)
                              const SizedBox(width: 16),
                            if (_evaluation == null || _evaluation!.canGetHint)
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _getHint,
                                  child: const Text('Get Hint'),
                                ),
                              ),
                            if (_evaluation == null || _evaluation!.canRetry)
                              const SizedBox(width: 16),
                            if (_evaluation == null)
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _submitAnswer,
                                  child: const Text('Submit'),
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
    );
  }
}

