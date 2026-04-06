import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/gpa_calculator_service.dart';
import '../utils/gpa_theme.dart';

class GPAPredictorScreen extends StatefulWidget {
  const GPAPredictorScreen({super.key});

  @override
  State<GPAPredictorScreen> createState() => _GPAPredictorScreenState();
}

class _GPAPredictorScreenState extends State<GPAPredictorScreen> {
  final TextEditingController _targetController = TextEditingController(text: '3.5');
  final TextEditingController _creditsController = TextEditingController(text: '15');
  double _neededGPA = 0.0;

  void _calculatePrediction() {
    final target = double.tryParse(_targetController.text) ?? 0.0;
    final credits = int.tryParse(_creditsController.text) ?? 0;
    
    setState(() {
      _neededGPA = context.read<GPACalculatorService>().predictNeededGPA(target, credits);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GPAAppTheme.backgroundColor,
      appBar: AppBar(
        title: Text('GPA Predictor', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            _buildPredictionPanel(),
            const SizedBox(height: 32),
            _buildInputFields(),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _calculatePrediction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: GPAAppTheme.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: Text('Calculate Needed GPA', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPredictionPanel() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Text(
            'Target GPA Needed:',
            style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
          Text(
            _neededGPA.toStringAsFixed(2),
            style: GoogleFonts.outfit(
              fontSize: 64,
              fontWeight: FontWeight.bold,
              color: _neededGPA > 4.0 ? Colors.red : GPAAppTheme.primaryColor,
            ),
          ),
          if (_neededGPA > 4.0)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                'Wait! This target is unreachable.',
                style: GoogleFonts.outfit(color: Colors.redAccent, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInputFields() {
    return Column(
      children: [
        _buildTextField('Your Target CGPA', _targetController, Icons.emoji_events_outlined),
        const SizedBox(height: 16),
        _buildTextField('Remaining Credits', _creditsController, Icons.list_alt_outlined),
      ],
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: GPAAppTheme.primaryColor),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
      style: GoogleFonts.outfit(),
    );
  }
}
