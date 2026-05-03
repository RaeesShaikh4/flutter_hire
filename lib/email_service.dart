import 'dart:io';

import 'package:flutter_job_mailer/models.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class EmailService {
  /// Extracts all email addresses from raw text using regex
  static List<String> extractEmails(String text) {
    final regex = RegExp(
      r'\b[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}\b',
    );
    final matches = regex.allMatches(text);
    final emails = matches.map((m) => m.group(0)!).toSet().toList();
    // Filter out common false positives
    return emails.where((e) =>
      !e.endsWith('.png') &&
      !e.endsWith('.jpg') &&
      !e.endsWith('.svg') &&
      !e.contains('example.com') &&
      !e.contains('sentry.io')
    ).toList();
  }

  /// Extracts a job title guess from text
  static String extractTitle(String text) {
    final patterns = [
      RegExp(r'(Senior |Junior |Lead |Mid-Level )?(Flutter Developer|Flutter Engineer|Mobile Developer|Mobile Engineer)', caseSensitive: false),
      RegExp(r'(Hiring|Looking for|We need).{0,30}(Flutter|Mobile)', caseSensitive: false),
    ];
    for (final p in patterns) {
      final m = p.firstMatch(text);
      if (m != null) return m.group(0)!.trim();
    }
    return 'Flutter Developer';
  }

  /// Extracts company name guess from text
  static String extractCompany(String text) {
    final patterns = [
      RegExp(r'at ([A-Z][a-zA-Z0-9\s&.]{2,30})(,|\s+is|\s+are|\s+we)', ),
      RegExp(r'([A-Z][a-zA-Z0-9\s]{2,20})\s+is hiring'),
    ];
    for (final p in patterns) {
      final m = p.firstMatch(text);
      if (m != null) return m.group(1)!.trim();
    }
    return 'the company';
  }

  /// Generates a personalized cover letter
  static String generateCoverLetter(UserProfile profile, JobPost job) {
    if (profile.coverLetterTemplate.isNotEmpty) {
      return profile.coverLetterTemplate
          .replaceAll('{name}', profile.name)
          .replaceAll('{phone}', profile.phone)        // 👈 add
          .replaceAll('{company}', job.company)
          .replaceAll('{title}', job.title)
          .replaceAll('{skills}', profile.skills)
          .replaceAll('{experience}', profile.experience);
    }

    return '''Dear Hiring Manager / Recruiter,

I am writing to express my interest in the ${job.title} position at ${job.company}. I came across your job posting and believe my background in Flutter development makes me a strong candidate for this role.

I have ${profile.experience} of experience building high-quality cross-platform mobile applications using Flutter and Dart. My core skill set includes: ${profile.skills}.

Throughout my career, I have focused on delivering clean, maintainable code with great user experiences — from responsive UI design to integrating complex backend APIs and state management solutions.

I am passionate about Flutter's ecosystem and stay current with the latest updates and best practices. I am excited about the opportunity to bring my skills to ${job.company} and contribute to your mobile development efforts.

I would love to discuss how my experience aligns with your needs. Please find my details below.

${profile.linkedinUrl.isNotEmpty ? 'LinkedIn: ${profile.linkedinUrl}' : ''}
${profile.portfolioUrl.isNotEmpty ? 'Portfolio: ${profile.portfolioUrl}' : ''}

Thank you for your time and consideration. I look forward to hearing from you!

Best regards,
${profile.name}
${profile.email}
${profile.phone.isNotEmpty ? profile.phone : ''}''';
  }

  /// Sends an application email via Gmail SMTP
  static Future<void> sendApplicationEmail({
    required UserProfile profile,
    required JobPost job,
    required String recipientEmail,
  }) async {
    final smtpServer = gmail(profile.email, profile.gmailAppPassword);

    final body = generateCoverLetter(profile, job);
    final subject = 'Application for ${job.title} Position — ${profile.name}';

    final message = Message()
      ..from = Address(profile.email, profile.name)
      ..recipients.add(recipientEmail)
      ..subject = subject
      ..text = body;
    
    if (profile.resumePath.isNotEmpty) {
      message.attachments.add(FileAttachment(File(profile.resumePath)));
    }

    await send(message, smtpServer);
  }
}
