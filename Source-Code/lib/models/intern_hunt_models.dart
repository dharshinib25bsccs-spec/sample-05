/// Type of organization offering an internship.
enum OrganizationType {
  company('Company'),
  startup('Startup'),
  ngo('NGO');

  const OrganizationType(this.label);
  final String label;
}

/// Work arrangement for an internship.
enum WorkMode {
  remote('Remote'),
  hybrid('Hybrid'),
  onsite('On-site');

  const WorkMode(this.label);
  final String label;
}

/// Current status of a student's internship application.
enum ApplicationStatus {
  saved('Saved'),
  applied('Applied'),
  underReview('Under Review'),
  shortlisted('Shortlisted'),
  interviewing('Interviewing'),
  offered('Offered'),
  rejected('Rejected');

  const ApplicationStatus(this.label);
  final String label;
}

/// Structured model representing an internship listing.
class Internship {
  const Internship({
    required this.id,
    required this.title,
    required this.organization,
    required this.orgType,
    required this.location,
    required this.workMode,
    required this.duration,
    required this.stipend,
    required this.deadline,
    required this.skills,
    required this.description,
    this.isVerified = true,
  });

  final String id;
  final String title;
  final String organization;
  final OrganizationType orgType;
  final String location;
  final WorkMode workMode;
  final String duration;
  final String stipend;
  final String deadline;
  final List<String> skills;
  final String description;
  final bool isVerified;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'organization': organization,
        'orgType': orgType.name,
        'location': location,
        'workMode': workMode.name,
        'duration': duration,
        'stipend': stipend,
        'deadline': deadline,
        'skills': skills,
        'description': description,
        'isVerified': isVerified,
      };
}

/// Structured model representing a student profile.
class StudentProfile {
  const StudentProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.college,
    required this.degree,
    required this.graduationYear,
    required this.bio,
    required this.skills,
    required this.preferredLocations,
    required this.preferredRoles,
    this.portfolioUrl,
    this.linkedInUrl,
  });

  final String id;
  final String fullName;
  final String email;
  final String college;
  final String degree;
  final int graduationYear;
  final String bio;
  final List<String> skills;
  final List<String> preferredLocations;
  final List<String> preferredRoles;
  final String? portfolioUrl;
  final String? linkedInUrl;

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'college': college,
        'degree': degree,
        'graduationYear': graduationYear,
        'bio': bio,
        'skills': skills,
        'preferredLocations': preferredLocations,
        'preferredRoles': preferredRoles,
        'portfolioUrl': portfolioUrl,
        'linkedInUrl': linkedInUrl,
      };
}

/// Structured model linking a student application to an internship.
class InternshipApplication {
  const InternshipApplication({
    required this.id,
    required this.internshipId,
    required this.status,
    required this.appliedDate,
    required this.lastUpdated,
    this.notes,
  });

  final String id;
  final String internshipId;
  final ApplicationStatus status;
  final String appliedDate;
  final String lastUpdated;
  final String? notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'internshipId': internshipId,
        'status': status.name,
        'appliedDate': appliedDate,
        'lastUpdated': lastUpdated,
        'notes': notes,
      };
}

/// Structured model representing a verified intern review.
class InternReview {
  const InternReview({
    required this.id,
    required this.internshipId,
    required this.organization,
    required this.reviewerName,
    required this.role,
    required this.rating,
    required this.title,
    required this.comment,
    required this.date,
    this.isVerified = true,
  });

  final String id;
  final String internshipId;
  final String organization;
  final String reviewerName;
  final String role;
  final double rating;
  final String title;
  final String comment;
  final String date;
  final bool isVerified;

  Map<String, dynamic> toJson() => {
        'id': id,
        'internshipId': internshipId,
        'organization': organization,
        'reviewerName': reviewerName,
        'role': role,
        'rating': rating,
        'title': title,
        'comment': comment,
        'date': date,
        'isVerified': isVerified,
      };
}
