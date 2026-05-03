import 'package:flutter/material.dart';
import 'package:flutter_job_mailer/app_theme.dart';
import 'package:flutter_job_mailer/email_service.dart';
import 'package:flutter_job_mailer/models.dart';
import 'package:google_fonts/google_fonts.dart';
class JobCard extends StatelessWidget {
  final JobPost job;
  final VoidCallback onSend;
  final VoidCallback onDelete;
  final UserProfile profile;

  const JobCard({
    super.key,
    required this.job,
    required this.onSend,
    required this.onDelete,
    required this.profile,
  });

  Color get _statusColor {
    return switch (job.status) {
      ApplicationStatus.sent => AppTheme.success,
      ApplicationStatus.failed => AppTheme.error,
      ApplicationStatus.sending => AppTheme.primary,
      ApplicationStatus.noEmail => AppTheme.warning,
      ApplicationStatus.pending => AppTheme.accent,
    };
  }

  String get _statusLabel {
    return switch (job.status) {
      ApplicationStatus.sent => '✓ Sent',
      ApplicationStatus.failed => '✗ Failed',
      ApplicationStatus.sending => '⟳ Sending...',
      ApplicationStatus.noEmail => '⚠ No Email',
      ApplicationStatus.pending => '● Pending',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _statusColor.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _statusColor.withOpacity(0.3)),
                  ),
                  child: Icon(Icons.work_outline_rounded, color: _statusColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(job.title,
                        style: GoogleFonts.spaceGrotesk(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      Text(job.company,
                        style: GoogleFonts.spaceGrotesk(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _statusColor.withOpacity(0.3)),
                  ),
                  child: Text(_statusLabel,
                    style: GoogleFonts.spaceGrotesk(
                      color: _statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppTheme.textSecondary, size: 18),
                  onPressed: onDelete,
                  tooltip: 'Remove',
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppTheme.border),

          // Email chips and actions
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                if (job.extractedEmails.isEmpty)
                  Text('No recruiter email found',
                    style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.textSecondary, fontSize: 13,
                    ),
                  )
                else
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: job.extractedEmails.map((email) =>
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceLight,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.email_outlined, size: 12, color: AppTheme.primary),
                              const SizedBox(width: 6),
                              Text(email,
                                style: GoogleFonts.firaCode(
                                  color: AppTheme.textPrimary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).toList(),
                    ),
                  ),
                const Spacer(),

                // Preview cover letter button
                if (job.extractedEmails.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => _previewEmail(context),
                    icon: const Icon(Icons.preview_outlined, size: 14),
                    label: const Text('Preview'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.textSecondary,
                      textStyle: GoogleFonts.spaceGrotesk(fontSize: 12),
                    ),
                  ),

                if (job.status == ApplicationStatus.pending && job.extractedEmails.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: onSend,
                    icon: const Icon(Icons.send_rounded, size: 14),
                    label: const Text('Send'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      textStyle: GoogleFonts.spaceGrotesk(
                        fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                ],

                if (job.status == ApplicationStatus.sending) ...[
                  const SizedBox(width: 12),
                  const SizedBox(width: 16, height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primary)),
                ],

                if (job.status == ApplicationStatus.failed && job.errorMessage != null)
                  Tooltip(
                    message: job.errorMessage!,
                    child: const Icon(Icons.error_outline, color: AppTheme.error, size: 18),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _previewEmail(BuildContext context) {
    final body = EmailService.generateCoverLetter(profile, job);
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppTheme.border),
        ),
        child: SizedBox(
          width: 600,
          height: 500,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text('Email Preview',
                    style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                    onPressed: () => Navigator.pop(context),
                  ),
                ]),
                const Divider(color: AppTheme.border),
                const SizedBox(height: 8),
                Text('To: ${job.extractedEmails.join(', ')}',
                  style: GoogleFonts.firaCode(color: AppTheme.textSecondary, fontSize: 12)),
                Text('Subject: Application for ${job.title} Position — ${profile.name}',
                  style: GoogleFonts.firaCode(color: AppTheme.textSecondary, fontSize: 12)),
                const SizedBox(height: 12),
                const Divider(color: AppTheme.border),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    child: Text(body,
                      style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.textPrimary,
                        fontSize: 13,
                        height: 1.7,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
