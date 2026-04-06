import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/gpa_models.dart';

class GPACalculatorService extends ChangeNotifier {
  final List<Semester> _semesters = [];
  double _cgpa = 0.0;
  final Uuid _uuid = const Uuid();

  List<Semester> get semesters => _semesters;
  double get cgpa => _cgpa;

  // Standard grade point mapping (can be customized)
  final Map<String, double> gradeScale = {
    'A+': 4.0, 'A': 4.0, 'A-': 3.7,
    'B+': 3.3, 'B': 3.0, 'B-': 2.7,
    'C+': 2.3, 'C': 2.0, 'C-': 1.7,
    'D+': 1.3, 'D': 1.0, 'F': 0.0,
  };

  // Quick Utility: Marks to GPA
  double calculateGPAFromMarks(double marks) {
    if (marks >= 85) return 4.0;
    if (marks >= 80) return 3.7;
    if (marks >= 75) return 3.3;
    if (marks >= 70) return 3.0;
    if (marks >= 65) return 2.7;
    if (marks >= 60) return 2.3;
    if (marks >= 55) return 2.0;
    if (marks >= 50) return 1.7;
    if (marks >= 45) return 1.3;
    if (marks >= 40) return 1.0;
    return 0.0;
  }

  String getGradeFromMarks(double marks) {
    if (marks >= 85) return 'A';
    if (marks >= 80) return 'A-';
    if (marks >= 75) return 'B+';
    if (marks >= 70) return 'B';
    if (marks >= 65) return 'B-';
    if (marks >= 60) return 'C+';
    if (marks >= 55) return 'C';
    if (marks >= 50) return 'C-';
    if (marks >= 45) return 'D+';
    if (marks >= 40) return 'D';
    return 'F';
  }

  void addSemester(String name, List<Subject> subjects) {
    double semesterTotalGP = 0.0;
    double semesterTotalCredits = 0;

    for (var subject in subjects) {
      semesterTotalGP += (subject.gradePoints * subject.credits);
      semesterTotalCredits += subject.credits;
    }

    double gpa = semesterTotalCredits > 0 ? (semesterTotalGP / semesterTotalCredits) : 0.0;

    _semesters.add(Semester(
      id: _uuid.v4(),
      name: name,
      subjects: subjects,
      semesterGPA: gpa,
    ));

    _calculateCGPA();
    notifyListeners();
  }

  void _calculateCGPA() {
    double totalGP = 0.0;
    double totalCredits = 0;

    for (var semester in _semesters) {
      for (var subject in semester.subjects) {
        totalGP += (subject.gradePoints * subject.credits);
        totalCredits += subject.credits;
      }
    }

    _cgpa = totalCredits > 0 ? (totalGP / totalCredits) : 0.0;
  }

  // GPA Prediction Logic
  double predictNeededGPA(double targetCGPA, int remainingCredits) {
    double currentTotalGP = 0.0;
    double currentTotalCredits = 0;

    for (var semester in _semesters) {
      for (var subject in semester.subjects) {
        currentTotalGP += (subject.gradePoints * subject.credits);
        currentTotalCredits += subject.credits;
      }
    }

    double totalExpectedCredits = currentTotalCredits + remainingCredits;
    double neededTotalGP = targetCGPA * totalExpectedCredits;
    double remainingGPNeeded = neededTotalGP - currentTotalGP;

    return remainingCredits > 0 ? (remainingGPNeeded / remainingCredits) : 0.0;
  }

  // Load from Firebase
  void setSemesters(List<Semester> semesters) {
    _semesters.clear();
    _semesters.addAll(semesters);
    _calculateCGPA();
    notifyListeners();
  }
}
