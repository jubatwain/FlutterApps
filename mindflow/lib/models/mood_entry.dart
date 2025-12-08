class MoodEntry {
  final String id;
  final DateTime timestamp;
  final int mood; // 1-5
  final int energy; // 1-5
  final int sleep; // hours
  final List<String> activities;
  final List<String> emotions;
  final String notes;
  final String? gratitude;
  final int? socialConnections; // 1-5
  final int? physicalHealth; // 1-5

  MoodEntry({
    required this.id,
    required this.timestamp,
    required this.mood,
    required this.energy,
    required this.sleep,
    required this.activities,
    required this.emotions,
    required this.notes,
    this.gratitude,
    this.socialConnections,
    this.physicalHealth,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'mood': mood,
        'energy': energy,
        'sleep': sleep,
        'activities': activities,
        'emotions': emotions,
        'notes': notes,
        'gratitude': gratitude,
        'socialConnections': socialConnections,
        'physicalHealth': physicalHealth,
      };

  factory MoodEntry.fromJson(Map<String, dynamic> json) => MoodEntry(
        id: json['id'],
        timestamp: DateTime.parse(json['timestamp']),
        mood: json['mood'],
        energy: json['energy'],
        sleep: json['sleep'],
        activities: List<String>.from(json['activities'] ?? []),
        emotions: List<String>.from(json['emotions'] ?? []),
        notes: json['notes'] ?? '',
        gratitude: json['gratitude'],
        socialConnections: json['socialConnections'],
        physicalHealth: json['physicalHealth'],
      );

  // Helper methods
  String get moodEmoji {
    const emojis = ['😢', '😕', '😐', '🙂', '😊'];
    return emojis[mood - 1];
  }

  String get moodLabel {
    const labels = ['Terrible', 'Bad', 'Okay', 'Good', 'Great'];
    return labels[mood - 1];
  }

  String get energyLabel {
    const labels = ['Exhausted', 'Tired', 'Moderate', 'Energetic', 'Very Energetic'];
    return labels[energy - 1];
  }

  bool get isGoodMood => mood >= 4;
  bool get isLowEnergy => energy <= 2;
  bool get isPoorSleep => sleep < 6;
}

class MoodStatistics {
  final double averageMood;
  final double averageEnergy;
  final double averageSleep;
  final int totalEntries;
  final int streak;
  final Map<String, int> activityFrequency;
  final Map<String, double> activityMoodCorrelation;
  final String dominantEmotion;

  MoodStatistics({
    required this.averageMood,
    required this.averageEnergy,
    required this.averageSleep,
    required this.totalEntries,
    required this.streak,
    required this.activityFrequency,
    required this.activityMoodCorrelation,
    required this.dominantEmotion,
  });
}

// Kenyan-specific support resources
class SupportResource {
  final String name;
  final String description;
  final String contact;
  final String type; // 'hotline', 'organization', 'app', 'activity'
  final bool isEmergency;

  const SupportResource({
    required this.name,
    required this.description,
    required this.contact,
    required this.type,
    this.isEmergency = false,
  });
}

class KenyanMentalHealthResources {
  static const List<SupportResource> resources = [
    SupportResource(
      name: 'Kenya Red Cross',
      description: '24/7 psychosocial support helpline',
      contact: '1199',
      type: 'hotline',
      isEmergency: true,
    ),
    SupportResource(
      name: 'Befrienders Kenya',
      description: 'Emotional support and suicide prevention',
      contact: '0722 178 177',
      type: 'hotline',
      isEmergency: true,
    ),
    SupportResource(
      name: 'Amani Counselling Centre',
      description: 'Professional counseling services',
      contact: '020 272 6297',
      type: 'organization',
    ),
    SupportResource(
      name: 'Oasis Africa',
      description: 'Mental health awareness and counseling',
      contact: '0770 211 440',
      type: 'organization',
    ),
    SupportResource(
      name: 'Chiromo Lane Medical Centre',
      description: 'Mental health services and therapy',
      contact: '0709 183 000',
      type: 'organization',
    ),
  ];
  
  static List<String> kenyanActivities = [
    'Chapati making',
    'Walking in Karura Forest',
    'Matatu ride reflections',
    'Sukuma wiki cooking',
    'Visiting family',
    'Church/Mosque',
    'Watching KPL',
    'Listening to Gengetone',
    'Nyama choma with friends',
    'Reading at Java',
    'Jogging in Uhuru Park',
    'Volunteering',
    'Benga/Rhumba music',
    'Visiting village/shags',
    'Tea with mandazi',
  ];
  
  static List<String> swahiliEmotions = [
    'Furaha (Joy)',
    'Huzuni (Sadness)',
    'Hasira (Anger)',
    'Wasiwasi (Anxiety)',
    'Amani (Peace)',
    'Tabu (Stress)',
    'Upendo (Love)',
    'Fahari (Pride)',
    'Aibu (Shame)',
    'Tumaini (Hope)',
    'Woga (Fear)',
    'Burudani (Fun)',
  ];
}