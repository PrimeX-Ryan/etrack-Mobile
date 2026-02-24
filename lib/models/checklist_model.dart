class ChecklistItem {
  final int requirementId;
  final String requirement;
  final String status;
  final String? remarks;
  final String? filePath;
  final String? deadline;

  ChecklistItem({
    required this.requirementId,
    required this.requirement,
    required this.status,
    this.remarks,
    this.filePath,
    this.deadline,
  });

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      requirementId: json['requirement_id'],
      requirement: json['requirement'],
      status: json['status'],
      remarks: json['remarks'],
      filePath: json['file_path'],
      deadline: json['deadline'],
    );
  }
}

class NotificationItem {
  final int id;
  final String message;
  final bool read;
  final String createdAt;

  NotificationItem({
    required this.id,
    required this.message,
    required this.read,
    required this.createdAt,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'],
      message: json['message'],
      read: json['read'] == 1 || json['read'] == true,
      createdAt: json['created_at'],
    );
  }
}
