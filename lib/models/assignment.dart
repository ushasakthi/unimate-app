import 'package:unimate_app/core/sync_status.dart';

class Assignment {
  String? _sId;
  String? _userId;
  String? _title;
  String? _moduleName;
  String? _description;
  String? _startDate;
  String? _deadline;
  String? _targetFinishDate;
  String? _status;
  String? _priority;
  Map<String, dynamic>? _briefDocument;
  String? _createdAt;
  String? _updatedAt;
  int? _iV;
  int? _totalTasks;
  int? _doneTasks;

  int? localId;
  String syncStatus = SyncStatus.synced;

  Assignment(
      {String? sId,
        String? userId,
        String? title,
        String? moduleName,
        String? description,
        String? startDate,
        String? deadline,
        String? targetFinishDate,
        String? status,
        String? priority,
        Map<String, dynamic>? briefDocument,
        String? createdAt,
        String? updatedAt,
        int? iV,
        int? totalTasks,
        int? doneTasks}) {
    if (sId != null) {
      _sId = sId;
    }
    if (userId != null) {
      _userId = userId;
    }
    if (title != null) {
      _title = title;
    }
    if (moduleName != null) {
      _moduleName = moduleName;
    }
    if (description != null) {
      _description = description;
    }
    if (startDate != null) {
      _startDate = startDate;
    }
    if (deadline != null) {
      _deadline = deadline;
    }
    if (targetFinishDate != null) {
      _targetFinishDate = targetFinishDate;
    }
    if (status != null) {
      _status = status;
    }
    if (priority != null) {
      _priority = priority;
    }
    if (briefDocument != null) {
      _briefDocument = briefDocument;
    }
    if (createdAt != null) {
      _createdAt = createdAt;
    }
    if (updatedAt != null) {
      _updatedAt = updatedAt;
    }
    if (iV != null) {
      _iV = iV;
    }
    if (totalTasks != null) {
      _totalTasks = totalTasks;
    }
    if (doneTasks != null) {
      _doneTasks = doneTasks;
    }
  }

  String? get sId => _sId;
  set sId(String? sId) => _sId = sId;
  String? get userId => _userId;
  set userId(String? userId) => _userId = userId;
  String? get title => _title;
  set title(String? title) => _title = title;
  String? get moduleName => _moduleName;
  set moduleName(String? moduleName) => _moduleName = moduleName;
  String? get description => _description;
  set description(String? description) => _description = description;
  String? get startDate => _startDate;
  set startDate(String? startDate) => _startDate = startDate;
  String? get deadline => _deadline;
  set deadline(String? deadline) => _deadline = deadline;
  String? get targetFinishDate => _targetFinishDate;
  set targetFinishDate(String? targetFinishDate) =>
      _targetFinishDate = targetFinishDate;
  String? get status => _status;
  set status(String? status) => _status = status;
  String? get priority => _priority;
  set priority(String? priority) => _priority = priority;
  Map<String, dynamic>? get briefDocument => _briefDocument;
  set briefDocument(Map<String, dynamic>? briefDocument) => _briefDocument = briefDocument;
  String? get createdAt => _createdAt;
  set createdAt(String? createdAt) => _createdAt = createdAt;
  String? get updatedAt => _updatedAt;
  set updatedAt(String? updatedAt) => _updatedAt = updatedAt;
  int? get iV => _iV;
  set iV(int? iV) => _iV = iV;
  int? get totalTasks => _totalTasks;
  set totalTasks(int? totalTasks) => _totalTasks = totalTasks;
  int? get doneTasks => _doneTasks;
  set doneTasks(int? doneTasks) => _doneTasks = doneTasks;

  // get server_id or local_id for offline assignments
  String? get assignmentId => sId ?? (localId != null ? 'local_$localId' : null);

  Assignment.fromJson(Map<String, dynamic> json) {
    _sId = json['_id'];
    _userId = json['userId'];
    _title = json['title'];
    _moduleName = json['moduleName'];
    _description = json['description'];
    _startDate = json['startDate'];
    _deadline = json['deadline'];
    _targetFinishDate = json['targetFinishDate'];
    _status = json['status'];
    _priority = json['priority'];
    _briefDocument = json['briefDocument'];
    _createdAt = json['createdAt'];
    _updatedAt = json['updatedAt'];
    _iV = json['__v'];
    _totalTasks = json['totalTasks'];
    _doneTasks = json['doneTasks'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = _sId;
    data['userId'] = _userId;
    data['title'] = _title;
    data['moduleName'] = _moduleName;
    data['description'] = _description;
    data['startDate'] = _startDate;
    data['deadline'] = _deadline;
    data['targetFinishDate'] = _targetFinishDate;
    data['status'] = _status;
    data['priority'] = _priority;
    data['briefDocument'] = _briefDocument;
    data['createdAt'] = _createdAt;
    data['updatedAt'] = _updatedAt;
    data['__v'] = _iV;
    data['totalTasks'] = _totalTasks;
    data['doneTasks'] = _doneTasks;
    return data;
  }
}
