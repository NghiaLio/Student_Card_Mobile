import 'package:equatable/equatable.dart';

class SemesterGpaPoint extends Equatable {
  const SemesterGpaPoint({required this.label, required this.gpa});

  final String label;
  final double gpa;

  @override
  List<Object?> get props => <Object?>[label, gpa];
}
