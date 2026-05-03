import 'package:flutter/material.dart';
import 'package:flutter_job_mailer/app_theme.dart';
import 'package:flutter_job_mailer/email_service.dart';
import 'package:flutter_job_mailer/job_card.dart';
import 'package:flutter_job_mailer/models.dart';
import 'package:flutter_job_mailer/profile_service.dart';
import 'package:flutter_job_mailer/stat_chip.dart';
import 'package:google_fonts/google_fonts.dart';
import 'profile_screen.dart';
import 'paste_job_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final List<JobPost> _jobs = [];
  UserProfile _profile = UserProfile();
  bool _isSendingAll = false;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final p = await ProfileService.loadProfile();
    setState(() => _profile = p);
  }

  void _openPasteScreen() async {
    final result = await Navigator.push<JobPost>(
      context,
      MaterialPageRoute(builder: (_) => PasteJobScreen(profile: _profile)),
    );
    if (result != null) {
      setState(() => _jobs.insert(0, result));
    }
  }

  void _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProfileScreen(profile: _profile)),
    );
    _loadProfile();
  }

  Future<void> _sendAll() async {
    if (_profile.email.isEmpty || _profile.gmailAppPassword.isEmpty) {
      _showSnack('⚠️ Please complete your profile first', AppTheme.warning);
      return;
    }

    setState(() => _isSendingAll = true);

    for (final job in _jobs) {
      if (job.status == ApplicationStatus.pending && job.extractedEmails.isNotEmpty) {
        setState(() => job.status = ApplicationStatus.sending);
        try {
          for (final email in job.extractedEmails) {
            await EmailService.sendApplicationEmail(
              profile: _profile,
              job: job,
              recipientEmail: email,
            );
          }
          setState(() => job.status = ApplicationStatus.sent);
        } catch (e) {
          setState(() {
            job.status = ApplicationStatus.failed;
            job.errorMessage = e.toString();
          });
        }
      }
    }

    setState(() => _isSendingAll = false);
    _showSnack('✅ All applications processed!', AppTheme.success);
  }

  Future<void> _sendSingle(JobPost job) async {
    if (_profile.email.isEmpty || _profile.gmailAppPassword.isEmpty) {
      _showSnack('⚠️ Please complete your profile first', AppTheme.warning);
      return;
    }

    setState(() => job.status = ApplicationStatus.sending);
    try {
      for (final email in job.extractedEmails) {
        await EmailService.sendApplicationEmail(
          profile: _profile,
          job: job,
          recipientEmail: email,
        );
      }
      setState(() => job.status = ApplicationStatus.sent);
      _showSnack('✅ Application sent!', AppTheme.success);
    } catch (e) {
      setState(() {
        job.status = ApplicationStatus.failed;
        job.errorMessage = e.toString();
      });
      _showSnack('❌ Failed: ${e.toString()}', AppTheme.error);
    }
  }

  void _removeJob(JobPost job) {
    setState(() => _jobs.remove(job));
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.spaceGrotesk(color: Colors.black, fontWeight: FontWeight.w600)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  int get _sentCount => _jobs.where((j) => j.status == ApplicationStatus.sent).length;
  int get _pendingCount => _jobs.where((j) => j.status == ApplicationStatus.pending && j.extractedEmails.isNotEmpty).length;
  int get _noEmailCount => _jobs.where((j) => j.extractedEmails.isEmpty).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Column(
        children: [
          _buildTopBar(),
          _buildStatsRow(),
          Expanded(
            child: _jobs.isEmpty ? _buildEmptyState() : _buildJobList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          // Logo
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.flutter_dash, color: AppTheme.primary, size: 20),
                const SizedBox(width: 8),
                Text('FlutterHire',
                  style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text('Job Mailer',
            style: GoogleFonts.spaceGrotesk(
              color: AppTheme.textSecondary,
              fontSize: 14,
            ),
          ),
          const Spacer(),
          // Profile check indicator
          if (_profile.name.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppTheme.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.success.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, color: AppTheme.success, size: 14),
                  const SizedBox(width: 6),
                  Text(_profile.name,
                    style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.success,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          _topButton(Icons.person_outline, 'Profile', _openProfile),
          const SizedBox(width: 10),
          _topButton(Icons.add, 'Paste Job', _openPasteScreen, isPrimary: true),
          if (_pendingCount > 0) ...[
            const SizedBox(width: 10),
            ElevatedButton.icon(
              onPressed: _isSendingAll ? null : _sendAll,
              icon: _isSendingAll
                ? const SizedBox(width: 16, height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                : const Icon(Icons.send_rounded, size: 16),
              label: Text('Send All ($_pendingCount)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accent,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _topButton(IconData icon, String label, VoidCallback onTap, {bool isPrimary = false}) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: isPrimary ? AppTheme.primary : AppTheme.textSecondary,
        side: BorderSide(
          color: isPrimary ? AppTheme.primary.withOpacity(0.5) : AppTheme.border,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w600, fontSize: 13),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
      color: AppTheme.surface,
      child: Row(
        children: [
          StatChip(label: 'Total', value: _jobs.length, color: AppTheme.textSecondary),
          const SizedBox(width: 12),
          StatChip(label: 'Pending', value: _pendingCount, color: AppTheme.warning),
          const SizedBox(width: 12),
          StatChip(label: 'Sent', value: _sentCount, color: AppTheme.success),
          const SizedBox(width: 12),
          StatChip(label: 'No Email', value: _noEmailCount, color: AppTheme.error),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (_, child) => Opacity(
              opacity: 0.4 + (_pulseController.value * 0.4),
              child: child,
            ),
            child: const Icon(Icons.work_outline_rounded,
              color: AppTheme.primary, size: 64),
          ),
          const SizedBox(height: 20),
          Text('No job posts yet',
            style: GoogleFonts.spaceGrotesk(
              color: AppTheme.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text('Copy a LinkedIn job post and paste it here',
            style: GoogleFonts.spaceGrotesk(
              color: AppTheme.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: _openPasteScreen,
            icon: const Icon(Icons.content_paste_rounded, size: 18),
            label: const Text('Paste Job Post'),
          ),
        ],
      ),
    );
  }

  Widget _buildJobList() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _jobs.length,
      itemBuilder: (_, i) => JobCard(
        job: _jobs[i],
        onSend: () => _sendSingle(_jobs[i]),
        onDelete: () => _removeJob(_jobs[i]),
        profile: _profile,
      ),
    );
  }
}
