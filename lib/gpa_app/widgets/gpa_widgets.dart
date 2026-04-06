import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/gpa_theme.dart';
import '../models/gpa_models.dart';

class GPASummaryCard extends StatelessWidget {
  final String title;
  final double gpa;
  final double cgpa;
  final VoidCallback onAddSemester;

  const GPASummaryCard({
    super.key,
    required this.title,
    required this.gpa,
    required this.cgpa,
    required this.onAddSemester,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [GPAAppTheme.primaryColor, Color(0xFF6366F1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: GPAAppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.outfit(
              color: Colors.white70,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(
                    cgpa.toStringAsFixed(2),
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Current CGPA',
                    style: GoogleFonts.outfit(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: onAddSemester,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.add, color: GPAAppTheme.primaryColor, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        'New Semester',
                        style: GoogleFonts.outfit(
                          color: GPAAppTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SemesterDetailWidget extends StatelessWidget {
  final Semester semester;
  final VoidCallback onDelete;

  const SemesterDetailWidget({
    super.key,
    required this.semester,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ExpansionTile(
        title: Text(
          semester.name,
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        subtitle: Text(
          'GPA: ${semester.semesterGPA.toStringAsFixed(2)} • ${semester.subjects.length} Subjects',
          style: GoogleFonts.outfit(color: Colors.grey.shade600),
        ),
        childrenPadding: const EdgeInsets.all(16),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: onDelete,
            ),
            const Icon(Icons.expand_more),
          ],
        ),
        children: [
          ...semester.subjects.map((sub) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(sub.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w400)),
                    Text(
                      '${sub.credits} Units • ${sub.grade} (${sub.gradePoints.toStringAsFixed(1)})',
                      style: GoogleFonts.outfit(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
