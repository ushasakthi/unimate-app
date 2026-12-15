import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unimate_app/data/repositories/assignment_repository.dart';
import 'package:unimate_app/models/assignment.dart';

class AssignmentProvider with ChangeNotifier {
  final AssignmentRepository _assignmentRepository = AssignmentRepository();

  //_ private variable
  List<Assignment> _assignments = [];
  Assignment? _selectedAssignment;

  bool _isLoading = false;
  String? _errorMessage;

  // state for create, update delete
  bool _isSaving = false;
  String? _saveError;

  String _search = '';
  String _status = '';
  String _priority = '';

  //getters
  List<Assignment> get assignments => _assignments;

  Assignment? get selectedAssignment => _selectedAssignment;

  String get search => _search;

  String get status => _status;

  String get priority => _priority;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  bool get isSaving => _isSaving;

  String? get saveError => _saveError;

  //when dropdown values change load assignents
  Future<void> setSearch(String search) async {
    _search = search;
    await getAllAssignments();
  }

  Future<void> setStatus(String status) async {
    _status = status;
    await getAllAssignments();
  }

  Future<void> setPriority(String priority) async {
    _priority = priority;
    await getAllAssignments();
  }

  //get all assignments
  Future<bool> getAllAssignments() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); //loading has started

    try {
      _assignments = await _assignmentRepository.findAllAssignments(
        _search,
        _status,
        _priority,
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners(); //loading has finished, rebuild again
    }
  }

  //get assignment
  Future<bool> getAssignment(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); //loading has started

    try {
      _selectedAssignment = await _assignmentRepository.findAssignment(id);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners(); //loading has finished, rebuild again
    }
  }

  //create assignment
  Future<bool> createAssignment(
    String title,
    String moduleName,
    String description,
    String startDate,
    String deadline,
    String? targetFinishDate,
    String priority,
  ) async {
    _isSaving = true;
    _saveError = null;
    notifyListeners(); //loading has started

    try {
      _selectedAssignment = await _assignmentRepository.createAssignment(
        title,
        moduleName,
        description,
        startDate,
        deadline,
        targetFinishDate,
        priority,
      );
      await getAllAssignments();
      return true;
    } catch (e) {
      _saveError = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners(); //loading has finished, rebuild again
    }
  }

  //update assignment
  Future<bool> updateAssignment(
    String id,
    String title,
    String moduleName,
    String description,
    String startDate,
    String deadline,
    String? targetFinishDate,
    String priority,
  ) async {
    _isSaving = true;
    _saveError = null;
    notifyListeners(); //loading has started

    try {
      _selectedAssignment = await _assignmentRepository.updateAssignment(
        id,
        title,
        moduleName,
        description,
        startDate,
        deadline,
        targetFinishDate,
        priority,
      );
      await getAllAssignments();
      return true;
    } catch (e) {
      _saveError = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners(); //loading has finished, rebuild again
    }
  }

  //update assignment status
  Future<bool> updateAssignmentStatus(String id, String status) async {
    _isSaving = true;
    _saveError = null;
    notifyListeners(); //loading has started

    try {
      _selectedAssignment = await _assignmentRepository.updateAssignmentStatus(
        id,
        status,
      );
      await getAllAssignments();
      return true;
    } catch (e) {
      _saveError = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners(); //loading has finished, rebuild again
    }
  }

  //delete status
  Future<bool> deleteAssignment(String id) async {
    _isSaving = true;
    _saveError = null;
    notifyListeners(); //loading has started

    try {
      await _assignmentRepository.deleteAssignment(id);

      _assignments.removeWhere((assignment) => assignment.sId == id);
      if (_selectedAssignment?.sId == id) {
        _selectedAssignment = null;
      }
      return true;
    } catch (e) {
      _saveError = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners(); //loading has finished, rebuild again
    }
  }

  void reset() {
    _assignments = [];
    _selectedAssignment = null;
    _search = '';
    _status = '';
    _priority = '';
    _isLoading = false;
    _isSaving = false;
    _errorMessage = null;
    _saveError = null;
    notifyListeners();
  }
}
