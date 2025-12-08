import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/theme.dart';
import '../models/mood_entry.dart';
import 'dart:math' as math;

class InsightsScreen extends StatelessWidget {
  final List<MoodEntry> entries;

  const InsightsScreen({Key? key, required this.entries}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (entries.length < 3) {
      return _buildInsufficientDataView();
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Insights',
                      style: Theme.of(context).textTheme.displayLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Understanding your patterns',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Trend Analysis
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildTrendCard(),
              ),
            ),

            // Correlations
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: _buildCorrelationsCard(context),
              ),
            ),

            // Best Activities
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildBestActivitiesCard(context),
              ),
            ),

            // Recommendations
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: _buildRecommendationsCard(context),
              ),
            ),

            // Emotional Patterns
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildEmotionalPatternsCard(),
              ),
            ),

            SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),
    );
  }

  Widget _buildInsufficientDataView() {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('📊', style: TextStyle(fontSize: 80)),
              const SizedBox(height: 24),
              Text(
                'Building Your Insights',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Keep checking in! You need at least 3 entries to see meaningful patterns and insights about your wellbeing.',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 16,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: AppBorderRadius.large,
                  boxShadow: AppTheme.cardShadow,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.check_circle, color: AppTheme.moodGreat, size: 20),
                        const SizedBox(width: 8),
                        Text('${entries.length} of 3 check-ins completed'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: entries.length / 3,
                      backgroundColor: AppTheme.dividerColor,
                      valueColor: AlwaysStoppedAnimation(AppTheme.primaryPurple),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrendCard() {
    final trend = _detectTrend();
    final trendData = _getTrendData(trend);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: trendData['gradient'] as LinearGradient,
        borderRadius: AppBorderRadius.large,
        boxShadow: AppTheme.elevatedShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  trendData['icon'] as IconData,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mood Trend',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      trendData['label'] as String,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            trendData['description'] as String,
            style: TextStyle(
              color: Colors.white.withOpacity(0.95),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorrelationsCard(BuildContext context) {
    final sleepMoodCorr = _calculateSleepMoodCorrelation();
    final avgSleep = entries.fold<double>(0, (sum, e) => sum + e.sleep) / entries.length;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppBorderRadius.large,
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.psychology_rounded, color: AppTheme.primaryPurple, size: 28),
              const SizedBox(width: 12),
              Text(
                'What Affects Your Mood',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ],
          ),
          const SizedBox(height: 20),

          if (sleepMoodCorr > 0.3)
            _buildInsightRow(
              Icons.nightlight_rounded,
              'Sleep Connection',
              'Better sleep consistently improves your mood. Aim for 7-8 hours!',
              AppTheme.accentGreen,
            ),

          const SizedBox(height: 16),

          _buildInsightRow(
            Icons.hotel_rounded,
            'Your Sleep Average',
            'You\'re averaging ${avgSleep.toStringAsFixed(1)} hours per night.',
            avgSleep >= 7 ? AppTheme.moodGood : AppTheme.moodOkay,
          ),
        ],
      ),
    );
  }

  Widget _buildBestActivitiesCard(BuildContext context) {
    final bestActivities = _findBestActivities();

    if (bestActivities.isEmpty) {
      return SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppBorderRadius.large,
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.emoji_events_rounded, color: AppTheme.accentOrange, size: 28),
              const SizedBox(width: 12),
              Text(
                'Your Best Activities',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'These activities boost your mood the most:',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),

          ...bestActivities.asMap().entries.map((entry) {
            final index = entry.key;
            final activity = entry.value;
            final medals = ['🥇', '🥈', '🥉'];

            return Container(
              margin: EdgeInsets.only(bottom: 12),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Text(
                    medals[index],
                    style: TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      activity,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.trending_up_rounded,
                    color: AppTheme.moodGood,
                    size: 20,
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildRecommendationsCard(BuildContext context) {
    final recommendations = _generateRecommendations();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppBorderRadius.large,
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tips_and_updates_rounded, color: AppTheme.primaryPurple, size: 28),
              const SizedBox(width: 12),
              Text(
                'Personalized Tips',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ],
          ),
          const SizedBox(height: 20),

          ...recommendations.map((rec) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryPurple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.lightbulb_rounded,
                    color: AppTheme.primaryPurple,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    rec,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          )).toList(),
        ],
      ),
    );
  }

  Widget _buildEmotionalPatternsCard() {
    final dominantEmotion = _findDominantEmotion();

    if (dominantEmotion.isEmpty) {
      return SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppTheme.natureGradient,
        borderRadius: AppBorderRadius.large,
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.favorite_rounded,
            color: Colors.white,
            size: 28,
          ),
          const SizedBox(height: 12),
          Text(
            'Emotional Pattern',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Most Frequent Emotion',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              dominantEmotion,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'This emotion appears most frequently in your check-ins. Understanding your emotional patterns helps build self-awareness.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightRow(IconData icon, String title, String description, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Analysis Methods
  String _detectTrend() {
    final recent = entries.take(5).toList();
    final older = entries.skip(5).take(5).toList();

    if (older.isEmpty) return 'stable';

    final recentAvg = recent.fold<double>(0, (sum, e) => sum + e.mood) / recent.length;
    final olderAvg = older.fold<double>(0, (sum, e) => sum + e.mood) / older.length;

    if (recentAvg > olderAvg + 0.7) return 'improving';
    if (recentAvg < olderAvg - 0.7) return 'declining';
    return 'stable';
  }

  Map<String, dynamic> _getTrendData(String trend) {
    switch (trend) {
      case 'improving':
        return {
          'icon': Icons.trending_up_rounded,
          'label': 'Improving',
          'description': 'Hongera! Your mood has been improving. Whatever you\'re doing, keep it up!',
          'gradient': LinearGradient(colors: [AppTheme.moodGood, AppTheme.moodGreat]),
        };
      case 'declining':
        return {
          'icon': Icons.trending_down_rounded,
          'label': 'Needs Attention',
          'description': 'Your mood has been declining recently. Consider reaching out to loved ones or a professional for support.',
          'gradient': LinearGradient(colors: [AppTheme.moodBad, AppTheme.moodTerrible]),
        };
      default:
        return {
          'icon': Icons.trending_flat_rounded,
          'label': 'Stable',
          'description': 'Your mood has been stable. Keep monitoring your patterns to maintain balance.',
          'gradient': AppTheme.primaryGradient,
        };
    }
  }

  double _calculateSleepMoodCorrelation() {
    if (entries.length < 5) return 0;

    final recent = entries.take(10).toList();
    final avgSleep = recent.fold<double>(0, (sum, e) => sum + e.sleep) / recent.length;
    final avgMood = recent.fold<double>(0, (sum, e) => sum + e.mood) / recent.length;

    double covariance = 0;
    for (var entry in recent) {
      covariance += (entry.sleep - avgSleep) * (entry.mood - avgMood);
    }

    return covariance / recent.length;
  }

  List<String> _findBestActivities() {
    if (entries.length < 5) return [];

    Map<String, List<int>> activityMoods = {};

    for (var entry in entries.take(20)) {
      for (var activity in entry.activities) {
        activityMoods.putIfAbsent(activity, () => []).add(entry.mood);
      }
    }

    final sorted = activityMoods.entries
        .where((e) => e.value.length >= 2) // At least 2 occurrences
        .map((e) => {
              'activity': e.key,
              'avgMood': e.value.fold<double>(0, (sum, m) => sum + m) / e.value.length,
            })
        .toList()
      ..sort((a, b) => (b['avgMood'] as double).compareTo(a['avgMood'] as double));

    return sorted.take(3).map((e) => e['activity'] as String).toList();
  }

  String _findDominantEmotion() {
    Map<String, int> emotionFreq = {};

    for (var entry in entries) {
      for (var emotion in entry.emotions) {
        emotionFreq[emotion] = (emotionFreq[emotion] ?? 0) + 1;
      }
    }

    if (emotionFreq.isEmpty) return '';

    return emotionFreq.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  List<String> _generateRecommendations() {
    List<String> recs = [];

    final avgSleep = entries.fold<double>(0, (sum, e) => sum + e.sleep) / entries.length;
    if (avgSleep < 6.5) {
      recs.add('Prioritize sleep: Try to get 7-8 hours each night. Better rest significantly improves mood and energy.');
    }

    final avgEnergy = entries.fold<double>(0, (sum, e) => sum + e.energy) / entries.length;
    if (avgEnergy < 3) {
      recs.add('Boost your energy: Consider light exercise like a walk in Karura Forest or dancing to your favorite Gengetone tracks.');
    }

    final recentMood = entries.take(3).fold<double>(0, (sum, e) => sum + e.mood) / math.min(3, entries.length);
    if (recentMood < 3) {
      recs.add('Reach out: Connect with family or friends. Social support is crucial for mental wellbeing.');
      recs.add('Consider professional help: There\'s strength in seeking support. Check the Support tab for resources.');
    }

    final bestActivities = _findBestActivities();
    if (bestActivities.isNotEmpty) {
      recs.add('Do more of what works: "${bestActivities.first}" consistently boosts your mood. Make time for it!');
    }

    if (recs.isEmpty) {
      recs.add('You\'re doing great! Keep maintaining your healthy habits and staying consistent with check-ins.');
      recs.add('Practice gratitude daily. It\'s a powerful tool for maintaining positive mental health.');
    }

    return recs;
  }
}