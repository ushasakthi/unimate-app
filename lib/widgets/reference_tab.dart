import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:unimate_app/core/app_colors.dart';
import 'package:unimate_app/models/reference.dart';
import 'package:unimate_app/providers/assignment_details_provider.dart';
import 'package:unimate_app/widgets/reference_form.dart';
import 'package:url_launcher/url_launcher.dart';

class ReferenceTab extends StatefulWidget {
  final String assignmentId;

  const ReferenceTab({super.key, required this.assignmentId});

  @override
  State<ReferenceTab> createState() => _ReferenceTabState();
}

class _ReferenceTabState extends State<ReferenceTab> {
  @override
  Widget build(BuildContext context) {
    //rebuild reference tab when provider state change
    return Consumer<AssignmentDetailsProvider>(
      builder: (context, provider, child) {
        return _buildReferenceTab(provider);
      },
    );
  }

  //reference list and add ref button
  Widget _buildReferenceTab(AssignmentDetailsProvider provider) {
    if (provider.isLoadingReferences) { //loader
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.referenceError != null) {  //show api errors
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(provider.referenceError!),
            TextButton(
              onPressed: () {
                provider.getAllReferences(widget.assignmentId);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: provider.references.isEmpty
              ? const Center(child: Text('No references added yet'))
              : ListView.builder(
            itemCount: provider.references.length,
            itemBuilder: (context, index) { //loop and show
              final reference = provider.references[index];
              return _buildReferenceItem(reference, provider);
            },
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(  //add button
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: provider.isSavingReference
                ? null
                : () => _showReferenceForm(),
            icon: const Icon(Icons.add),
            label: const Text('Add Reference'),
          ),
        ),
      ],
    );
  }

  //ref item card ui
  Widget _buildReferenceItem(Reference reference, AssignmentDetailsProvider provider,) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.link),
        title: Text(reference.title ?? ''),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell( //clicable text
              onTap: () => _openReferenceUrl(reference.url),
              child: Text(
                reference.url ?? '',
                style: const TextStyle(
                  color: AppColors.primary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            if (reference.note?.trim().isNotEmpty == true) ...[
              const SizedBox(height: 8),
              Text(reference.note!),
            ],
          ],
        ),
        trailing: PopupMenuButton<String>( // end of row edit and delete options
          enabled: !provider.isSavingReference,
          onSelected: (value) {
            if (value == 'edit') {
              _showReferenceForm(reference: reference);
            } else if (value == 'delete') {
              _deleteReference(reference);
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }

  //open ref URL in  external browser
  Future<void> _openReferenceUrl(String? url) async {
    final uri = Uri.tryParse(url ?? '');

    if (uri == null || !['http', 'https'].contains(uri.scheme) || uri.host.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Invalid URL')));
      return;
    }

    try {
      final success = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!success) {
        throw Exception('Unable to open URL');
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Unable to open URL')));
    }
  }

  //deletion
  Future<void> _deleteReference(Reference reference) async {
    final id = reference.sId;
    if (id == null) return;

    final provider = context.read<AssignmentDetailsProvider>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Reference'),
          content: Text(
            'Are you sure you want to delete "${reference.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted || provider.isSavingReference) {
      return;
    }

    final success = await provider.deleteReference(id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Reference deleted successfully'
              : provider.saveErrorReference ?? 'Failed to delete reference',
        ),
      ),
    );
  }
  //open ref form to add / edit a reference
  Future<void> _showReferenceForm({Reference? reference}) async {
    final provider = context.read<AssignmentDetailsProvider>();

    final success = await showModalBottomSheet<bool>(
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      context: context,
      builder: (sheetContext) {
        return ChangeNotifierProvider.value(
          value: provider,
          child: ReferenceForm( //pass exsiting content
            assignmentId: widget.assignmentId,
            reference: reference,
          ),
        );
      },
    );

    if (!mounted || success != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          reference != null
              ? 'Reference updated successfully'
              : 'Reference added successfully',
        ),
      ),
    );
  }
}
