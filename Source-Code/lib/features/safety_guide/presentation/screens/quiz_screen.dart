import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_responsive.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../data/repositories/quiz_repository.dart';
import '../../domain/entities/quiz_question.dart';
import '../providers/settings_controller.dart';

enum _QuizStage { selectDifficulty, playing, finished }

/// Interactive multi-level multiple-choice quiz with instant answer feedback,
/// explicit correct answer reveal, explanations, and final score breakdown.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  _QuizStage _stage = _QuizStage.selectDifficulty;
  QuizDifficulty _difficulty = QuizDifficulty.easy;
  List<QuizQuestion> _questions = const [];
  final Map<int, int> _selectedAnswers = {};
  int _currentIndex = 0;
  int _score = 0;
  bool _isNewBest = false;

  void _startQuiz(QuizDifficulty difficulty) {
    final questions = context.read<QuizRepository>().getByDifficulty(difficulty);
    setState(() {
      _difficulty = difficulty;
      _questions = questions;
      _selectedAnswers.clear();
      _currentIndex = 0;
      _score = 0;
      _isNewBest = false;
      _stage = _QuizStage.playing;
    });
  }

  void _selectOption(int optionIndex) {
    if (_selectedAnswers.containsKey(_currentIndex)) return;
    final question = _questions[_currentIndex];
    final isCorrect = optionIndex == question.correctIndex;
    setState(() {
      _selectedAnswers[_currentIndex] = optionIndex;
      if (isCorrect) _score += 1;
    });
  }

  Future<void> _nextQuestion() async {
    if (_currentIndex < _questions.length - 1) {
      setState(() => _currentIndex += 1);
      return;
    }
    final isNewBest = await context
        .read<SettingsController>()
        .recordQuizAttempt(
          difficultyKey: _difficulty.name,
          score: _score,
          totalQuestions: _questions.length,
        );
    if (!mounted) return;
    setState(() {
      _isNewBest = isNewBest;
      _stage = _QuizStage.finished;
    });
  }

  void _returnToDifficultyPicker() {
    setState(() => _stage = _QuizStage.selectDifficulty);
  }

  Color _accentForDifficulty(BuildContext context, QuizDifficulty difficulty) {
    final tokens = context.tokens;
    final colors = Theme.of(context).colorScheme;
    return switch (difficulty) {
      QuizDifficulty.easy => tokens.safeColor,
      QuizDifficulty.medium => tokens.cautionColor,
      QuizDifficulty.hard => colors.primary,
    };
  }

  IconData _iconForDifficulty(QuizDifficulty difficulty) => switch (difficulty) {
    QuizDifficulty.easy => Icons.emoji_objects_outlined,
    QuizDifficulty.medium => Icons.psychology_outlined,
    QuizDifficulty.hard => Icons.workspace_premium_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scam Defense Quiz'),
        actions: [
          if (_stage == _QuizStage.playing)
            TextButton(
              onPressed: _returnToDifficultyPicker,
              child: const Text('Exit'),
            ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: AppResponsiveContainer(
            maxWidth: 760,
            child: switch (_stage) {
              _QuizStage.selectDifficulty => _buildDifficultyPicker(context),
              _QuizStage.playing => _buildActiveQuestion(context),
              _QuizStage.finished => _buildFinalResults(context),
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDifficultyPicker(BuildContext context) {
    final repo = context.read<QuizRepository>();
    final settings = context.watch<SettingsController>();
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: tokens.heroGradient,
            ),
            borderRadius: BorderRadius.circular(AppRadii.xl),
            boxShadow: [
              BoxShadow(
                color: tokens.heroGradient.first.withValues(alpha: 0.24),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.quiz_rounded, size: 14, color: Colors.white),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'INTERACTIVE ASSESSMENT',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const Text(
                'Test your scam-spotting instincts',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  height: 1.18,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose a difficulty level below. Every answer gives instant feedback, the correct answer, and a clear explanation.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.86),
                  fontSize: 13.5,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        const AppSectionHeader(
          title: 'Choose Difficulty',
          subtitle: '5 multiple-choice questions per level',
        ),
        const SizedBox(height: AppSpacing.md),
        for (var i = 0; i < QuizDifficulty.values.length; i++) ...[
          Builder(
            builder: (context) {
              final level = QuizDifficulty.values[i];
              final accent = _accentForDifficulty(context, level);
              final count = repo.getByDifficulty(level).length;
              final best = settings.bestQuizScoreFor(level.name);

              return AppCard(
                onTap: () => _startQuiz(level),
                padding: const EdgeInsets.all(AppSpacing.lg),
                borderColor: accent.withValues(alpha: 0.30),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        _iconForDifficulty(level),
                        color: accent,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(level.label, style: textTheme.titleMedium),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.pill,
                                  ),
                                ),
                                child: Text(
                                  level.subtitle.toUpperCase(),
                                  style: TextStyle(
                                    color: accent,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(level.description, style: textTheme.bodySmall),
                          const SizedBox(height: 6),
                          Text(
                            best == null
                                ? '$count questions · Not attempted yet'
                                : '$count questions · Best score: $best / $count',
                            style: textTheme.labelSmall?.copyWith(
                              color: best == null
                                  ? colors.onSurfaceVariant
                                  : accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: colors.onSurfaceVariant,
                    ),
                  ],
                ),
              );
            },
          ),
          if (i != QuizDifficulty.values.length - 1)
            const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  Widget _buildActiveQuestion(BuildContext context) {
    final question = _questions[_currentIndex];
    final selectedIndex = _selectedAnswers[_currentIndex];
    final hasAnswered = selectedIndex != null;
    final isCorrect = hasAnswered && selectedIndex == question.correctIndex;

    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final accent = _accentForDifficulty(context, _difficulty);
    final progress = (_currentIndex + (hasAnswered ? 1 : 0)) / _questions.length;
    const optionLetters = ['A', 'B', 'C', 'D'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
              child: Text(
                _difficulty.label.toUpperCase(),
                style: TextStyle(
                  color: accent,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Question ${_currentIndex + 1} / ${_questions.length}',
              style: textTheme.labelMedium,
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: tokens.surfaceElevated,
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
              child: Text(
                'Score: $_score',
                style: textTheme.labelSmall?.copyWith(color: colors.onSurface),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.pill),
          child: LinearProgressIndicator(
            value: progress.clamp(0.06, 1.0),
            minHeight: 6,
            backgroundColor: tokens.surfaceElevated,
            valueColor: AlwaysStoppedAnimation<Color>(accent),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                question.category.toUpperCase(),
                style: textTheme.labelSmall?.copyWith(color: colors.primary),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                question.prompt,
                style: textTheme.titleMedium?.copyWith(height: 1.38),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (var i = 0; i < question.options.length; i++) ...[
          _OptionTile(
            letter: optionLetters[i],
            text: question.options[i],
            isSelected: selectedIndex == i,
            isCorrect: i == question.correctIndex,
            revealResult: hasAnswered,
            onTap: hasAnswered ? null : () => _selectOption(i),
          ),
          if (i != question.options.length - 1)
            const SizedBox(height: AppSpacing.sm + 2),
        ],
        if (hasAnswered) ...[
          const SizedBox(height: AppSpacing.lg),
          AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: isCorrect ? tokens.safeContainer : tokens.highRiskContainer,
              borderRadius: BorderRadius.circular(AppRadii.lg),
              border: Border.all(
                color: (isCorrect ? tokens.safeColor : tokens.highRiskColor)
                    .withValues(alpha: 0.42),
                width: 1.3,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isCorrect
                          ? Icons.check_circle_rounded
                          : Icons.info_rounded,
                      color: isCorrect
                          ? tokens.safeColor
                          : tokens.highRiskColor,
                      size: 21,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        isCorrect
                            ? 'Correct!'
                            : 'Incorrect — review the right answer',
                        style: textTheme.titleSmall?.copyWith(
                          color: isCorrect
                              ? tokens.safeColor
                              : tokens.highRiskColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Correct Answer: ${question.correctAnswer}',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  question.explanation,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurface,
                    height: 1.46,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppPrimaryButton(
            label: _currentIndex == _questions.length - 1
                ? 'View Final Score'
                : 'Next Question',
            icon: _currentIndex == _questions.length - 1
                ? Icons.emoji_events_rounded
                : Icons.arrow_forward_rounded,
            onPressed: _nextQuestion,
          ),
        ],
      ],
    );
  }

  Widget _buildFinalResults(BuildContext context) {
    final total = _questions.length;
    final ratio = total == 0 ? 0.0 : _score / total;
    final percent = (ratio * 100).round();
    final tokens = context.tokens;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final verdictColor = percent >= 80
        ? tokens.safeColor
        : percent >= 60
        ? tokens.cautionColor
        : tokens.highRiskColor;

    final verdictTitle = percent >= 80
        ? 'Scam-Proof Pro!'
        : percent >= 60
        ? 'Strong Awareness'
        : 'Keep Practicing';

    final verdictMessage = percent >= 80
        ? 'Excellent work! You consistently spotted suspicious recruiters, payment traps, and legal protections.'
        : percent >= 60
        ? 'Solid foundation. Review the explanations below to sharpen your detection instincts.'
        : 'Good first run! Revisit the Learning Modules and retry this level to strengthen your defense.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            children: [
              SizedBox(
                width: 132,
                height: 132,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: ratio),
                  duration: const Duration(milliseconds: 520),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return CustomPaint(
                      painter: _ScoreRingPainter(
                        progress: value,
                        activeColor: verdictColor,
                        trackColor: tokens.surfaceElevated,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$percent%',
                              style: textTheme.headlineMedium?.copyWith(
                                color: verdictColor,
                                fontWeight: FontWeight.w800,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '$_score / $total',
                              style: textTheme.labelMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                alignment: WrapAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: verdictColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: Text(
                      '${_difficulty.label.toUpperCase()} LEVEL',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: verdictColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  if (_isNewBest)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Text(
                        'NEW BEST SCORE',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: colors.primary,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(verdictTitle, style: textTheme.headlineSmall),
              const SizedBox(height: 6),
              Text(
                verdictMessage,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: () => _startQuiz(_difficulty),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    icon: const Icon(Icons.replay_rounded, size: 18),
                    label: const Text('Retry Level'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _returnToDifficultyPicker,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                    ),
                    icon: const Icon(Icons.tune_rounded, size: 18),
                    label: const Text('Change Difficulty'),
                  ),
                  TextButton(
                    onPressed: () => context.pop(),
                    child: const Text('Done'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        const AppSectionHeader(
          title: 'Answer Review',
          subtitle: 'Compare your choices with the correct answers and reasons',
        ),
        const SizedBox(height: AppSpacing.md),
        for (var i = 0; i < _questions.length; i++) ...[
          _ReviewCard(
            index: i,
            question: _questions[i],
            selectedIndex: _selectedAnswers[i],
          ),
          if (i != _questions.length - 1) const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.letter,
    required this.text,
    required this.isSelected,
    required this.isCorrect,
    required this.revealResult,
    required this.onTap,
  });

  final String letter;
  final String text;
  final bool isSelected;
  final bool isCorrect;
  final bool revealResult;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    Color borderColor = tokens.borderColor;
    Color bgColor = Theme.of(context).cardTheme.color ?? colors.surface;
    Color badgeColor = tokens.surfaceElevated;
    Color badgeText = colors.onSurface;
    IconData? trailingIcon;

    if (revealResult) {
      if (isCorrect) {
        borderColor = tokens.safeColor;
        bgColor = tokens.safeContainer.withValues(alpha: 0.72);
        badgeColor = tokens.safeColor;
        badgeText = Colors.white;
        trailingIcon = Icons.check_circle_rounded;
      } else if (isSelected) {
        borderColor = tokens.highRiskColor;
        bgColor = tokens.highRiskContainer.withValues(alpha: 0.72);
        badgeColor = tokens.highRiskColor;
        badgeText = Colors.white;
        trailingIcon = Icons.cancel_rounded;
      }
    }

    return Material(
      color: bgColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        side: BorderSide(color: borderColor, width: revealResult && (isCorrect || isSelected) ? 1.6 : 1.0),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md + 2,
            vertical: AppSpacing.md + 2,
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: badgeColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    letter,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: badgeText,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  text,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: revealResult && isCorrect
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  trailingIcon,
                  size: 20,
                  color: isCorrect ? tokens.safeColor : tokens.highRiskColor,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.index,
    required this.question,
    required this.selectedIndex,
  });

  final int index;
  final QuizQuestion question;
  final int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    final isRight = selectedIndex == question.correctIndex;
    final tokens = context.tokens;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final accent = isRight ? tokens.safeColor : tokens.highRiskColor;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      borderColor: accent.withValues(alpha: 0.30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isRight ? Icons.check_circle_rounded : Icons.cancel_rounded,
                size: 19,
                color: accent,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Q${index + 1} · ${question.category}',
                  style: textTheme.labelMedium?.copyWith(color: accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs + 2),
          Text(question.prompt, style: textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          if (!isRight && selectedIndex != null) ...[
            Text(
              'Your answer: ${question.options[selectedIndex!]}',
              style: textTheme.bodySmall?.copyWith(
                color: tokens.highRiskColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
          ],
          Text(
            'Correct answer: ${question.correctAnswer}',
            style: textTheme.bodySmall?.copyWith(
              color: tokens.safeColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            question.explanation,
            style: textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.44,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  _ScoreRingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  final double progress;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 10.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress.clamp(0.0, 1.0),
        false,
        Paint()
          ..color = activeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ScoreRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.trackColor != trackColor;
}
