enum UserRole {
  student,
  lecturer;

  static UserRole? fromString(String? value) {
    return switch (value?.toLowerCase()) {
      'student' => UserRole.student,
      'lecturer' => UserRole.lecturer,
      _ => null,
    };
  }
}
