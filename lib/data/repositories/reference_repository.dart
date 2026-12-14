import 'package:unimate_app/models/reference.dart';
import 'package:unimate_app/services/reference_service.dart';
import 'package:unimate_app/services/token_storage.dart';

class ReferenceRepository {
  //call reference service
  final ReferenceService _referenceService = ReferenceService();
  final TokenStorage _tokenStorage = TokenStorage();


  Future<List<Reference>> findAllReferences(String assignmentId) async {
    final token = await _getToken();

    return await _referenceService.findAll(token, assignmentId);
  }

  Future<Reference> createReference(String assignmentId, String title, String url, String? note) async {
    final token = await _getToken();

    return await _referenceService.create(token, assignmentId, title, url,note);
  }

  //passing optional parameters
  Future<Reference> updateReference(String id, {String? title, String? url, String? note}) async {
    final token = await _getToken();

    return await _referenceService.update(token, id,
        title:title,url:url,note:note);
  }

  Future<void> deleteReference(String id) async {
    final token = await _getToken();

    return await _referenceService.delete(token, id);
  }

  Future<String> _getToken() async {
    final token = await _tokenStorage.getToken();
    if (token == null) {
      throw Exception('Please log in again');
    }
    return token;
  }
}