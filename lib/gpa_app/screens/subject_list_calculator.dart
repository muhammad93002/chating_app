import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/gpa_calculator_service.dart';
import '../utils/gpa_theme.dart';

class SubjectListCalculator extends StatefulWidget {
  const SubjectListCalculator({super.key});

  @override
  State<SubjectListCalculator> createState() => _SubjectListCalculatorState();
}

class _SubjectListCalculatorState extends State<SubjectListCalculator> {
  final List<SubjectEntry> _entries = [
    SubjectEntry(name: 'English', obtained: 85, total: 100),
    SubjectEntry(name: 'ICS', obtained: 40, total: 50),
  ];

  void _addSubject() {
    setState(() {
      _entries.add(SubjectEntry(name: 'New Subject', obtained: 0, total: 100));
    });
  }

  void _removeSubject(int index) {
    setState(() {
      _entries.removeAt(index);
    });
  }

  double _calculateTotalCGPA() {
    if (_entries.isEmpty) return 0.0;
    final service = context.read<GPACalculatorService>();
    double sumGPA = 0.0;
    
    for (var entry in _entries) {
      if (entry.total > 0) {
        sumGPA += service.calculateGPAFromMarks((entry.obtained / entry.total) * 100);
      }
    }
    return sumGPA / _entries.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GPAAppTheme.backgroundColor,
      appBar: AppBar(
        title: Text('Simple GPA Calc', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _entries.length,
              itemBuilder: (context, index) => _buildSubjectCard(index),
            ),
          ),
          _buildSummaryFooter(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addSubject,
        backgroundColor: GPAAppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildSubjectCard(int index) {
    final entry = _entries[index];
    final service = context.read<GPACalculatorService>();
    final gpa = entry.total > 0 ? service.calculateGPAFromMarks((entry.obtained / entry.total) * 100) : 0.0;
    final grade = entry.total > 0 ? service.getGradeFromMarks((entry.obtained / entry.total) * 100) : 'F';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(labelText: 'Subject Name', border: InputBorder.none),
                    style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                    onChanged: (v) => setState(() => entry.name = v),
                    controller: TextEditingController(text: entry.name)..selection = TextSelection.fromPosition(TextPosition(offset: entry.name.length)),
                  ),
                ),
                IconButton(icon: const Icon(Icons.delete_outline, color: Colors.grey), onPressed: () => _removeSubject(index)),
              ],
            ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(labelText: 'Obtained'),
                    keyboardType: TextInputType.number,
                    onChanged: (v) => setState(() => entry.obtained = double.tryParse(v) ?? 0),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(labelText: 'Total'),
                    keyboardType: TextInputType.number,
                    onChanged: (v) => setState(() => entry.total = double.tryParse(v) ?? 100),
                  ),
                ),
                const SizedBox(width: 20),
                Column(
                  children: [
                    Text(gpa.toStringAsFixed(2), style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: GPAAppTheme.primaryColor)),
                    Text(grade, style: GoogleFonts.outfit(color: Colors.orange, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryFooter() {
    final cgpa = _calculateTotalCGPA();
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Overall CGPA', style: GoogleFonts.outfit(color: Colors.grey, fontSize: 14)),
              Text(cgpa.toStringAsFixed(2), style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: GPAAppTheme.primaryColor)),
            ],
          ),
          ElevatedButton(
            onPressed: () {
               // Logic to save if needed, or just clear
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: Text('Done', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class SubjectEntry {
  String name;
  double obtained;
  double total;

  SubjectEntry({required this.name, required this.obtained, required this.total});
}
