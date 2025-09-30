import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'user_data.dart';

class AITaskGeneratorScreen extends StatefulWidget {
  const AITaskGeneratorScreen({super.key});

  @override
  State<AITaskGeneratorScreen> createState() => _AITaskGeneratorScreenState();
}

class _AITaskGeneratorScreenState extends State<AITaskGeneratorScreen>
    with TickerProviderStateMixin {
  final TextEditingController _promptController = TextEditingController();
  bool _isGenerating = false;
  List<Map<String, dynamic>> _generatedTasks = [];
  Set<String> _addingTaskIds = {}; // Track which tasks are being added
  late AnimationController _slideController;
  late Animation<Offset> _slideUpAnimation;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideUpAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutBack,
    ));
    _slideController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _promptController.dispose();
    _addingTaskIds.clear(); // Clear any pending additions
    super.dispose();
  }

  Future<void> _generateTasks() async {
    if (_promptController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a task description'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isGenerating = true;
      _generatedTasks = [];
    });

    try {
      final tasks = await UserData.generateAITasks(_promptController.text.trim());
      setState(() {
        _generatedTasks = tasks ?? [];
        _isGenerating = false;
      });

      if (_generatedTasks.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No tasks generated. Try a different prompt.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isGenerating = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating tasks: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _addTask(Map<String, dynamic> task) async {
    // Create a unique identifier for this task
    final taskId = '${task['title']}_${task['date']}_${task['time']}';
    
    // Debug: Print task data before processing
    print('=== ADDING TASK DEBUG ===');
    print('Original task data: $task');
    print('Task keys: ${task.keys.toList()}');
    print('Task values: ${task.values.toList()}');
    print('========================');
    
    // Prevent multiple submissions of the same task
    if (_addingTaskIds.contains(taskId)) {
      print('Task already being added: $taskId');
      return;
    }

    setState(() {
      _addingTaskIds.add(taskId);
    });

    try {
      // Check if user is logged in
      if (UserData.userId == null) {
        throw Exception('User not logged in. Please login first.');
      }
      
      // Validate and clean task data
      final title = task['title']?.toString().trim() ?? 'Untitled Task';
      final description = task['description']?.toString().trim() ?? 'No description provided';
      final category = task['category']?.toString().toLowerCase().trim() ?? 'general';
      
      // Format date and time properly
      String date = task['date']?.toString().trim() ?? '';
      String time = task['time']?.toString().trim() ?? '';
      
      print('Initial date: "$date", Initial time: "$time"');
      
      // Set default date if empty (today's date)
      if (date.isEmpty) {
        final now = DateTime.now();
        date = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
        print('Set default date: $date');
      }
      
      // Set default time if empty
      if (time.isEmpty) {
        time = '09:00'; // Default to 9:00 AM
        print('Set default time: $time');
      }
      
      // Ensure date is in YYYY-MM-DD format
      if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date)) {
        print('Date format validation failed for: "$date", attempting to fix...');
        // Try to parse and reformat common date formats
        try {
          DateTime parsedDate;
          
          // Handle "Monday, 2025-09-29" format from AI API
          if (date.contains(',')) {
            final parts = date.split(',');
            if (parts.length == 2) {
              final datePart = parts[1].trim(); // Get "2025-09-29" part
              if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(datePart)) {
                date = datePart;
                print('Extracted date from AI format: $date');
              } else {
                parsedDate = DateTime.parse(datePart);
                date = '${parsedDate.year}-${parsedDate.month.toString().padLeft(2, '0')}-${parsedDate.day.toString().padLeft(2, '0')}';
                print('Parsed and formatted date: $date');
              }
            } else {
              throw Exception('Invalid comma-separated date format');
            }
          }
          // Handle MM/DD/YYYY or DD/MM/YYYY formats
          else if (date.contains('/')) {
            final parts = date.split('/');
            if (parts.length == 3) {
              // Assume MM/DD/YYYY for now
              parsedDate = DateTime(int.parse(parts[2]), int.parse(parts[0]), int.parse(parts[1]));
              date = '${parsedDate.year}-${parsedDate.month.toString().padLeft(2, '0')}-${parsedDate.day.toString().padLeft(2, '0')}';
              print('Fixed slash date format: $date');
            } else {
              throw Exception('Invalid slash date format');
            }
          }
          // Try direct parsing
          else {
            parsedDate = DateTime.parse(date);
            date = '${parsedDate.year}-${parsedDate.month.toString().padLeft(2, '0')}-${parsedDate.day.toString().padLeft(2, '0')}';
            print('Direct parsed date format: $date');
          }
        } catch (e) {
          print('Date format error: $e, using today\'s date');
          final now = DateTime.now();
          date = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
          print('Fallback to today\'s date: $date');
        }
      } else {
        print('Date format is valid: $date');
      }
      
      // Ensure time is in HH:MM format
      if (!RegExp(r'^\d{2}:\d{2}$').hasMatch(time)) {
        print('Time format validation failed for: "$time", attempting to fix...');
        // Try to format time properly
        if (time.length == 1 || time.length == 2) {
          time = '${time.padLeft(2, '0')}:00';
          print('Fixed short time format: $time');
        } else if (time.contains(':')) {
          final parts = time.split(':');
          if (parts.length >= 2) {
            time = '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
            print('Fixed time with colon: $time');
          }
        } else if (time.isNotEmpty && time.length == 4) {
          // Handle HHMM format
          time = '${time.substring(0, 2)}:${time.substring(2, 4)}';
          print('Fixed HHMM format: $time');
        } else {
          print('Time format error for: "$time", using default 09:00');
          time = '09:00';
        }
      } else {
        print('Time format is valid: $time');
      }
      
      String reminder = task['reminder']?.toString().trim() ?? 
                        task['reminder_setting']?.toString().trim() ?? 
                        '15 minutes'; // Default reminder setting

      print('=== AFTER CLEANING ===');
      print('Cleaned task data - Title: $title, Description: $description, Category: $category, Date: $date, Time: $time, Reminder: $reminder');
      print('Date length: ${date.length}, Time length: ${time.length}, Reminder length: ${reminder.length}');
      print('====================');
      
      // Validate all required fields as per API requirements
      final missingFields = <String>[];
      if (title.isEmpty) missingFields.add('title');
      if (description.isEmpty) missingFields.add('description');
      if (category.isEmpty) missingFields.add('category');
      if (date.isEmpty) missingFields.add('date');
      if (time.isEmpty) missingFields.add('time');
      if (reminder.isEmpty) missingFields.add('reminder_setting');
      
      print('Missing fields check: $missingFields');
      
      if (missingFields.isNotEmpty) {
        print('ERROR: Missing required fields: ${missingFields.join(', ')}');
        throw Exception('Missing required fields: ${missingFields.join(', ')}');
      }
      
      // Final safety check - ensure no field is empty
      if (date.isEmpty) {
        final now = DateTime.now();
        date = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
        print('SAFETY: Reset empty date to: $date');
      }
      if (time.isEmpty) {
        time = '09:00';
        print('SAFETY: Reset empty time to: $time');
      }
      if (reminder.isEmpty) {
        reminder = '15 minutes';
        print('SAFETY: Reset empty reminder to: $reminder');
      }
      
      print('=== FINAL DATA TO SEND ===');
      print('Title: "$title" (${title.length} chars)');
      print('Description: "$description" (${description.length} chars)');
      print('Category: "$category" (${category.length} chars)');
      print('Date: "$date" (${date.length} chars)');
      print('Time: "$time" (${time.length} chars)');
      print('Reminder: "$reminder" (${reminder.length} chars)');
      print('========================');

      // Add timeout to prevent indefinite loading states
      await Future.any([
        UserData.addAIGeneratedTask(
          title: title,
          description: description,
          category: category,
          date: date,
          time: time,
          reminder: reminder,
        ),
        Future.delayed(const Duration(seconds: 30), () {
          throw Exception('Request timeout');
        }),
      ]);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Task "${task['title']}" added successfully!'),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 3),
          ),
        );
        
        // Remove the task from the list after successful addition with animation
        await Future.delayed(const Duration(milliseconds: 500)); // Small delay to show success
        setState(() {
          _generatedTasks.removeWhere((t) => 
            '${t['title']}_${t['date']}_${t['time']}' == taskId);
        });
        
        // Show a brief celebration if this was the last task
        if (_generatedTasks.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.celebration, color: Colors.white),
                  SizedBox(width: 8),
                  Text('All tasks added successfully! 🎉'),
                ],
              ),
              backgroundColor: Colors.purple,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              margin: const EdgeInsets.all(16),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Error adding task: ${e.toString().contains('timeout') ? 'Request timed out. Please try again.' : e.toString()}'),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _addingTaskIds.remove(taskId);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true, // Fix keyboard overflow issues
      backgroundColor: const Color(0xFFF8FAFC),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF667eea),
              Color(0xFF764ba2),
              Color(0xFFf093fb),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI Task Generator',
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Generate tasks with natural language',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.smart_toy,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Content
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 30),
                        
                        // Input Section
                        SlideTransition(
                          position: _slideUpAnimation,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Describe your task',
                                  style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF1F2937),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Example: "meeting tomorrow at 2 pm" or "gym workout next Monday at 6 AM"',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                
                                // Input Field
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey[50],
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: Colors.grey[200]!,
                                      width: 1,
                                    ),
                                  ),
                                  child: TextField(
                                    controller: _promptController,
                                    maxLines: 3,
                                    decoration: InputDecoration(
                                      hintText: 'Enter your task description...',
                                      hintStyle: GoogleFonts.poppins(
                                        color: Colors.grey[500],
                                      ),
                                      border: InputBorder.none,
                                      contentPadding: const EdgeInsets.all(16),
                                    ),
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      color: const Color(0xFF1F2937),
                                    ),
                                    onSubmitted: (_) => _generateTasks(),
                                  ),
                                ),
                                
                                const SizedBox(height: 20),
                                
                                // Generate Button
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: _isGenerating ? null : _generateTasks,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF667eea),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: _isGenerating
                                        ? Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Text(
                                                'Generating...',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          )
                                        : Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              const Icon(Icons.auto_awesome, size: 20),
                                              const SizedBox(width: 8),
                                              Text(
                                                'Generate Tasks',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        
                        // Generated Tasks
                        if (_generatedTasks.isNotEmpty) ...[
                          const SizedBox(height: 30),
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 20),
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.grey[50],
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.grey[200]!,
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.task_alt,
                                        color: Colors.green[600],
                                        size: 24,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Generated Tasks',
                                        style: GoogleFonts.poppins(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF1F2937),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Expanded(
                                    child: ListView.builder(
                                      itemCount: _generatedTasks.length,
                                      itemBuilder: (context, index) {
                                        final task = _generatedTasks[index];
                                        return _buildTaskCard(task);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ] else if (_isGenerating) ...[
                          const SizedBox(height: 60),
                          const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF667eea)),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'AI is generating your tasks...',
                            style: GoogleFonts.poppins(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                        
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(Map<String, dynamic> task) {
    // Create unique identifier for this task
    final taskId = '${task['title']}_${task['date']}_${task['time']}';
    final isAdding = _addingTaskIds.contains(taskId);
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isAdding ? Colors.grey[50] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isAdding ? Colors.green[200]! : Colors.grey[200]!,
          width: isAdding ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isAdding 
                ? Colors.green.withOpacity(0.1)
                : Colors.black.withOpacity(0.05),
            blurRadius: isAdding ? 8 : 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isAdding ? 0.8 : 1.0,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (isAdding) ...[
                            Icon(
                              Icons.check_circle_outline,
                              color: Colors.green[600],
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Expanded(
                            child: Text(
                              task['title'] ?? 'Untitled Task',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: isAdding 
                                    ? Colors.green[700] 
                                    : const Color(0xFF1F2937),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (task['description'] != null && task['description'].toString().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          task['description'].toString(),
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: isAdding ? Colors.green[600] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: isAdding ? null : () {
                    HapticFeedback.lightImpact();
                    _addTask(task);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: isAdding 
                          ? LinearGradient(
                              colors: [Colors.green[400]!, Colors.green[500]!],
                            )
                          : const LinearGradient(
                              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                            ),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: isAdding ? [
                        BoxShadow(
                          color: Colors.green.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ] : [
                        BoxShadow(
                          color: const Color(0xFF667eea).withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: isAdding
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Add',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 12),
          
          // Task Details
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              if (task['category'] != null && task['category'].toString().isNotEmpty)
                _buildDetailChip(
                  Icons.category,
                  task['category'].toString(),
                  Colors.blue,
                ),
              if (task['date'] != null && task['date'].toString().isNotEmpty)
                _buildDetailChip(
                  Icons.calendar_today,
                  task['date'].toString(),
                  Colors.green,
                ),
              if (task['time'] != null && task['time'].toString().isNotEmpty)
                _buildDetailChip(
                  Icons.access_time,
                  task['time'].toString(),
                  Colors.orange,
                ),
              if (task['reminder'] != null && task['reminder'].toString().isNotEmpty)
                _buildDetailChip(
                  Icons.notifications,
                  task['reminder'].toString(),
                  Colors.purple,
                ),
            ],
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildDetailChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}