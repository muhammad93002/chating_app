import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/gpa_calculator_service.dart';
import '../services/gpa_firestore_service.dart';
import '../widgets/gpa_widgets.dart';
import '../models/gpa_models.dart';
import '../utils/gpa_theme.dart';
import 'add_semester_screen.dart';
import 'gpa_predictor_screen.dart';
import 'progress_graph_screen.dart';
import 'quick_calculator_screen.dart';
import 'subject_list_calculator.dart';

class GPAHomeScreen extends StatefulWidget {
  const GPAHomeScreen({super.key});

  @override
  State<GPAHomeScreen> createState() => _GPAHomeScreenState();
}

class _GPAHomeScreenState extends State<GPAHomeScreen> {
  final GPAFirestoreService _firestore = GPAFirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GPAAppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'GPA Pro Calculator',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProgressGraphScreen()),
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<Semester>>(
        stream: _firestore.getSemesters(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final semesters = snapshot.data ?? [];
          
          // Update local provider whenever database changes
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.read<GPACalculatorService>().setSemesters(semesters);
          });

          return Consumer<GPACalculatorService>(
            builder: (context, gpaService, child) {
              return SingleChildScrollView(
                child: Column(
                  children: [
                    GPASummaryCard(
                      title: 'Academic Summary',
                      gpa: (semesters.isNotEmpty ? semesters.last.semesterGPA : 0.0),
                      cgpa: gpaService.cgpa,
                      onAddSemester: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AddSemesterScreen()),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildFeatureGrid(context),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Semesters',
                            style: GoogleFonts.outfit(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'See all',
                            style: GoogleFonts.outfit(
                              color: GPAAppTheme.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (semesters.isEmpty)
                      _buildEmptyState()
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: semesters.length,
                        itemBuilder: (context, index) {
                          final semester = semesters[index];
                          return SemesterDetailWidget(
                            semester: semester,
                            onDelete: () => _firestore.deleteSemester(semester.id),
                          );
                        },
                      ),
                    const SizedBox(height: 32),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildFeatureGrid(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.5,
        children: [
          _buildFeatureCard(
            'Target Predictor',
            Icons.auto_graph,
            Colors.orange.shade50,
            Colors.orange,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const GPAPredictorScreen()),
            ),
          ),
          _buildFeatureCard(
            'Manual GPA Calc',
            Icons.horizontal_split_outlined,
            Colors.green.shade50,
            Colors.green,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SubjectListCalculator()),
            ),
          ),
          _buildFeatureCard(
            'Quick Calculator',
            Icons.calculate_outlined,
            Colors.blue.shade50,
            Colors.blue,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const QuickCalculatorScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(String title, IconData icon, Color bg, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
     return Padding(
       padding: const EdgeInsets.all(32.0),
       child: Column(
         children: [
           Icon(Icons.school_outlined, size: 80, color: Colors.grey.shade300),
           const SizedBox(height: 16),
           Text(
             "No Semester Data Yet",
             style: GoogleFonts.outfit(
               fontSize: 18,
               fontWeight: FontWeight.w500,
               color: Colors.grey,
             ),
           ),
           const SizedBox(height: 8),
           Text(
             "Add your first semester to start tracking your GPA progress.",
             textAlign: TextAlign.center,
             style: GoogleFonts.outfit(color: Colors.grey),
           ),
         ],
       ),
     );
  }
}
