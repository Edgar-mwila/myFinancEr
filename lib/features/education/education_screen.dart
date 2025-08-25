import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/app.dart';
import '../../app/widgets/education_card.dart';

class EducationScreen extends StatefulWidget {
  const EducationScreen({super.key});
  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  String _category = 'All';

  final List<_Course> _courses = [
    _Course(
      id: 'bonds',
      title: 'Bonds & T-Bills 101',
      category: 'Investing',
      level: 'Beginner',
      description: 'How government securities work, yields, risks, and how to start small.',
      lessons: const [
        _Lesson('What are Bonds?', 6),
        _Lesson('T-Bills vs Bonds', 7),
        _Lesson('How Yields Work', 8),
        _Lesson('How to Buy in Zambia', 5),
      ],
      quiz: const [
        _QuizQ('A bond yield moves inversely to price.', ['True', 'False'], 0),
        _QuizQ('T-Bills typically mature in', ['1-12 months', '5-30 years'], 0),
      ],
    ),
    _Course(
      id: 'unit-trusts',
      title: 'Unit Trusts Basics',
      category: 'Investing',
      level: 'Beginner',
      description: 'Diversify affordably; understand fees, risk, time horizons, and providers.',
      lessons: const [
        _Lesson('What is a Unit Trust?', 6),
        _Lesson('Costs & Fees', 5),
        _Lesson('Risk & Returns', 7),
      ],
      quiz: const [
        _QuizQ('Unit trusts are managed by', ['Fund managers', 'Central bank'], 0),
      ],
    ),
    _Course(
      id: 'rosca',
      title: 'ROSCA / Chilimba',
      category: 'Savings',
      level: 'Beginner',
      description: 'Rotation rules, transparency tips, default handling, and digitization.',
      lessons: const [
        _Lesson('How a ROSCA Works', 5),
        _Lesson('Rules & Rotation', 6),
        _Lesson('Transparency Tips', 4),
      ],
      quiz: const [
        _QuizQ('A ROSCA distributes to members', ['In rotation', 'Randomly'], 0),
      ],
    ),
    _Course(
      id: 'budgeting',
      title: 'Budgeting Methods',
      category: 'Money Skills',
      level: 'Beginner',
      description: '50/30/20, Zero-based, Envelope; pick what fits you and stick to it.',
      lessons: const [
        _Lesson('50/30/20 Method', 5),
        _Lesson('Zero-based Budget', 7),
        _Lesson('Envelopes & Apps', 6),
      ],
      quiz: const [
        _QuizQ('In 50/30/20, needs are', ['50%', '30%'], 0),
      ],
    ),
  ];

  List<String> get _categories => ['All', ...{
        for (final c in _courses) c.category,
      }];

  @override
  Widget build(BuildContext context) {
    final filtered = _category == 'All'
        ? _courses
        : _courses.where((c) => c.category == _category).toList();

    return AppScaffold(
      title: 'Education',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _categoryChips(),
          const SizedBox(height: 8),
          ...filtered.map((c) => _courseCard(context, c)),
          const SizedBox(height: 16),
          const EducationCard(
            title: 'Learning Tip',
            body: 'Set a weekly schedule (e.g., 20 mins every Saturday) and take quick quizzes to reinforce learning.',
          ),
        ],
      ),
    );
  }

  Widget _categoryChips() {
    return Wrap(
      spacing: 8,
      children: [
        for (final cat in _categories)
          ChoiceChip(
            label: Text(cat),
            selected: _category == cat,
            onSelected: (_) => setState(() => _category = cat),
          ),
      ],
    );
  }

  Widget _courseCard(BuildContext context, _Course c) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.menu_book_outlined),
        title: Text(c.title),
        subtitle: Text('${c.category} • ${c.level} • ${c.lessons.length} lessons'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.go('/education/course', extra: {
          'id': c.id,
          'title': c.title,
          'category': c.category,
          'level': c.level,
          'description': c.description,
          'lessons': [
            for (final l in c.lessons) {'title': l.title, 'minutes': l.minutes}
          ],
          'quiz': [
            for (final q in c.quiz)
              {
                'q': q.q,
                'options': q.options,
                'answerIndex': q.answerIndex,
              }
          ],
        }),
      ),
    );
  }
}

// Simple models for in-memory courses
class _Course {
  const _Course({
    required this.id,
    required this.title,
    required this.category,
    required this.level,
    required this.description,
    required this.lessons,
    required this.quiz,
  });
  final String id;
  final String title;
  final String category;
  final String level;
  final String description;
  final List<_Lesson> lessons;
  final List<_QuizQ> quiz;
}

class _Lesson {
  const _Lesson(this.title, this.minutes);
  final String title;
  final int minutes;
}

class _QuizQ {
  const _QuizQ(this.q, this.options, this.answerIndex);
  final String q;
  final List<String> options;
  final int answerIndex;
}
