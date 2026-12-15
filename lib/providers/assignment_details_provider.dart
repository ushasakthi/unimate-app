import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unimate_app/data/repositories/reference_repository.dart';
import 'package:unimate_app/data/repositories/task_repository.dart';
import 'package:unimate_app/models/reference.dart';
import 'package:unimate_app/models/task.dart';

class AssignmentDetailsProvider with ChangeNotifier {
  final TaskRepository _taskRepository = TaskRepository();
  final ReferenceRepository _referenceRepository = ReferenceRepository();

  //_ private variable
  List<Task> _tasks = [];
  List<Reference> _references = [];

  // state for create, update delete
  bool _isSavingTask = false;
  String? _saveErrorTask;

  bool _isSavingReference = false;
  String? _saveErrorReference;

  // State for fetching tasks
  bool _isLoadingTasks = false;
  String? _taskError;

  // State for fetching references
  bool _isLoadingReferences = false;
  String? _referenceError;

  //getters
  List<Task> get tasks => _tasks;
  List<Reference> get references => _references;

  bool get isLoadingTasks => _isLoadingTasks;
  String? get taskError => _taskError;

  bool get isLoadingReferences => _isLoadingReferences;
  String? get referenceError => _referenceError;

  bool get isSavingTask => _isSavingTask;
  String? get saveErrorTask => _saveErrorTask;

  bool get isSavingReference => _isSavingReference;
  String? get saveErrorReference => _saveErrorReference;

  int get totalTasks => _tasks.length;
  int get doneTasks => _tasks.where((task) => task.isDone == true).length;

  bool _hasLoadedTasks = false;
  bool get hasLoadedTasks => _hasLoadedTasks;

  bool _isDisposed = false;

  //save if provider disposed or not
  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
  //if disposed dont show notification
  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  //get all tasks
  Future<bool> getAllTasks(String assignmentId) async {
    _isLoadingTasks = true;
    _taskError = null;
    notifyListeners(); //loading has started

    try {
      _tasks = await _taskRepository.findAllTasks(assignmentId);
      _hasLoadedTasks = true;
      return true;
    } catch (e) {
      _taskError = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoadingTasks = false;
      notifyListeners(); //loading has finished, rebuild again
    }
  }
  //create task
  Future<bool> createTask(String assignmentId, String title, String? dueDate,) async {
    _isSavingTask = true;
    _saveErrorTask = null;
    notifyListeners();
    //default sort order null and isDone false
    try {
      final task = await _taskRepository.createTask(assignmentId, title, dueDate, null, null);

      _tasks.add(task); //directly add to list
      return true;
    } catch (e) {
      _saveErrorTask = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSavingTask = false;
      notifyListeners();
    }
  }
  //update task
  Future<bool> updateTask(String id, {String? title, String? dueDate,int? sortOrder,
    bool? isDone,
    bool clearDueDate = false}) async {
    _isSavingTask = true;
    _saveErrorTask = null;
    notifyListeners();
    try {
      final task = await _taskRepository.updateTask(id,
        title: title,
        dueDate: dueDate,
        sortOrder: sortOrder,
        isDone: isDone,
        clearDueDate: clearDueDate);
      //find the position and update in list
      final index = _tasks.indexWhere((item) => item.sId == id);

      if (index != -1) {
        _tasks[index] = task;
      }
      return true;
    } catch (e) {
      _saveErrorTask = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSavingTask = false;
      notifyListeners();
    }
  }

  //delete task
  Future<bool> deleteTask(String id) async {
    _isSavingTask = true;
    _saveErrorTask = null;
    notifyListeners(); //loading has started

    try {
      await _taskRepository.deleteTask(id);

      _tasks.removeWhere((task) => task.sId == id);

      return true;
    } catch(e) {
      _saveErrorTask = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSavingTask = false;
      notifyListeners(); //loading has finished, rebuild again
    }
  }

  //get all reference
  Future<bool> getAllReferences(String assignmentId) async {
    _isLoadingReferences = true;
    _referenceError = null;
    notifyListeners(); //loading has started

    try {
      _references = await _referenceRepository.findAllReferences(assignmentId);
      return true;
    } catch (e) {
      _referenceError = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoadingReferences = false;
      notifyListeners(); //loading has finished, rebuild again
    }
  }
  //create reference
  Future<bool> createReference(String assignmentId, String title, String url, String? note) async {
    _isSavingReference = true;
    _saveErrorReference = null;
    notifyListeners();
    try {
      final reference = await _referenceRepository.createReference(assignmentId, title, url, note);

      _references.add(reference); //directly add to list
      return true;
    } catch (e) {
      _saveErrorReference = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSavingReference = false;
      notifyListeners();
    }
  }

  //update reference
  Future<bool> updateReference(String id, {String? title, String? url,String? note}) async {
    _isSavingReference = true;
    _saveErrorReference = null;
    notifyListeners();
    try {
      final reference = await _referenceRepository.updateReference(id,
          title: title,
          url: url,
          note: note);
      //find the position and update in list
      final index = _references.indexWhere((item) => item.sId == id);

      if (index != -1) {
        _references[index] = reference;
      }
      return true;
    } catch (e) {
      _saveErrorReference = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSavingReference = false;
      notifyListeners();
    }
  }

  //delete reference
  Future<bool> deleteReference(String id) async {
    _isSavingReference = true;
    _saveErrorReference = null;
    notifyListeners(); //loading has started

    try {
      await _referenceRepository.deleteReference(id);

      _references.removeWhere((reference) => reference.sId == id);

      return true;
    } catch(e) {
      _saveErrorReference = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSavingReference = false;
      notifyListeners(); //loading has finished, rebuild again
    }
  }
}
