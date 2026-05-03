import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_job_mailer/app_theme.dart';
import 'package:flutter_job_mailer/models.dart';
import 'package:flutter_job_mailer/profile_service.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfileScreen extends StatefulWidget {
  final UserProfile profile;
  const ProfileScreen({super.key, required this.profile});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _passwordCtrl;
  late TextEditingController _skillsCtrl;
  late TextEditingController _linkedinCtrl;
  late TextEditingController _portfolioCtrl;
  late TextEditingController _coverLetterCtrl;
  late String _experience;
  bool _showPassword = false;
  bool _saving = false;
  String? resumePath;


Future<void> pickResume() async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['pdf'],
  );

  if (result != null) {
    setState(() {
      resumePath = result.files.single.path;
    });
  }
}

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _nameCtrl = TextEditingController(text: p.name);
    _emailCtrl = TextEditingController(text: p.email);
    _passwordCtrl = TextEditingController(text: p.gmailAppPassword);
    _skillsCtrl = TextEditingController(text: p.skills);
    _linkedinCtrl = TextEditingController(text: p.linkedinUrl);
    _portfolioCtrl = TextEditingController(text: p.portfolioUrl);
    _coverLetterCtrl = TextEditingController(text: p.coverLetterTemplate);
    _experience = p.experience;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final profile = UserProfile(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      gmailAppPassword: _passwordCtrl.text.trim(),
      experience: _experience,
      skills: _skillsCtrl.text.trim(),
      linkedinUrl: _linkedinCtrl.text.trim(),
      portfolioUrl: _portfolioCtrl.text.trim(),
      coverLetterTemplate: _coverLetterCtrl.text.trim(),
    );

    await ProfileService.saveProfile(profile);
    setState(() => _saving = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('✅ Profile saved!',
          style: GoogleFonts.spaceGrotesk(color: Colors.black, fontWeight: FontWeight.w600)),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
    }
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
        title: Text('Your Profile',
          style: GoogleFonts.spaceGrotesk(
            color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 18)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                ? const SizedBox(width: 16, height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                : const Text('Save Profile'),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppTheme.border),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _section('Personal Info', [
              _field('Full Name', _nameCtrl, 'John Doe', required: true),
              const SizedBox(height: 14),
              _field('Gmail Address', _emailCtrl, 'you@gmail.com',
                required: true, keyboard: TextInputType.emailAddress),
              const SizedBox(height: 14),
              _passwordField(),
              const SizedBox(height: 8),
              _infoBox('⚠️ Use a Gmail App Password (not your login password). Enable 2FA → Google Account → Security → App Passwords → Create one named "FlutterHire"'),
            ]),
            const SizedBox(height: 24),
            _section('Flutter Experience', [
              _label('Experience Level'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                children: ['Fresher', '1-3 years', '3+ years'].map((level) =>
                  ChoiceChip(
                    label: Text(level),
                    selected: _experience == level,
                    onSelected: (_) => setState(() => _experience = level),
                    selectedColor: AppTheme.primary.withOpacity(0.2),
                    backgroundColor: AppTheme.surfaceLight,
                    labelStyle: GoogleFonts.spaceGrotesk(
                      color: _experience == level ? AppTheme.primary : AppTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide(
                      color: _experience == level ? AppTheme.primary : AppTheme.border,
                    ),
                  ),
                ).toList(),
              ),
              const SizedBox(height: 14),
              _field('Key Skills (comma separated)', _skillsCtrl,
                'Flutter, Dart, Firebase, REST APIs, GetX, Bloc'),
            ]),
            const SizedBox(height: 24),
            _section('Links', [
              _field('LinkedIn URL', _linkedinCtrl, 'https://linkedin.com/in/yourname'),
              const SizedBox(height: 14),
              _field('Portfolio / GitHub URL', _portfolioCtrl, 'https://github.com/yourname'),
            ]),
            const SizedBox(height: 24),
            _section('Cover Letter Template (Optional)', [
              _infoBox('Use {name}, {company}, {title}, {skills}, {experience} as placeholders. Leave blank to use the auto-generated one.'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _coverLetterCtrl,
                maxLines: 10,
                style: GoogleFonts.firaCode(color: AppTheme.textPrimary, fontSize: 13, height: 1.6),
                decoration: const InputDecoration(
                  hintText: 'Dear Hiring Manager,\n\nI am {name} and I am applying for the {title} role at {company}...',
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(),
          style: GoogleFonts.spaceGrotesk(
            color: AppTheme.primary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 4),
        const Divider(color: AppTheme.border),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _label(String text) => Text(text,
    style: GoogleFonts.spaceGrotesk(
      color: AppTheme.textSecondary,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
    ),
  );

  Widget _field(String label, TextEditingController ctrl, String hint,
      {bool required = false, TextInputType keyboard = TextInputType.text}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboard,
      style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary, fontSize: 14),
      decoration: InputDecoration(labelText: label, hintText: hint),
      validator: required ? (v) => v!.trim().isEmpty ? '$label is required' : null : null,
    );
  }

  Widget _passwordField() {
    return TextFormField(
      controller: _passwordCtrl,
      obscureText: !_showPassword,
      style: GoogleFonts.firaCode(color: AppTheme.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        labelText: 'Gmail App Password',
        hintText: 'xxxx xxxx xxxx xxxx',
        suffixIcon: IconButton(
          icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility,
            color: AppTheme.textSecondary, size: 18),
          onPressed: () => setState(() => _showPassword = !_showPassword),
        ),
      ),
      validator: (v) => v!.trim().isEmpty ? 'App Password is required' : null,
    );
  }

  Widget _infoBox(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.warning.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.warning.withOpacity(0.25)),
      ),
      child: Text(text,
        style: GoogleFonts.spaceGrotesk(
          color: AppTheme.warning.withOpacity(0.9),
          fontSize: 12,
          height: 1.5,
        ),
      ),
    );
  }
}
