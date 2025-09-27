enum IssueStatus { Pending, InProgress, Resolved }

class Issue {
  final int id;
  final String description; // Changed from title
  final String department;
  final DateTime date;
  final IssueStatus status;
  final String photoUrl;
  final String audioUrl;

  Issue({
    required this.id,
    required this.description,
    required this.department,
    required this.date,
    required this.status,
    required this.photoUrl,
    required this.audioUrl,
  });

  // --- ADD THIS FACTORY CONSTRUCTOR ---
  // This function creates an Issue object from a JSON map.
  factory Issue.fromJson(Map<String, dynamic> json) {
    // Helper to convert status string to enum
    IssueStatus statusFromString(String statusStr) {
      if (statusStr == 'In Progress') return IssueStatus.InProgress;
      if (statusStr == 'Resolved') return IssueStatus.Resolved;
      return IssueStatus.Pending;
    }

    return Issue(
      id: json['id'],
      description: json['description'],
      department: json['department'],
      // The server sends a string, so we need to parse it into a DateTime object
      date: DateTime.parse(json['submitted_at']),
      status: statusFromString(json['status']),
      photoUrl: json['photo_url'],
      audioUrl: json['audio_url'],
    );
  }
}