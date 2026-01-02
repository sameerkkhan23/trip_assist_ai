class Activity {
  final String time;
  final String description;

  Activity({required this.time, required this.description});

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      time: json['time'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'time': time,
      'description': description,
    };
  }
}

class Day {
  final int dayNumber;
  final String title;
  final List<Activity> activities;

  Day({required this.dayNumber, required this.title, required this.activities});

  factory Day.fromJson(Map<String, dynamic> json) {
    var activityList = json['activities'] as List;
    List<Activity> activities = activityList.map((i) => Activity.fromJson(i)).toList();

    return Day(
      dayNumber: json['day'],
      title: json['title'] ?? '', // Handle cases where title might be null
      activities: activities,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'day': dayNumber,
      'title': title,
      'activities': activities.map((activity) => activity.toJson()).toList(),
    };
  }
}

class Itinerary {
  final String id;
  final String title;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final String travelerType;
  final String? description;
  final List<Day> days;

  Itinerary({
    required this.id,
    required this.title,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.travelerType,
    this.description,
    required this.days,
  });

  // Calculates the duration of the trip in days
  int get durationInDays {
    // Add 1 to include both the start and end dates in the count
    return endDate.difference(startDate).inDays + 1;
  }

  factory Itinerary.fromJson(Map<String, dynamic> json) {
    var dayList = json['days'] as List? ?? [];
    List<Day> days = dayList.map((i) => Day.fromJson(i)).toList();

    return Itinerary(
      id: json['_id'], // Assuming the ID from MongoDB is '_id'
      title: json['title'],
      destination: json['destination'],
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      travelerType: json['travelerType'],
      description: json['description'],
      days: days,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'destination': destination,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'travelerType': travelerType,
      'description': description,
      'days': days.map((day) => day.toJson()).toList(),
    };
  }
}
