import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../models/gpa_models.dart';
import '../services/gpa_firestore_service.dart';
import '../utils/gpa_theme.dart';

class AddSemesterScreen extends StatefulWidget {
  const AddSemesterScreen({super.key});

  @override
  State<AddSemesterScreen> createState() => _AddSemesterScreenState();
}

class _AddSemesterScreenState extends State<AddSemesterScreen> {
  final TextEditingController _nameController = TextEditingController(text: 'New Semester');
  final List<Subject> _tempSubjects = [];
  final GPAFirestoreService _firestore = GPAFirestoreService();
  final Uuid _uuid = const Uuid();

  final Map<String, double> _gradePoints = {
    'A+': 4.0, 'A': 4.0, 'A-': 3.7,
    'B+': 3.3, 'B': 3.0, 'B-': 2.7,
    'C+': 2.3, 'C': 2.0, 'C-': 1.7,
    'D+': 1.3, 'D': 1.0, 'F': 0.0,
  };

  void _addSubject() {
    setState(() {
      _tempSubjects.add(Subject(
        id: _uuid.v4(),
        name: 'New Subject',
        credits: 3,
        grade: 'A',
        gradePoints: 4.0,
      ));
    });
  }

  void _saveAll() async {
    if (_tempSubjects.isEmpty) return;

    double semesterTotalGP = 0.0;
    int semesterTotalCredits = 0;

    for (var sub in _tempSubjects) {
      semesterTotalGP += (sub.gradePoints * sub.credits);
      semesterTotalCredits += sub.credits;
    }

    double gpa = semesterTotalCredits > 0 ? (semesterTotalGP / semesterTotalCredits) : 0.0;

    final semester = Semester(
      id: _uuid.v4(),
      name: _nameController.text,
      subjects: _tempSubjects,
      semesterGPA: gpa,
    );

    await _firestore.saveSemester(semester);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GPAAppTheme.backgroundColor,
      appBar: AppBar(
        title: Text('New Semester', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Name your semester:', style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey.shade600)),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  hintText: 'Semester 1',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Subjects', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                  TextButton.icon(
                    onPressed: _addSubject,
                    icon: const Icon(Icons.add_circle_outline, color: GPAAppTheme.primaryColor),
                    label: Text('Add Subject', style: GoogleFonts.outfit(color: GPAAppTheme.primaryColor, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _tempSubjects.length,
                itemBuilder: (context, index) {
                  return _buildSubjectRow(index);
                },
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveAll,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GPAAppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: Text('Save Semester', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubjectRow(int index) {
    var subject = _tempSubjects[index];
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    onChanged: (v) => _tempSubjects[index] = Subject(
                      id: subject.id,
                      name: v,
                      credits: subject.credits,
                      grade: subject.grade,
                      gradePoints: subject.gradePoints,
                    ),
                    decoration: InputDecoration(hintText: 'Subject Name', border: InputBorder.none),
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _tempSubjects.removeAt(index)),
                  icon: const Icon(Icons.delete_outline, color: Colors.grey),
                ),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text('Credits:', style: GoogleFonts.outfit(color: Colors.grey.shade600)),
                    const SizedBox(width: 8),
                    DropdownButton<int>(
                      value: subject.credits,
                      items: [1, 2, 3, 4, 5].map((e) => DropdownMenuItem(value: e, child: Text(e.toString()))).toList(),
                      onChanged: (v) {
                        setState(() {
                          _tempSubjects[index] = Subject(
                            id: subject.id,
                            name: subject.name,
                            credits: v!,
                            grade: subject.grade,
                            gradePoints: subject.gradePoints,
                          );
                        });
                      },
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text('Grade:', style: GoogleFonts.outfit(color: Colors.grey.shade600)),
                    const SizedBox(width: 8),
                    DropdownButton<String>(
                      value: subject.grade,
                      items: _gradePoints.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) {
                        setState(() {
                          _tempSubjects[index] = Subject(
                            id: subject.id,
                            name: subject.name,
                            credits: subject.credits,
                            grade: v!,
                            gradePoints: _gradePoints[v]!,
                          );
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
