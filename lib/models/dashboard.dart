import 'package:unimate_app/models/assignment.dart';

class Dashboard {
  Counts? _counts;
  List<Assignment>? _dueSoon;
  List<dynamic>? _overdueTasks;
  List<Assignment>? _activeAssignments;

  Dashboard({
    Counts? counts,
    List<Assignment>? dueSoon,
    List<dynamic>? overdueTasks,
    List<Assignment>? activeAssignments,
  }) {
    if (counts != null) {
      _counts = counts;
    }
    if (dueSoon != null) {
      _dueSoon = dueSoon;
    }
    if (overdueTasks != null) {
      _overdueTasks = overdueTasks;
    }
    if (activeAssignments != null) {
      _activeAssignments = activeAssignments;
    }
  }

  Counts? get counts => _counts;

  set counts(Counts? counts) => _counts = counts;

  List<Assignment>? get dueSoon => _dueSoon;

  set dueSoon(List<Assignment>? dueSoon) => _dueSoon = dueSoon;

  List<dynamic>? get overdueTasks => _overdueTasks;

  set overdueTasks(List<dynamic>? overdueTasks) => _overdueTasks = overdueTasks;

  List<Assignment>? get activeAssignments => _activeAssignments;

  set activeAssignments(List<Assignment>? activeAssignments) =>
      _activeAssignments = activeAssignments;

  Dashboard.fromJson(Map<String, dynamic> json) {
    _counts = json['counts'] != null
        ? new Counts.fromJson(json['counts'])
        : null;
    if (json['dueSoon'] != null) {
      _dueSoon = <Assignment>[];
      json['dueSoon'].forEach((v) {
        _dueSoon!.add(new Assignment.fromJson(v));
      });
    }

    _overdueTasks = json['overdueTasks'] ?? [];

    if (json['activeAssignments'] != null) {
      _activeAssignments = <Assignment>[];
      json['activeAssignments'].forEach((v) {
        _activeAssignments!.add(new Assignment.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (_counts != null) {
      data['counts'] = _counts!.toJson();
    }
    if (_dueSoon != null) {
      data['dueSoon'] = _dueSoon!.map((v) => v.toJson()).toList();
    }
    if (_overdueTasks != null) {
      data['overdueTasks'] = _overdueTasks;
    }
    if (_activeAssignments != null) {
      data['activeAssignments'] = _activeAssignments!
          .map((v) => v.toJson())
          .toList();
    }
    return data;
  }
}

class Counts {
  int? _total;
  int? _notStarted;
  int? _inProgress;
  int? _submitted;
  int? _overdue;

  Counts({
    int? total,
    int? notStarted,
    int? inProgress,
    int? submitted,
    int? overdue,
  }) {
    if (total != null) {
      _total = total;
    }
    if (notStarted != null) {
      _notStarted = notStarted;
    }
    if (inProgress != null) {
      _inProgress = inProgress;
    }
    if (submitted != null) {
      _submitted = submitted;
    }
    if (overdue != null) {
      _overdue = overdue;
    }
  }

  int? get total => _total;

  set total(int? total) => _total = total;

  int? get notStarted => _notStarted;

  set notStarted(int? notStarted) => _notStarted = notStarted;

  int? get inProgress => _inProgress;

  set inProgress(int? inProgress) => _inProgress = inProgress;

  int? get submitted => _submitted;

  set submitted(int? submitted) => _submitted = submitted;

  int? get overdue => _overdue;

  set overdue(int? overdue) => _overdue = overdue;

  Counts.fromJson(Map<String, dynamic> json) {
    _total = json['total'];
    _notStarted = json['notStarted'];
    _inProgress = json['inProgress'];
    _submitted = json['submitted'];
    _overdue = json['overdue'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['total'] = _total;
    data['notStarted'] = _notStarted;
    data['inProgress'] = _inProgress;
    data['submitted'] = _submitted;
    data['overdue'] = _overdue;
    return data;
  }
}
