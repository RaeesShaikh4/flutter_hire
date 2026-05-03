import 'package:flutter/material.dart';
import 'package:flutter_job_mailer/app_theme.dart';
import 'package:flutter_job_mailer/email_service.dart';
import 'package:flutter_job_mailer/models.dart';
import 'package:google_fonts/google_fonts.dart';

class PasteJobScreen extends StatefulWidget {
  final UserProfile profile;
  const PasteJobScreen({super.key, required this.profile});

  @override
  State<PasteJobScreen> createState() => _PasteJobScreenState();
}

class _PasteJobScreenState extends State<PasteJobScreen> {
  final _controller = TextEditingController();
  List<String> _foundEmails = [];
  String _title = '';
  String _company = '';
  bool _analyzed = false;

  void _analyze() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _foundEmails = EmailService.extractEmails(text);
      _title = EmailService.extractTitle(text);
      _company = EmailService.extractCompany(text);
      _analyzed = true;
    });
  }

  void _addJob() {
    if (_controller.text.trim().isEmpty) return;
    final job = JobPost(
      rawText: _controller.text.trim(),
      extractedEmails: _foundEmails,
      title: _title.isEmpty ? 'Flutter Developer' : _title,
      company: _company.isEmpty ? 'Unknown Company' : _company,
      pastedAt: DateTime.now(),
      status: _foundEmails.isEmpty ? ApplicationStatus.noEmail : ApplicationStatus.pending,
    );
    Navigator.pop(context, job);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textSecondary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Paste LinkedIn Job Post',
          style: GoogleFonts.spaceGrotesk(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppTheme.border),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Instructions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.07),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppTheme.primary, size: 18),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Go to LinkedIn → Find a Flutter Developer job post → Select all text (Ctrl+A) → Copy (Ctrl+C) → Paste below',
                      style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.primary.withOpacity(0.9),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Paste area
            Text('Job Post Content',
              style: GoogleFonts.spaceGrotesk(
                color: AppTheme.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: TextField(
                controller: _controller,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                style: GoogleFonts.firaCode(
                  color: AppTheme.textPrimary,
                  fontSize: 13,
                  height: 1.6,
                ),
                decoration: const InputDecoration(
                  hintText: 'Paste the full job post text here...',
                  alignLabelWithHint: true,
                ),
                onChanged: (_) => setState(() => _analyzed = false),
              ),
            ),
            const SizedBox(height: 16),

            // Analysis result
            if (_analyzed) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.work_outline, color: AppTheme.textSecondary, size: 16),
                      const SizedBox(width: 8),
                      Text(_title, style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                      )),
                      const SizedBox(width: 8),
                      Text('at $_company', style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.textSecondary, fontSize: 13,
                      )),
                    ]),
                    const SizedBox(height: 12),
                    if (_foundEmails.isEmpty)
                      Row(children: [
                        const Icon(Icons.warning_amber_rounded, color: AppTheme.warning, size: 16),
                        const SizedBox(width: 8),
                        Text('No recruiter email found in this post',
                          style: GoogleFonts.spaceGrotesk(color: AppTheme.warning, fontSize: 13)),
                      ])
                    else ...[
                      Text('📧 Found ${_foundEmails.length} email${_foundEmails.length > 1 ? 's' : ''}:',
                        style: GoogleFonts.spaceGrotesk(
                          color: AppTheme.success, fontSize: 13, fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ..._foundEmails.map((e) => Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(children: [
                          const SizedBox(width: 16),
                          const Icon(Icons.check_circle, color: AppTheme.success, size: 14),
                          const SizedBox(width: 8),
                          Text(e, style: GoogleFonts.firaCode(
                            color: AppTheme.success, fontSize: 13,
                          )),
                        ]),
                      )),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _analyze,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      side: const BorderSide(color: AppTheme.primary),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text('🔍 Analyze Post',
                      style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _analyzed ? _addJob : null,
                    child: Text('Add to Queue →',
                      style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
