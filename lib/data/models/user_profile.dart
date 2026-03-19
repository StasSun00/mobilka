class UserProfile {
  String firstName;
  String lastName;
  String avatarInitials;
  String university;
  String faculty;
  int yearOfStudy;
  double monthlyBudget;

  UserProfile({
    required this.firstName,
    required this.lastName,
    required this.avatarInitials,
    required this.university,
    required this.faculty,
    required this.yearOfStudy,
    required this.monthlyBudget,
  });

  String get name => '$firstName $lastName';
}
