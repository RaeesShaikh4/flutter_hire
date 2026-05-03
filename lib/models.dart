class JobPost {
  final String rawText;
  final List<String> extractedEmails;
  final String title;
  final String company;
  final DateTime pastedAt;
  ApplicationStatus status;
  String? errorMessage;

  JobPost({
    required this.rawText,
    required this.extractedEmails,
    required this.title,
    required this.company,
    required this.pastedAt,
    this.status = ApplicationStatus.pending,
    this.errorMessage,
  });
}

enum ApplicationStatus { pending, sending, sent, failed, noEmail }

class UserProfile {
  final String name;
  final String phone;
  final String email;
  final String gmailAppPassword;
  final String experience;
  final String skills;
  final String linkedinUrl;
  final String portfolioUrl;
  final String coverLetterTemplate;
  final String resumePath;

  const UserProfile({
    this.name = '',
    this.phone = '',
    this.email = '',
    this.gmailAppPassword = '',
    this.experience = '1-3 years',
    this.skills = 'Flutter, Dart, Firebase, REST APIs, GetX, Bloc',
    this.linkedinUrl = '',
    this.portfolioUrl = '',
    this.coverLetterTemplate = '',
    this.resumePath = '',
  });

  UserProfile copyWith({
    String? name,
    String? phone,
    String? email,
    String? gmailAppPassword,
    String? experience,
    String? skills,
    String? linkedinUrl,
    String? portfolioUrl,
    String? coverLetterTemplate,
    String? resumePath,
  }) {
    return UserProfile(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      gmailAppPassword: gmailAppPassword ?? this.gmailAppPassword,
      experience: experience ?? this.experience,
      skills: skills ?? this.skills,
      linkedinUrl: linkedinUrl ?? this.linkedinUrl,
      portfolioUrl: portfolioUrl ?? this.portfolioUrl,
      coverLetterTemplate: coverLetterTemplate ?? this.coverLetterTemplate,
      resumePath: resumePath ?? this.resumePath,
    );
  }
}