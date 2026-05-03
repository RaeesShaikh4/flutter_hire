import 'package:flutter_job_mailer/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileService {
  static const _keyName = 'profile_name';
  static const _keyPhone = 'profile_phone';
  static const _keyEmail = 'profile_email';
  static const _keyPassword = 'profile_gmail_password';
  static const _keyExperience = 'profile_experience';
  static const _keySkills = 'profile_skills';
  static const _keyLinkedin = 'profile_linkedin';
  static const _keyPortfolio = 'profile_portfolio';
  static const _keyCoverLetter = 'profile_cover_letter';
  static const _keySeeded = 'profile_seeded_v1'; // 👈 first-launch flag

  /// 👇 YOUR RESUME — auto-loads on first run, then survives all app launches
  static const UserProfile defaultProfile = UserProfile(
    name: 'Raees Shaikh',
    phone: '+91 8208458928',
    email: 'raeesshaikh4222@gmail.com',
    gmailAppPassword: '', // fill manually for security (Gmail App Password)
    experience: '1-3 years',
    skills:
        'Flutter, Dart, iOS (Swift), BLoC, GetX, Provider, Firebase, '
        'REST APIs, WebSocket, Socket.IO, BLE, IoT',
    linkedinUrl: 'https://linkedin.com/in/raees-shaikh-407954215',
    portfolioUrl: 'https://github.com/RaeesShaikh4',
    coverLetterTemplate: '''Dear Hiring Manager,

I am {name}, a versatile and solution-oriented Mobile App Developer with {experience} of hands-on experience in iOS and Flutter development. I am excited to apply for the {title} role at {company}.

My core skills include: {skills}. I have built robust, user-centric applications featuring real-time communication (WebSocket, Socket.IO), Bluetooth Low Energy (BLE) integration for IoT, and clean state management using BLoC, GetX, and Provider.

I would love the opportunity to bring my cross-platform expertise to {company} and contribute to your mobile engineering efforts.

Phone: +91 8208458928
LinkedIn: https://linkedin.com/in/raees-shaikh-407954215
GitHub: https://github.com/RaeesShaikh4

Best regards,
{name}''',
  );

  /// Seeds defaults the FIRST time the app runs.
  /// After that, user edits are preserved across launches.
  static Future<void> _seedDefaultsIfNeeded(SharedPreferences prefs) async {
    if (prefs.getBool(_keySeeded) == true) return;

    final p = defaultProfile;
    await prefs.setString(_keyName, p.name);
    await prefs.setString(_keyPhone, p.phone);
    await prefs.setString(_keyEmail, p.email);
    await prefs.setString(_keyPassword, p.gmailAppPassword);
    await prefs.setString(_keyExperience, p.experience);
    await prefs.setString(_keySkills, p.skills);
    await prefs.setString(_keyLinkedin, p.linkedinUrl);
    await prefs.setString(_keyPortfolio, p.portfolioUrl);
    await prefs.setString(_keyCoverLetter, p.coverLetterTemplate);
    await prefs.setBool(_keySeeded, true);
  }

  static Future<UserProfile> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await _seedDefaultsIfNeeded(prefs); // 👈 auto-fill on first launch

    return UserProfile(
      name: prefs.getString(_keyName) ?? defaultProfile.name,
      phone: prefs.getString(_keyPhone) ?? defaultProfile.phone,
      email: prefs.getString(_keyEmail) ?? defaultProfile.email,
      gmailAppPassword:
          prefs.getString(_keyPassword) ?? defaultProfile.gmailAppPassword,
      experience: prefs.getString(_keyExperience) ?? defaultProfile.experience,
      skills: prefs.getString(_keySkills) ?? defaultProfile.skills,
      linkedinUrl: prefs.getString(_keyLinkedin) ?? defaultProfile.linkedinUrl,
      portfolioUrl:
          prefs.getString(_keyPortfolio) ?? defaultProfile.portfolioUrl,
      coverLetterTemplate:
          prefs.getString(_keyCoverLetter) ?? defaultProfile.coverLetterTemplate,
    );
  }

  static Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName, profile.name);
    await prefs.setString(_keyPhone, profile.phone);
    await prefs.setString(_keyEmail, profile.email);
    await prefs.setString(_keyPassword, profile.gmailAppPassword);
    await prefs.setString(_keyExperience, profile.experience);
    await prefs.setString(_keySkills, profile.skills);
    await prefs.setString(_keyLinkedin, profile.linkedinUrl);
    await prefs.setString(_keyPortfolio, profile.portfolioUrl);
    await prefs.setString(_keyCoverLetter, profile.coverLetterTemplate);
    await prefs.setBool(_keySeeded, true);
  }

  /// Resets everything back to defaults (handy for "Reset Profile" button)
  static Future<void> resetToDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await _seedDefaultsIfNeeded(prefs);
  }

  static Future<void> clearProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}