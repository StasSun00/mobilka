class  UserProfile {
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

  // Создаем копию объекта с измененными полями
  UserProfile copyWith({
    String? firstName,
    String? lastName,
    String? avatarInitials,
    String? university,
    String? faculty,
    int? yearOfStudy,
    double? monthlyBudget,
  }) {
    return UserProfile(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      avatarInitials: avatarInitials ?? this.avatarInitials,
      university: university ?? this.university,
      faculty: faculty ?? this.faculty,
      yearOfStudy: yearOfStudy ?? this.yearOfStudy,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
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
  };

  // Для загрузки из JSON
  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    firstName: json['firstName'] ?? '',
    lastName: json['lastName'] ?? '',
    avatarInitials: json['avatarInitials'] ?? '',
    university: json['university'] ?? '',
    faculty: json['faculty'] ?? '',
    yearOfStudy: json['yearOfStudy'] ?? 1,
    monthlyBudget: json['monthlyBudget'] ?? 0,
  );

  // Дефолтный профиль, если файл пустой
  factory UserProfile.empty() => UserProfile(
    firstName: 'Влад',
    lastName: 'Рогоза',
    avatarInitials: 'ВР',
    university: 'ОмГТУ',
    faculty: 'Информационные системы и технологии',
    yearOfStudy: 2,
    monthlyBudget: 30000,
  );
}
