import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../utils/storage_helper.dart';
import '../models/mood_entry.dart';

class CheckInScreen extends StatefulWidget {
  final VoidCallback onEntryAdded;

  const CheckInScreen({Key? key, required this.onEntryAdded}) : super(key: key);

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> with TickerProviderStateMixin {
  int _currentStep = 0;
  int mood = 3;
  int energy = 3;
  double sleep = 7.0;
  List<String> selectedActivities = [];
  List<String> selectedEmotions = [];
  final TextEditingController notesController = TextEditingController();
  final TextEditingController gratitudeController = TextEditingController();
  
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  
  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOut,
    ));
    
    _slideController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildProgressIndicator(),
            Expanded(
              child: SlideTransition(
                position: _slideAnimation,
                child: _buildCurrentStep(),
              ),
            ),
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily Check-in',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 4),
          Text(
            _getStepTitle(),
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.primaryPurple,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: List.generate(5, (index) {
          return Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: index < 4 ? 8 : 0),
              decoration: BoxDecoration(
                color: index <= _currentStep
                    ? AppTheme.primaryPurple
                    : AppTheme.dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildMoodStep();
      case 1:
        return _buildEnergyStep();
      case 2:
        return _buildSleepStep();
      case 3:
        return _buildActivitiesStep();
      case 4:
        return _buildNotesStep();
      default:
        return Container();
    }
  }

  Widget _buildMoodStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Text(
            'How are you feeling right now?',
            style: Theme.of(context).textTheme.displaySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          _buildMoodSelector(),
          const SizedBox(height: 24),
          Text(
            'Select the emoji that best represents your mood',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMoodSelector() {
    final moods = [
      {'emoji': '😢', 'label': 'Terrible', 'value': 1, 'color': AppTheme.moodTerrible},
      {'emoji': '😕', 'label': 'Bad', 'value': 2, 'color': AppTheme.moodBad},
      {'emoji': '😐', 'label': 'Okay', 'value': 3, 'color': AppTheme.moodOkay},
      {'emoji': '🙂', 'label': 'Good', 'value': 4, 'color': AppTheme.moodGood},
      {'emoji': '😊', 'label': 'Great', 'value': 5, 'color': AppTheme.moodGreat},
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: moods.map((m) {
        final isSelected = mood == m['value'];
        final color = m['color'] as Color;
        
        return GestureDetector(
          onTap: () {
            setState(() => mood = m['value'] as int);
            _animateSelection();
          },
          child: AnimatedContainer(
            duration: Duration(milliseconds: 200),
            width: 65,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: isSelected ? color.withOpacity(0.15) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? color : AppTheme.dividerColor,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected ? AppTheme.cardShadow : [],
            ),
            child: Column(
              children: [
                Text(
                  m['emoji'] as String,
                  style: TextStyle(fontSize: isSelected ? 40 : 32),
                ),
                const SizedBox(height: 8),
                Text(
                  m['label'] as String,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? color : AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEnergyStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Text(
            'What\'s your energy level?',
            style: Theme.of(context).textTheme.displaySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppBorderRadius.large,
              boxShadow: AppTheme.cardShadow,
            ),
            child: Column(
              children: [
                Text(
                  ['⚡', '⚡⚡', '⚡⚡⚡', '⚡⚡⚡⚡', '⚡⚡⚡⚡⚡'][energy - 1],
                  style: TextStyle(fontSize: 48),
                ),
                const SizedBox(height: 16),
                Text(
                  ['Exhausted', 'Tired', 'Moderate', 'Energetic', 'Very Energetic'][energy - 1],
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 24),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppTheme.accentOrange,
                    inactiveTrackColor: AppTheme.accentOrange.withOpacity(0.2),
                    thumbColor: AppTheme.accentOrange,
                    overlayColor: AppTheme.accentOrange.withOpacity(0.2),
                    trackHeight: 6,
                    thumbShape: RoundSliderThumbShape(enabledThumbRadius: 12),
                  ),
                  child: Slider(
                    value: energy.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    onChanged: (value) => setState(() => energy = value.toInt()),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Low', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                    Text('High', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSleepStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Text(
            'How many hours did you sleep?',
            style: Theme.of(context).textTheme.displaySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppBorderRadius.large,
              boxShadow: AppTheme.cardShadow,
            ),
            child: Column(
              children: [
                Text(
                  '😴',
                  style: TextStyle(fontSize: 64),
                ),
                const SizedBox(height: 16),
                Text(
                  '${sleep.toStringAsFixed(1)} hours',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: AppTheme.accentGreen,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _getSleepQualityLabel(),
                  style: TextStyle(
                    color: _getSleepQualityColor(),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 24),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppTheme.accentGreen,
                    inactiveTrackColor: AppTheme.accentGreen.withOpacity(0.2),
                    thumbColor: AppTheme.accentGreen,
                    overlayColor: AppTheme.accentGreen.withOpacity(0.2),
                    trackHeight: 6,
                    thumbShape: RoundSliderThumbShape(enabledThumbRadius: 12),
                  ),
                  child: Slider(
                    value: sleep,
                    min: 0,
                    max: 12,
                    divisions: 24,
                    onChanged: (value) => setState(() => sleep = value),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('0h', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                    Text('12h', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivitiesStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Text(
            'What did you do today?',
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Select all that apply',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          _buildMultiSelect(
            KenyanMentalHealthResources.kenyanActivities,
            selectedActivities,
          ),
          const SizedBox(height: 32),
          Text(
            'How are you feeling emotionally?',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          _buildMultiSelect(
            KenyanMentalHealthResources.swahiliEmotions,
            selectedEmotions,
          ),
        ],
      ),
    );
  }

  Widget _buildMultiSelect(List<String> options, List<String> selected) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: options.map((option) {
        final isSelected = selected.contains(option);
        return GestureDetector(
          onTap: () {
            setState(() {
              if (isSelected) {
                selected.remove(option);
              } else {
                selected.add(option);
              }
            });
          },
          child: AnimatedContainer(
            duration: Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.primaryPurple
                  : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? AppTheme.primaryPurple
                    : AppTheme.dividerColor,
              ),
              boxShadow: isSelected ? AppTheme.cardShadow : [],
            ),
            child: Text(
              option,
              style: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textPrimary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildNotesStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Text(
            'Any thoughts to add?',
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Optional - Express yourself freely',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppBorderRadius.large,
              boxShadow: AppTheme.cardShadow,
            ),
            child: TextField(
              controller: notesController,
              maxLines: 6,
              decoration: InputDecoration(
                hintText: 'What\'s on your mind...?',
                border: OutlineInputBorder(
                  borderRadius: AppBorderRadius.large,
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.all(20),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'What are you grateful for today?',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppBorderRadius.large,
              boxShadow: AppTheme.cardShadow,
            ),
            child: TextField(
              controller: gratitudeController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'I\'m grateful for...',
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text('🙏', style: TextStyle(fontSize: 24)),
                ),
                border: OutlineInputBorder(
                  borderRadius: AppBorderRadius.large,
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.all(20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (_currentStep > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: _previousStep,
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: AppTheme.primaryPurple),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Back',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.primaryPurple,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            if (_currentStep > 0) const SizedBox(width: 12),
            Expanded(
              flex: _currentStep == 0 ? 1 : 2,
              child: ElevatedButton(
                onPressed: _currentStep < 4 ? _nextStep : _saveEntry,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppTheme.primaryPurple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _currentStep < 4 ? 'Next' : 'Complete Check-in',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper Methods
  String _getStepTitle() {
    switch (_currentStep) {
      case 0:
        return 'Step 1 of 5 - Your Mood';
      case 1:
        return 'Step 2 of 5 - Energy Level';
      case 2:
        return 'Step 3 of 5 - Sleep Quality';
      case 3:
        return 'Step 4 of 5 - Activities & Emotions';
      case 4:
        return 'Step 5 of 5 - Final Thoughts';
      default:
        return '';
    }
  }

  String _getSleepQualityLabel() {
    if (sleep < 5) return 'Too Little';
    if (sleep < 7) return 'Could Be Better';
    if (sleep < 9) return 'Good Amount';
    return 'Excellent!';
  }

  Color _getSleepQualityColor() {
    if (sleep < 5) return AppTheme.moodTerrible;
    if (sleep < 7) return AppTheme.moodOkay;
    if (sleep < 9) return AppTheme.moodGood;
    return AppTheme.moodGreat;
  }

  void _animateSelection() {
    _slideController.reset();
    _slideController.forward();
  }

  void _nextStep() {
    if (_currentStep < 4) {
      setState(() => _currentStep++);
      _animateSelection();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _animateSelection();
    }
  }

  void _saveEntry() async {
    final entry = MoodEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      mood: mood,
      energy: energy,
      sleep: sleep.toInt(),
      activities: selectedActivities,
      emotions: selectedEmotions,
      notes: notesController.text,
      gratitude: gratitudeController.text.isEmpty ? null : gratitudeController.text,
      socialConnections: null,
      physicalHealth: null,
    );

    await StorageHelper.addEntry(entry);

    if (!mounted) return;

    // Show success dialog
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: AppBorderRadius.large,
        ),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 48,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Asante sana!',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 12),
              Text(
                'Your check-in has been saved. Keep up the great work!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onEntryAdded();
                  },
                  child: Text('View Dashboard'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _slideController.dispose();
    notesController.dispose();
    gratitudeController.dispose();
    super.dispose();
  }
}