import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/gpa_calculator_service.dart';
import '../utils/gpa_theme.dart';

class QuickCalculatorScreen extends StatefulWidget {
  const QuickCalculatorScreen({super.key});

  @override
  State<QuickCalculatorScreen> createState() => _QuickCalculatorScreenState();
}

class _QuickCalculatorScreenState extends State<QuickCalculatorScreen> {
  final TextEditingController _singleMarksController = TextEditingController(text: '0');
  final TextEditingController _singleTotalController = TextEditingController(text: '100');
  final TextEditingController _bulkMarksController = TextEditingController(text: '');
  final TextEditingController _bulkTotalController = TextEditingController(text: '100');
  
  double _singleGPA = 0.0;
  String _singleGrade = 'F';
  double _bulkCGPA = 0.0;

  void _calculateSingle() {
    final obtained = double.tryParse(_singleMarksController.text) ?? 0.0;
    final total = double.tryParse(_singleTotalController.text) ?? 100.0;
    
    if (total == 0) return;
    
    final percentage = (obtained / total) * 100;
    final service = context.read<GPACalculatorService>();
    
    setState(() {
      _singleGPA = service.calculateGPAFromMarks(percentage);
      _singleGrade = service.getGradeFromMarks(percentage);
    });
  }

  void _calculateBulk() {
    final obtainedSum = double.tryParse(_bulkMarksController.text) ?? 0.0;
    final totalSum = double.tryParse(_bulkTotalController.text) ?? 100.0;
    
    if (totalSum == 0) return;

    final percentage = (obtainedSum / totalSum) * 100;
    final service = context.read<GPACalculatorService>();

    setState(() {
      _bulkCGPA = service.calculateGPAFromMarks(percentage);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GPAAppTheme.backgroundColor,
      appBar: AppBar(
        title: Text('Quick Calculator', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Single Paper GPA', Icons.description_outlined),
              const SizedBox(height: 12),
              _buildSinglePaperPanel(),
              const SizedBox(height: 40),
              _buildSectionTitle('Bulk Marks Calculator', Icons.format_list_numbered),
              const SizedBox(height: 12),
              _buildBulkPaperPanel(),
              const SizedBox(height: 40),
              _buildInfoFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: GPAAppTheme.primaryColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
      ],
    );
  }

  Widget _buildSinglePaperPanel() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _singleMarksController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Obtained'),
                  style: GoogleFonts.outfit(),
                  onChanged: (v) => _calculateSingle(),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _singleTotalController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Total Marks'),
                  style: GoogleFonts.outfit(),
                  onChanged: (v) => _calculateSingle(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildResultItem('GPA', _singleGPA.toStringAsFixed(2), GPAAppTheme.primaryColor),
              _buildResultItem('Grade', _singleGrade, Colors.orange),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBulkPaperPanel() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Obtained:', style: GoogleFonts.outfit(fontSize: 14, color: Colors.grey.shade600)),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _bulkMarksController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: '450',
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                      style: GoogleFonts.outfit(),
                      onChanged: (v) => _calculateBulk(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Maximum:', style: GoogleFonts.outfit(fontSize: 14, color: Colors.grey.shade600)),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _bulkTotalController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: '500',
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                      style: GoogleFonts.outfit(),
                      onChanged: (v) => _calculateBulk(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoFooterSmall('Enter the total sum of all subjects to get your collective CGPA instantly.'),
          const SizedBox(height: 20),
          Center(
            child: Column(
              children: [
                Text(
                  _bulkCGPA.toStringAsFixed(2),
                  style: GoogleFonts.outfit(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.indigoAccent),
                ),
                Text('Final CGPA', style: GoogleFonts.outfit(color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoFooterSmall(String text) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey.shade500),
    );
  }

  Widget _buildResultItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: GoogleFonts.outfit(color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _buildInfoFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Colors.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Calculation follows the standard 4.0 scale based on numeric scores (85+ = A, 80+ = A-, 75+ = B+, etc.).',
              style: GoogleFonts.outfit(fontSize: 12, color: Colors.blue.shade900),
            ),
          ),
        ],
      ),
    );
  }
}
