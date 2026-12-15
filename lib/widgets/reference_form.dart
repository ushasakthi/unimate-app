import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:unimate_app/models/reference.dart';
import 'package:unimate_app/providers/assignment_details_provider.dart';

class ReferenceForm extends StatefulWidget {
  final String assignmentId;
  final Reference? reference; //pass only when edit

  const ReferenceForm({super.key, required this.assignmentId, this.reference});

  @override
  State<ReferenceForm> createState() => _ReferenceFormState();
}

class _ReferenceFormState extends State<ReferenceForm> {
  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final urlController = TextEditingController();
  final noteController = TextEditingController();

  // check form is in edit mode?
  bool get isEditMode => widget.reference != null;

  @override
  void initState() {
    super.initState();
    titleController.text = widget.reference?.title ?? '';
    urlController.text = widget.reference?.url ?? '';
    noteController.text = widget.reference?.note ?? '';
  }

  @override
  void dispose() {
    titleController.dispose();
    urlController.dispose();
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AssignmentDetailsProvider>(
      //rebuild form when provider state change
      builder: (context, provider, child) {
        return PopScope(
          canPop: !provider.isSavingReference, //when progress cant go back
          child: SingleChildScrollView( //scroll when keyboard is displsy
            padding: EdgeInsets.fromLTRB(20, 20, 20,
              MediaQuery.of(context).viewInsets.bottom + 20, //bottom padding for keyboardheight
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEditMode ? 'Edit Reference' : 'Add Reference',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 20),
                  //title input
                  TextFormField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Title *'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter reference title';
                      }
                      if (value.trim().length > 200) {
                        return 'Maximum 200 characters allowed';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  //url input
                  TextFormField(
                    controller: urlController,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(labelText: 'URL *'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter URL';
                      }

                      final uri = Uri.tryParse(value.trim());

                      if (uri == null || !['http', 'https'].contains(uri.scheme) || uri.host.isEmpty) {
                        return 'Please enter a valid HTTP or HTTPS URL';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  //note field
                  TextFormField(
                    controller: noteController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Note (Optional)',
                      alignLabelWithHint: true,
                    ),
                    validator: (value) {
                      if (value != null && value.trim().length > 1000) {
                        return 'Maximum 1000 characters allowed';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  const SizedBox(height: 8),
                  //cancel
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: provider.isSavingReference
                          ? null
                          : () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                  ),

                  SizedBox( //save button
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: provider.isSavingReference
                          ? null
                          : _saveReference,
                      child: provider.isSavingReference
                          ? const CircularProgressIndicator()
                          : Text(
                              isEditMode
                                  ? 'Update Reference'
                                  : 'Save Reference',
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  //save ref
  Future<void> _saveReference() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<AssignmentDetailsProvider>();

    if (provider.isSavingReference) return;

    final title = titleController.text.trim();
    final url = urlController.text.trim();
    final note = noteController.text.trim();

    bool success;

    if (isEditMode) {
      final id = widget.reference?.sId;
      if (id == null) return;

      success = await provider.updateReference(
        id,
        title: title,
        url: url,
        note: note,
      );
    } else {
      success = await provider.createReference(
        widget.assignmentId,
        title,
        url,
        note,
      );
    }

    if (!mounted) return;
    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.saveErrorReference ?? 'Failed to save reference',
          ),
        ),
      );
    }
  }
}
