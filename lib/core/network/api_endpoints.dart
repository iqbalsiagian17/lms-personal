class ApiEndpoints {
  ApiEndpoints._();

  // Auth
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  // App Config (Dynamic Theme Event)
  static const String appConfig = '/app-config';

  // Student
  static const String studentCourses = '/student/courses';
  static const String studentAssignments = '/student/assignments';
  static const String studentQuizzes = '/student/quizzes';
  static const String studentGrades = '/student/grades';

  // Lecturer
  static const String lecturerCourses = '/lecturer/courses';
  static const String lecturerGrading = '/lecturer/grading';
  static const String lecturerAttendance = '/lecturer/attendance';
}
