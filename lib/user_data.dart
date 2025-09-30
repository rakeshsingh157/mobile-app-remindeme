import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class UserData {
  static String? _userId;
  static String? _username;
  static String? _email;
  static String? _phone;
  static String? _bio;
  static String? _avatar;
  static Map<String, dynamic>? _stats;

  // Getters
  static String? get userId => _userId;
  static String? get username => _username;
  static String? get email => _email;
  static String? get phone => _phone;
  static String? get bio => _bio;
  static String? get avatar => _avatar;
  static Map<String, dynamic>? get stats => _stats;

  // Save user ID after login/registration
  static Future<void> saveUserId(String userId) async {
    _userId = userId;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', userId);
  }

  // Load user ID from storage
  static Future<void> loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getString('user_id');
  }

  // Clear user data on logout
  static Future<void> clearUserData() async {
    _userId = null;
    _username = null;
    _email = null;
    _phone = null;
    _bio = null;
    _avatar = null;
    _stats = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Fetch profile data from API
  static Future<Map<String, dynamic>?> fetchProfile() async {
    if (_userId == null) {
      print('No user ID found');
      return null;
    }

    try {
      final response = await http.get(
        Uri.parse('https://backend-python-jdcw.onrender.com/api/$_userId/profile'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final profileData = json.decode(response.body);
        
        // Update local data
        _username = profileData['username'];
        _email = profileData['email'];
        _phone = profileData['phone'];
        _bio = profileData['bio'];
        _avatar = profileData['avatar'];
        _stats = profileData['stats'];

        return profileData;
      } else {
        print('Failed to fetch profile: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error fetching profile: $e');
      return null;
    }
  }

  // Update profile data locally
  static void updateProfile(Map<String, dynamic> profileData) {
    _username = profileData['username'];
    _email = profileData['email'];
    _phone = profileData['phone'];
    _bio = profileData['bio'];
    _avatar = profileData['avatar'];
    _stats = profileData['stats'];
  }

  // Update profile data via API
  // Updates username and/or bio via the backend API
  static Future<bool> updateProfileAPI({
    String? username,
    String? bio,
  }) async {
    if (_userId == null) {
      print('No user ID found');
      return false;
    }

    try {
      final Map<String, dynamic> requestBody = {};
      
      if (username != null) requestBody['username'] = username;
      if (bio != null) requestBody['bio'] = bio;

      // If no fields to update, return true
      if (requestBody.isEmpty) {
        print('No fields to update');
        return true;
      }

      final response = await http.post(
        Uri.parse('https://backend-python-jdcw.onrender.com/api/$_userId/profile'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        print('Profile update response: ${responseData['message']}');
        
        // Update local data if successful
        if (username != null) _username = username;
        if (bio != null) _bio = bio;
        
        return true;
      } else {
        print('Failed to update profile: ${response.statusCode}');
        print('Response body: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }

  // Update profile photo via API
  // Sends a POST request to update the user's profile photo
  // photoUrl: The URL of the uploaded image
  static Future<bool> updateProfilePhoto(String photoUrl) async {
    if (_userId == null) {
      print('No user ID found');
      return false;
    }

    try {
      final Map<String, dynamic> requestBody = {
        'photo_url': photoUrl,
      };

      final response = await http.post(
        Uri.parse('https://backend-python-jdcw.onrender.com/api/$_userId/profile/photo'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        print('Profile photo update response: ${responseData['message']}');
        
        // Update local avatar data
        _avatar = photoUrl;
        
        return true;
      } else {
        print('Failed to update profile photo: ${response.statusCode}');
        print('Response body: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error updating profile photo: $e');
      return false;
    }
  }

  // Update contact information (email and phone) via API
  // Updates email and/or phone number via the backend API
  static Future<bool> updateContactInfo({
    String? email,
    String? phone,
  }) async {
    if (_userId == null) {
      print('No user ID found');
      return false;
    }

    try {
      final Map<String, dynamic> requestBody = {};
      
      if (email != null) requestBody['email'] = email;
      if (phone != null) requestBody['phone'] = phone;

      // If no fields to update, return true
      if (requestBody.isEmpty) {
        print('No contact fields to update');
        return true;
      }

      final response = await http.post(
        Uri.parse('https://backend-python-jdcw.onrender.com/api/$_userId/profile/contact'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        print('Contact update response: ${responseData['message']}');
        
        // Update local data if successful
        if (email != null) _email = email;
        if (phone != null) _phone = phone;
        
        return true;
      } else {
        print('Failed to update contact info: ${response.statusCode}');
        print('Response body: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error updating contact info: $e');
      return false;
    }
  }

  // Change password via API
  // Updates user password using old and new password
  static Future<bool> changePassword(String oldPassword, String newPassword) async {
    if (_userId == null) {
      print('No user ID found');
      return false;
    }

    try {
      final Map<String, dynamic> requestBody = {
        'old_password': oldPassword,
        'new_password': newPassword,
      };

      final response = await http.post(
        Uri.parse('https://backend-python-jdcw.onrender.com/api/$_userId/profile/change-password'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        print('Password change response: ${responseData['message']}');
        return true;
      } else {
        print('Failed to change password: ${response.statusCode}');
        print('Response body: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error changing password: $e');
      return false;
    }
  }

  // Test API connectivity for profile updates
  static Future<bool> testProfileUpdateAPI() async {
    if (_userId == null) {
      print('No user ID found for testing');
      return false;
    }

    try {
      // Test with current username and bio to avoid changing data
      final response = await http.post(
        Uri.parse('https://backend-python-jdcw.onrender.com/api/$_userId/profile'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'username': _username ?? 'Test User',
          'bio': _bio ?? 'Test bio',
        }),
      );

      print('API Test - Status Code: ${response.statusCode}');
      print('API Test - Response: ${response.body}');
      
      return response.statusCode == 200;
    } catch (e) {
      print('API Test Error: $e');
      return false;
    }
  }

  // Fetch today's tasks from API
  static Future<List<Map<String, dynamic>>?> fetchTodayTasks() async {
    if (_userId == null) {
      print('No user ID found');
      return null;
    }

    try {
      final response = await http.get(
        Uri.parse('https://backend-python-jdcw.onrender.com/api/$_userId/tasks/all'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> tasksData = json.decode(response.body);
        
        // Get today's date in YYYY-MM-DD format
        final now = DateTime.now();
        final todayStr = '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
        print('DEBUG: Today\'s date string: $todayStr');
        
        // Convert to List<Map<String, dynamic>> and filter by today's date
        final List<Map<String, dynamic>> allTasks = tasksData
            .map((task) => Map<String, dynamic>.from(task))
            .toList();
        
        // Filter tasks for today
        final List<Map<String, dynamic>> todayTasks = allTasks.where((task) {
          final taskDate = task['date']?.toString() ?? '';
          print('DEBUG: Comparing task date "$taskDate" with today "$todayStr"');
          return taskDate == todayStr;
        }).toList();
        
        print('DEBUG: Fetched ${allTasks.length} total tasks, ${todayTasks.length} for today');
        return todayTasks;
      } else {
        print('Failed to fetch today\'s tasks: ${response.statusCode}');
        print('Response body: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error fetching today\'s tasks: $e');
      return null;
    }
  }

  // Fetch month view events (completed and pending tasks by day)
  static Future<Map<String, Map<String, bool>>?> fetchMonthViewEvents({
    required int year,
    required int month,
  }) async {
    if (_userId == null) {
      print('No user ID found');
      return null;
    }

    try {
      final response = await http.get(
        Uri.parse('https://backend-python-jdcw.onrender.com/api/$_userId/events/month_view?year=$year&month=${month.toString().padLeft(2, '0')}'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        // Convert the response to the expected format
        final Map<String, Map<String, bool>> monthData = {};
        
        responseData.forEach((day, data) {
          if (data is Map<String, dynamic>) {
            monthData[day] = {
              'hasCompleted': data['hasCompleted'] ?? false,
              'hasPending': data['hasPending'] ?? false,
            };
          }
        });
        
        print('Fetched month view data for $year-$month: ${monthData.length} days with events');
        return monthData;
      } else {
        print('Failed to fetch month view events: ${response.statusCode}');
        print('Response body: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error fetching month view events: $e');
      return null;
    }
  }

  // Add a new task via API
  static Future<Map<String, dynamic>?> addTask({
    required String title,
    String? description,
    String? category,
    required String date, // Format: "2025-09-24"
    required String time, // Format: "14:30"
    String? reminderSetting,
  }) async {
    if (_userId == null) {
      print('No user ID found');
      return null;
    }

    try {
      final Map<String, dynamic> requestBody = {
        'title': title,
        'date': date,
        'time': time,
      };
      
      // Add optional fields if provided
      if (description != null && description.isNotEmpty) {
        requestBody['description'] = description;
      }
      if (category != null && category.isNotEmpty) {
        requestBody['category'] = category;
      }
      if (reminderSetting != null && reminderSetting.isNotEmpty) {
        requestBody['reminder_setting'] = reminderSetting;
      }

      final response = await http.post(
        Uri.parse('https://backend-python-jdcw.onrender.com/api/$_userId/tasks/add'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);
        print('Task added successfully: ${responseData['message']}');
        print('Task ID: ${responseData['task_id']}');
        
        return {
          'success': true,
          'message': responseData['message'],
          'task_id': responseData['task_id'],
        };
      } else {
        print('Failed to add task: ${response.statusCode}');
        print('Response body: ${response.body}');
        return {
          'success': false,
          'message': 'Failed to add task. Please try again.',
        };
      }
    } catch (e) {
      print('Error adding task: $e');
      return {
        'success': false,
        'message': 'Network error. Please check your connection.',
      };
    }
  }

  // Fetch all tasks from API
  static Future<List<Map<String, dynamic>>?> fetchAllTasks() async {
    if (_userId == null) {
      print('No user ID found');
      return null;
    }

    try {
      final response = await http.get(
        Uri.parse('https://backend-python-jdcw.onrender.com/api/$_userId/tasks/all'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> tasksData = json.decode(response.body);
        
        // Convert to List<Map<String, dynamic>> and ensure proper data types
        final List<Map<String, dynamic>> tasks = tasksData
            .map((task) => Map<String, dynamic>.from(task))
            .toList();
        
        print('Fetched ${tasks.length} tasks from API');
        return tasks;
      } else {
        print('Failed to fetch all tasks: ${response.statusCode}');
        print('Response body: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error fetching all tasks: $e');
      return null;
    }
  }

  // AI Add Task - Add an AI-generated task to the schedule
  // AI Chat - Have a conversation with AI about schedule and tasks
  static Future<String?> aiChat(String message) async {
    if (_userId == null) {
      print('No user ID found');
      return null;
    }

    try {
      final response = await http.post(
        Uri.parse('https://backend-python-jdcw.onrender.com/api/ai/chat'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'user_id': _userId,
          'message': message,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final reply = responseData['reply'] as String?;
        
        print('AI Chat response received: ${reply?.length ?? 0} characters');
        return reply;
      } else {
        print('Failed to get AI chat response: ${response.statusCode}');
        print('Response body: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error in AI chat: $e');
      return null;
    }
  }

  // Generate AI tasks from prompt
  static Future<List<Map<String, dynamic>>?> generateAITasks(String prompt) async {
    try {
      if (_userId == null) {
        throw Exception('User not logged in');
      }

      final response = await http.post(
        Uri.parse('https://backend-python-jdcw.onrender.com/api/$_userId/ai/generate-schedule'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'prompt': prompt,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        
        // Check if response has the expected structure
        if (responseData['success'] == true && responseData['tasks'] != null) {
          final List<dynamic> tasks = responseData['tasks'];
          return tasks.cast<Map<String, dynamic>>();
        } else {
          print('API returned success=false or no tasks');
          return [];
        }
      } else {
        throw Exception('Failed to generate tasks: ${response.statusCode}');
      }
    } catch (e) {
      print('Error generating AI tasks: $e');
      throw e;
    }
  }

  // Add AI generated task
  static Future<void> addAIGeneratedTask({
    required String title,
    required String description,
    required String category,
    required String date,
    required String time,
    required String reminder,
  }) async {
    try {
      if (_userId == null) {
        throw Exception('User not logged in');
      }

      final requestBody = {
        'title': title,
        'description': description,
        'category': category,
        'date': date,
        'time': time,
        'reminder_setting': reminder,
      };

      print('Sending AI task request to: https://backend-python-jdcw.onrender.com/api/$_userId/ai/add-task');
      print('Request body: ${json.encode(requestBody)}');

      final response = await http.post(
        Uri.parse('https://backend-python-jdcw.onrender.com/api/$_userId/ai/add-task'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(requestBody),
      );

      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode != 200 && response.statusCode != 201) {
        String errorMessage = 'Failed to add AI task: ${response.statusCode}';
        
        try {
          final responseData = json.decode(response.body);
          if (responseData['message'] != null) {
            errorMessage = responseData['message'];
          } else if (responseData['error'] != null) {
            errorMessage = responseData['error'];
          }
        } catch (e) {
          // If response body is not valid JSON, use the raw response
          if (response.body.isNotEmpty) {
            errorMessage = 'Server error: ${response.body}';
          }
        }
        
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Error adding AI generated task: $e');
      throw e;
    }
  }

  // Toggle task done status
  static Future<bool> toggleTaskDone(int taskId) async {
    if (_userId == null) {
      print('No user ID found');
      return false;
    }

    try {
      final response = await http.post(
        Uri.parse('https://backend-python-jdcw.onrender.com/api/$_userId/task/$taskId/toggle_done'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        print('Task status toggled successfully');
        return true;
      } else {
        print('Failed to toggle task status: ${response.statusCode}');
        print('Response body: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error toggling task status: $e');
      return false;
    }
  }

  // Delete task
  static Future<bool> deleteTask(int taskId) async {
    if (_userId == null) {
      print('No user ID found');
      return false;
    }

    try {
      final response = await http.delete(
        Uri.parse('https://backend-python-jdcw.onrender.com/api/$_userId/task/$taskId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        print('Task deleted successfully');
        return true;
      } else {
        print('Failed to delete task: ${response.statusCode}');
        print('Response body: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error deleting task: $e');
      return false;
    }
  }

  // Check if user is logged in
  static bool get isLoggedIn => _userId != null;
}