import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/app.dart';

class CourseDetailScreen extends StatefulWidget {
  const CourseDetailScreen({super.key});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen>
    with SingleTickerProviderStateMixin {
  late Map<String, Object?> course;
  late TabController _tab;
  final Set<int> _completedLessons = {};
  final Map<int, int> _answers = {}; // qIndex -> selected option index
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final extra = GoRouterState.of(context).extra;
    if (extra is Map<String, Object?>) {
      course = extra;
    } else {
      course = {
        'id': 'demo',
        'title': 'Sample Course',
        'category': 'General',
        'level': 'Beginner',
        'description': 'Demo description',
        'lessons': const [
          {'title': 'Intro', 'minutes': 2},
        ],
        'quiz': const [
          {
            'q': 'Demo question?',
            'options': ['A', 'B'],
            'answerIndex': 0,
          }
        ],
      };
    }

    final title = (course['title'] ?? 'Course') as String;

    return AppScaffold(
      title: title,
      body: Column(
        children: [
          _header(context),
          TabBar(
            controller: _tab,
            tabs: const [Tab(text: 'Lessons'), Tab(text: 'Quiz')],
          ),
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                _lessonsTab(),
                _quizTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final cat = (course['category'] ?? '') as String;
    final level = (course['level'] ?? '') as String;
    final desc = (course['description'] ?? '') as String;
    final lessons = (course['lessons'] as List).length;
    final completed = _completedLessons.length;
    final progress = lessons == 0 ? 0.0 : completed / lessons;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$cat • $level'),
            const SizedBox(height: 4),
            Text(desc),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(value: progress),
                ),
                const SizedBox(width: 8),
                Text('$completed/$lessons'),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => setState(() {
                    final ls = (course['lessons'] as List);
                    _completedLessons
                      ..clear()
                      ..addAll(List.generate(ls.length, (i) => i));
                  }),
                  icon: const Icon(Icons.done_all),
                  label: const Text('Mark all done'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _tab.animateTo(1),
                  icon: const Icon(Icons.quiz_outlined),
                  label: const Text('Take quiz'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _lessonsTab() {
    final lessons = (course['lessons'] as List)
        .cast<Map<String, Object?>>();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: lessons.length,
      itemBuilder: (_, i) {
        final l = lessons[i];
        final done = _completedLessons.contains(i);
        return Card(
          child: CheckboxListTile(
            value: done,
            onChanged: (v) => setState(() {
              if (v == true) {
                _completedLessons.add(i);
              } else {
                _completedLessons.remove(i);
              }
            }),
            title: Text(l['title'] as String? ?? 'Lesson'),
            subtitle: Text('${l['minutes']} mins'),
          ),
        );
      },
    );
  }

  Widget _quizTab() {
    final questions = (course['quiz'] as List)
        .cast<Map<String, Object?>>();

    int score() {
      int s = 0;
      for (var i = 0; i < questions.length; i++) {
        final a = _answers[i];
        final correct = questions[i]['answerIndex'] as int?;
        if (a != null && correct != null && a == correct) s++;
      }
      return s;
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (var i = 0; i < questions.length; i++) _question(i, questions[i]),
        const SizedBox(height: 8),
        if (!_submitted)
          FilledButton.icon(
            onPressed: () => setState(() => _submitted = true),
            icon: const Icon(Icons.check),
            label: const Text('Submit'),
          )
        else ...[
          Text('Score: ${score()} / ${questions.length}',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => setState(() {
              _submitted = false;
              _answers.clear();
            }),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry quiz'),
          ),
        ]
      ],
    );
  }

  Widget _question(int index, Map<String, Object?> q) {
    final selected = _answers[index];
    final options = (q['options'] as List).cast<String>();
    final correct = q['answerIndex'] as int?;
    final isSubmitted = _submitted;

    Color? tileColor(int i) {
      if (!isSubmitted) return null;
      if (i == correct) return Colors.green.withOpacity(0.15);
      if (selected != null && i == selected && selected != correct) {
        return Colors.red.withOpacity(0.15);
      }
      return null;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(q['q'] as String? ?? 'Question',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (var i = 0; i < options.length; i++)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 2),
                decoration: BoxDecoration(
                  color: tileColor(i),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: RadioListTile<int>(
                  value: i,
                  groupValue: selected,
                  onChanged: _submitted
                      ? null
                      : (v) => setState(() => _answers[index] = v ?? i),
                  title: Text(options[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
