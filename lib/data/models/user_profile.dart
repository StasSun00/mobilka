class  UserProfile {
  String firstName;
  String lastName;
  String avatarInitials;
  String university;
  String faculty;
  int yearOfStudy;
  double monthlyBudget;
  String email;

  UserProfile({
    required this.firstName,
    required this.lastName,
    required this.avatarInitials,
    required this.university,
    required this.faculty,
    required this.yearOfStudy,
    required this.monthlyBudget,
    required this.email,
  });

  String get name => '$firstName $lastName';

  // Создаем копию объекта с измененными полями
  UserProfile copyWith({
    String? firstName,
    String? lastName,
    String? avatarInitials,
    String? university,
    String? faculty,
    int? yearOfStudy,
    double? monthlyBudget,
    String? email,
  }) {
    return UserProfile(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      avatarInitials: avatarInitials ?? this.avatarInitials,
      university: university ?? this.university,
      faculty: faculty ?? this.faculty,
      yearOfStudy: yearOfStudy ?? this.yearOfStudy,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      email: email ?? this.email,
    );
  }

  // Для сохранения в JSON
  Map<String, dynamic> toJson() => {
    'firstName': firstName,
    'lastName': lastName,
    'avatarInitials': avatarInitials,
    'university': university,
    'faculty': faculty,
    'yearOfStudy': yearOfStudy,
    'monthlyBudget': monthlyBudget,
    'email': email,
  };

  // Для загрузки из JSON
  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    firstName: json['firstName'] ?? '',
    lastName: json['lastName'] ?? '',
    avatarInitials: json['avatarInitials'] ?? '',
    university: json['university'] ?? '',
    faculty: json['faculty'] ?? '',
    yearOfStudy: json['yearOfStudy'] ?? 1,
    monthlyBudget: (json['monthlyBudget'] as num?)?.toDouble() ?? 0,
    email: json['email'] ?? '',
  );

  // Дефолтный профиль, если файл пустой
  factory UserProfile.empty() => UserProfile(
    firstName: 'Иван',
    lastName: 'Студентов',
    avatarInitials: 'ИС',
    university: 'ОмГТУ',
    faculty: 'Информационные системы и технологии',
    yearOfStudy: 2,
    monthlyBudget: 30000,
    email: 'student@example.com',
  );
}
