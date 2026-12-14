class Task {
  String? _sId;
  String? _assignmentId;
  String? _userId;
  String? _title;
  bool? _isDone;
  String? _dueDate;
  int? _sortOrder;
  String? _completedAt;
  String? _createdAt;
  String? _updatedAt;
  int? _iV;

  Task(
      {String? sId,
        String? assignmentId,
        String? userId,
        String? title,
        bool? isDone,
        String? dueDate,
        int? sortOrder,
        String? completedAt,
        String? createdAt,
        String? updatedAt,
        int? iV}) {
    if (sId != null) {
      this._sId = sId;
    }
    if (assignmentId != null) {
      this._assignmentId = assignmentId;
    }
    if (userId != null) {
      this._userId = userId;
    }
    if (title != null) {
      this._title = title;
    }
    if (isDone != null) {
      this._isDone = isDone;
    }
    if (dueDate != null) {
      this._dueDate = dueDate;
    }
    if (sortOrder != null) {
      this._sortOrder = sortOrder;
    }
    if (completedAt != null) {
      this._completedAt = completedAt;
    }
    if (createdAt != null) {
      this._createdAt = createdAt;
    }
    if (updatedAt != null) {
      this._updatedAt = updatedAt;
    }
    if (iV != null) {
      this._iV = iV;
    }
  }

  String? get sId => _sId;
  set sId(String? sId) => _sId = sId;
  String? get assignmentId => _assignmentId;
  set assignmentId(String? assignmentId) => _assignmentId = assignmentId;
  String? get userId => _userId;
  set userId(String? userId) => _userId = userId;
  String? get title => _title;
  set title(String? title) => _title = title;
  bool? get isDone => _isDone;
  set isDone(bool? isDone) => _isDone = isDone;
  String? get dueDate => _dueDate;
  set dueDate(String? dueDate) => _dueDate = dueDate;
  int? get sortOrder => _sortOrder;
  set sortOrder(int? sortOrder) => _sortOrder = sortOrder;
  String? get completedAt => _completedAt;
  set completedAt(String? completedAt) => _completedAt = completedAt;
  String? get createdAt => _createdAt;
  set createdAt(String? createdAt) => _createdAt = createdAt;
  String? get updatedAt => _updatedAt;
  set updatedAt(String? updatedAt) => _updatedAt = updatedAt;
  int? get iV => _iV;
  set iV(int? iV) => _iV = iV;

  Task.fromJson(Map<String, dynamic> json) {
    _sId = json['_id'];
    _assignmentId = json['assignmentId'];
    _userId = json['userId'];
    _title = json['title'];
    _isDone = json['isDone'];
    _dueDate = json['dueDate'];
    _sortOrder = json['sortOrder'];
    _completedAt = json['completedAt'];
    _createdAt = json['createdAt'];
    _updatedAt = json['updatedAt'];
    _iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this._sId;
    data['assignmentId'] = this._assignmentId;
    data['userId'] = this._userId;
    data['title'] = this._title;
    data['isDone'] = this._isDone;
    data['dueDate'] = this._dueDate;
    data['sortOrder'] = this._sortOrder;
    data['completedAt'] = this._completedAt;
    data['createdAt'] = this._createdAt;
    data['updatedAt'] = this._updatedAt;
    data['__v'] = this._iV;
    return data;
  }
}
