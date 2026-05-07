class WelfareCheck {
  final String householdId;
  final String? address;
  final String status; // safe, needHelp, needCheckIn, noStatus
  final bool hasVulnerableMembers;
  final String? vulnerableDetails;
  final String? needType;
  final DateTime? updatedAt;

  const WelfareCheck({
    required this.householdId,
    this.address,
    this.status = 'noStatus',
    this.hasVulnerableMembers = false,
    this.vulnerableDetails,
    this.needType,
    this.updatedAt,
  });

  int get priority {
    switch (status) {
      case 'needHelp':
        return 0;
      case 'needCheckIn':
        return 1;
      case 'noStatus':
        return 2;
      case 'safe':
        return 3;
      default:
        return 4;
    }
  }

  String get statusLabel {
    switch (status) {
      case 'needHelp':
        return 'Needs Help';
      case 'needCheckIn':
        return 'Needs Check-In';
      case 'noStatus':
        return 'No Status';
      case 'safe':
        return 'Safe';
      default:
        return 'Unknown';
    }
  }
}
