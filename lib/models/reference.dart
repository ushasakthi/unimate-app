class Reference {
  String? _sId;
  String? _assignmentId;
  String? _userId;
  String? _title;
  String? _url;
  String? _note;
  String? _createdAt;
  String? _updatedAt;
  int? _iV;

  Reference(
      {String? sId,
        String? assignmentId,
        String? userId,
        String? title,
        String? url,
        String? note,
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
    if (url != null) {
      this._url = url;
    }
    if (note != null) {
      this._note = note;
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
  String? get url => _url;
  set url(String? url) => _url = url;
  String? get note => _note;
  set note(String? note) => _note = note;
  String? get createdAt => _createdAt;
  set createdAt(String? createdAt) => _createdAt = createdAt;
  String? get updatedAt => _updatedAt;
  set updatedAt(String? updatedAt) => _updatedAt = updatedAt;
  int? get iV => _iV;
  set iV(int? iV) => _iV = iV;

  Reference.fromJson(Map<String, dynamic> json) {
    _sId = json['_id'];
    _assignmentId = json['assignmentId'];
    _userId = json['userId'];
    _title = json['title'];
    _url = json['url'];
    _note = json['note'];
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
    data['url'] = this._url;
    data['note'] = this._note;
    data['createdAt'] = this._createdAt;
    data['updatedAt'] = this._updatedAt;
    data['__v'] = this._iV;
    return data;
  }
}
