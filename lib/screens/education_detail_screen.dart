import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';

class EducationDetailScreen extends StatelessWidget {
  const EducationDetailScreen({required this.education, super.key});

  final Education education;

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gpaLabel = (education.gpa != null && education.gpa!.isNotEmpty)
        ? education.gpa!
        : '-';
    final endedAtLabel = education.isCurrent
        ? 'Present'
        : (education.endedAt ?? '-');
    final starredByLabel = education.starredByNames.isNotEmpty
        ? education.starredByNames
        : '-';

    return Scaffold(
      appBar: AppBar(
        title: Text(education.institution),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              education.institution,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              education.degree,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Chip(
              label: Text(
                education.isCurrent ? 'Current / Ongoing' : 'Completed',
              ),
            ),
            const Divider(height: 24),
            _buildDetailRow(context, 'ID', education.id ?? '-'),
            _buildDetailRow(context, 'GPA', gpaLabel),
            _buildDetailRow(context, 'Start Date', education.startedAt),
            _buildDetailRow(context, 'End Date', endedAtLabel),
            _buildDetailRow(context, 'Stars', '${education.starCount}'),
            _buildDetailRow(
              context,
              'Starred by You',
              education.isStarred ? 'Yes' : 'No',
            ),
            _buildDetailRow(context, 'Starred By', starredByLabel),
          ],
        ),
      ),
    );
  }
}
