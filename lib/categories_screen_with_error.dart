import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'user_data.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({Key? key}) : super(key: key);

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  
  List<Map<String, dynamic>> _allTasks = [];
  bool _isLoading = false;
  String? _selectedCategory;

  final List<String> _categories = [
    'work', 'home', 'sports', 'fun', 'health', 'fitness', 'personal',
    'learning', 'finance', 'errands', 'cleaning', 'gardening', 'cooking',
    'pets', 'meeting', 'commute', 'networking', 'admin', 'social',
    'entertainment', 'travel', 'hobby', 'volunteering', 'important',
    'to-do', 'later', 'family', 'shopping', 'education'
  ];

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    
    _slideController.forward();
    _loadAllTasks();
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _loadAllTasks() async {
    setState(() => _isLoading = true);
    
    try {
      final userId = UserData.userId;
      if (userId == null) return;

      final response = await http.get(
        Uri.parse('https://backend-python-jdcw.onrender.com/api/$userId/tasks/all'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _allTasks = data.map((item) => item as Map<String, dynamic>).toList();
        });
      } else {
        _showSnackBar('Failed to load tasks', Colors.red);
      }
    } catch (e) {
      _showSnackBar('Error loading tasks', Colors.red);
      print('Error loading all tasks: $e');
    }
    
    setState(() => _isLoading = false);
  }

  Future<void> _toggleTaskDone(int taskId, bool currentStatus) async {
    try {
      final userId = UserData.userId;
      if (userId == null) return;

      final response = await http.post(
        Uri.parse('https://backend-python-jdcw.onrender.com/api/$userId/task/$taskId/toggle_done'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        _loadAllTasks(); // Refresh the list
        _showSnackBar(
          currentStatus ? 'Task marked as pending' : 'Task completed!',
          Colors.green,
        );
      } else {
        _showSnackBar('Failed to update task', Colors.red);
      }
    } catch (e) {
      _showSnackBar('Error updating task', Colors.red);
      print('Error toggling task: $e');
    }
  }

  Future<void> _deleteTask(int taskId) async {
    try {
      final userId = UserData.userId;
      if (userId == null) return;

      final response = await http.delete(
        Uri.parse('https://backend-python-jdcw.onrender.com/api/$userId/task/$taskId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        _loadAllTasks(); // Refresh the list
        _showSnackBar('Task deleted successfully', Colors.green);
      } else {
        _showSnackBar('Failed to delete task', Colors.red);
      }
    } catch (e) {
      _showSnackBar('Error deleting task', Colors.red);
      print('Error deleting task: $e');
    }
  }

  void _showDeleteConfirmation(Map<String, dynamic> task) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(
            'Delete Task',
            style: GoogleFonts.poppins(color: Colors.black87, fontWeight: FontWeight.w600),
          ),
          content: Text(
            'Are you sure you want to delete "${task['title']}"?',
            style: GoogleFonts.poppins(color: Colors.black54),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(color: Colors.black54),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteTask(task['id']);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text(
                'Delete',
                style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins(color: Colors.white)),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Widget _buildCategoryList() {
    Map<String, List<Map<String, dynamic>>> tasksByCategory = {};
    
    // Group tasks by category
    for (var task in _allTasks) {
      String category = task['category'] ?? 'general';
      if (!tasksByCategory.containsKey(category)) {
        tasksByCategory[category] = [];
      }
      tasksByCategory[category]!.add(task);
    }

    if (tasksByCategory.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(50),
              ),
              child: const Icon(
                Icons.category_outlined,
                size: 50,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No categories yet',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add some tasks to see them organized by categories',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: const Color(0xFF64748B),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _categories.length,
      itemBuilder: (context, index) {
        String category = _categories[index];
        List<Map<String, dynamic>> categoryTasks = tasksByCategory[category] ?? [];
        int totalTasks = categoryTasks.length;
        int completedTasks = categoryTasks.where((task) => task['done'] == 1).length;
        
        // Skip categories with no tasks
        if (totalTasks == 0) return const SizedBox.shrink();
        
        Color categoryColor = _getCategoryColor(category);
        IconData categoryIcon = _getCategoryIcon(category);

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() {
                _selectedCategory = category;
              });
            },
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [categoryColor, categoryColor.withOpacity(0.8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      categoryIcon,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.toUpperCase(),
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1E293B),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: completedTasks == totalTasks 
                                    ? const Color(0xFF10B981) 
                                    : const Color(0xFF64748B),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$completedTasks of $totalTasks completed',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$totalTasks',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: FractionallySizedBox(
                          widthFactor: totalTasks > 0 ? completedTasks / totalTasks : 0,
                          alignment: Alignment.centerLeft,
                          child: Container(
                            decoration: BoxDecoration(
                              color: completedTasks == totalTasks 
                                  ? const Color(0xFF10B981) 
                                  : categoryColor,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_ios,
                    color: Color(0xFF64748B),
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTasksList(String category) {
    List<Map<String, dynamic>> categoryTasks = _allTasks
        .where((task) => (task['category'] ?? 'general') == category)
        .toList();

    if (categoryTasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(50),
              ),
              child: const Icon(
                Icons.task_alt,
                size: 50,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No tasks in this category',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add some tasks to get started',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: categoryTasks.length,
      itemBuilder: (context, index) {
        final task = categoryTasks[index];
        final bool isDone = task['done'] == 1;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        _toggleTaskDone(task['id'], isDone);
                      },
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: isDone ? const Color(0xFF10B981) : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDone ? const Color(0xFF10B981) : const Color(0xFF64748B),
                            width: 2,
                          ),
                        ),
                        child: isDone
                            ? const Icon(Icons.check, color: Colors.white, size: 18)
                            : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        task['title'] ?? 'No Title',
                        style: GoogleFonts.poppins(
                          color: isDone ? const Color(0xFF64748B) : const Color(0xFF1E293B),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          decoration: isDone ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        _showDeleteConfirmation(task);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                if (task['description'] != null && task['description'].isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12, left: 44),
                    child: Text(
                      task['description'],
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF64748B),
                        fontSize: 14,
                      ),
                    ),
                  ),
                if (task['due_date'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12, left: 44),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF667eea).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: Color(0xFF667eea),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            task['due_date'],
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF667eea),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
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
          child: SlideTransition(
            position: _slideAnimation,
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
                              'Categories',
                              style: GoogleFonts.poppins(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Organize your tasks by category',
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
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            _loadAllTasks();
                          },
                          child: const Icon(
                            Icons.refresh,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Content
                Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Navigation Bar
                        if (_selectedCategory != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 20),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedCategory = null;
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF667eea).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.arrow_back,
                                      color: Color(0xFF667eea),
                                      size: 20,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    _selectedCategory!.toUpperCase(),
                                    style: GoogleFonts.poppins(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF1E293B),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        
                        // Content
                        Expanded(
                          child: _isLoading
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF667eea)),
                                  ),
                                )
                              : _selectedCategory == null
                                  ? _buildCategoryList()
                                  : _buildTasksList(_selectedCategory!),
                        ),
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

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'work': return const Color(0xFF3B82F6);
      case 'home': return const Color(0xFF10B981);
      case 'sports': return const Color(0xFFEF4444);
      case 'fun': return const Color(0xFFFFBB3B);
      case 'health': return const Color(0xFF06B6D4);
      case 'fitness': return const Color(0xFF8B5CF6);
      case 'personal': return const Color(0xFFF59E0B);
      case 'learning': return const Color(0xFF6366F1);
      case 'finance': return const Color(0xFF059669);
      case 'errands': return const Color(0xFFDC2626);
      case 'cleaning': return const Color(0xFF0891B2);
      case 'gardening': return const Color(0xFF65A30D);
      case 'cooking': return const Color(0xFFD97706);
      case 'pets': return const Color(0xFFF472B6);
      case 'meeting': return const Color(0xFF7C3AED);
      case 'commute': return const Color(0xFF475569);
      case 'networking': return const Color(0xFF0D9488);
      case 'admin': return const Color(0xFF6B7280);
      case 'social': return const Color(0xFFEC4899);
      case 'entertainment': return const Color(0xFF8B5CF6);
      case 'travel': return const Color(0xFF06B6D4);
      case 'hobby': return const Color(0xFFF59E0B);
      case 'volunteering': return const Color(0xFF059669);
      case 'important': return const Color(0xFFEF4444);
      case 'to-do': return const Color(0xFF3B82F6);
      case 'later': return const Color(0xFF9CA3AF);
      case 'family': return const Color(0xFFF472B6);
      case 'shopping': return const Color(0xFF10B981);
      case 'education': return const Color(0xFF6366F1);
      default: return const Color(0xFF6B7280);
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'work': return Icons.work_outline;
      case 'home': return Icons.home_outlined;
      case 'sports': return Icons.sports_football_outlined;
      case 'fun': return Icons.celebration_outlined;
      case 'health': return Icons.health_and_safety_outlined;
      case 'fitness': return Icons.fitness_center_outlined;
      case 'personal': return Icons.person_outline;
      case 'learning': return Icons.school_outlined;
      case 'finance': return Icons.account_balance_wallet_outlined;
      case 'errands': return Icons.directions_run_outlined;
      case 'cleaning': return Icons.cleaning_services_outlined;
      case 'gardening': return Icons.grass_outlined;
      case 'cooking': return Icons.restaurant_outlined;
      case 'pets': return Icons.pets_outlined;
      case 'meeting': return Icons.meeting_room_outlined;
      case 'commute': return Icons.commute_outlined;
      case 'networking': return Icons.network_ping_outlined;
      case 'admin': return Icons.admin_panel_settings_outlined;
      case 'social': return Icons.group_outlined;
      case 'entertainment': return Icons.movie_outlined;
      case 'travel': return Icons.flight_outlined;
      case 'hobby': return Icons.palette_outlined;
      case 'volunteering': return Icons.volunteer_activism_outlined;
      case 'important': return Icons.priority_high_outlined;
      case 'to-do': return Icons.checklist_outlined;
      case 'later': return Icons.schedule_outlined;
      case 'family': return Icons.family_restroom_outlined;
      case 'shopping': return Icons.shopping_cart_outlined;
      case 'education': return Icons.menu_book_outlined;
      default: return Icons.category_outlined;
    }
  }
}