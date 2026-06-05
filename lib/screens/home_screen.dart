import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> tasks = [];
  String selectedFilter = "All";
  String? userEmail;

  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  // ================= USER =================
  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();

    userEmail = prefs.getString("currentUser") ?? "";

    if (userEmail!.isEmpty) {
      userEmail = "guest";
    }

    loadTasks();
  }

  // ================= USER SEPARATE DATA (IMPORTANT FIX) =================
  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();

    final key = 'tasks_${userEmail ?? "guest"}';

    final data = prefs.getString(key);

    if (data != null) {
      tasks = List<Map<String, dynamic>>.from(json.decode(data));
    } else {
      tasks = [];
    }

    setState(() {});
  }

  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();

    final key = 'tasks_${userEmail ?? "guest"}';

    prefs.setString(key, json.encode(tasks));
  }
  // ================= CRUD =================
  void addTask(String title) {
    tasks.add({
      "title": title,
      "done": false,
      "createdAt": DateTime.now().toString(),
    }

    );

    saveTasks();
    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Task Added Successfully"),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void updateTask(int index, String title) {
    tasks[index]["title"] = title;
    saveTasks();
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Task Updated Successfully"),
        backgroundColor: Colors.blue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }


  void deleteTask(int index) {
    tasks.removeAt(index);
    saveTasks();
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Task Deleted Successfully"),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void toggleTask(int index, bool value) {
    tasks[index]["done"] = value;
    saveTasks();
    setState(() {});
  }
  void clearAll() {
    tasks.clear();

    saveTasks();
    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("All Tasks Cleared"),
        backgroundColor: Colors.deepPurple,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("currentUser");

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  // ================= FILTER =================
  List<Map<String, dynamic>> get filteredTasks {
    var temp = tasks;

    if (searchController.text.isNotEmpty) {
      temp = temp
          .where((t) => t["title"]
          .toString()
          .toLowerCase()
          .contains(searchController.text.toLowerCase()))
          .toList();
    }

    if (selectedFilter == "Completed") {
      temp = temp.where((t) => t["done"] == true).toList();
    } else if (selectedFilter == "Pending") {
      temp = temp.where((t) => t["done"] == false).toList();
    }

    return temp;
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    int total = tasks.length;
    int done = tasks.where((t) => t["done"] == true).length;
    int pending = tasks.where((t) => t["done"] == false).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),

      appBar: AppBar(
        title: const Text("TaskFlow"),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.deepPurple),
            onPressed: _confirmLogout,
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever, color: Colors.red),
            onPressed: _confirmClear,
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: _addDialog,
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: "Search tasks...",
                prefixIcon: const Icon(Icons.search, color: Colors.deepPurple),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _stat("Total", total, Colors.blue),
              _stat("Done", done, Colors.green),
              _stat("Pending", pending, Colors.orange),
            ],
          ),

          const SizedBox(height: 10),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ["All", "Completed", "Pending"]
                  .map((e) => _chip(e))
                  .toList(),
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: filteredTasks.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.task_alt_rounded,
                    size: 90,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "No Tasks Yet",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Tap + button to create your first task",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              itemCount: filteredTasks.length,
              itemBuilder: (context, index) {
                final task = filteredTasks[index];
                final i = tasks.indexWhere((t) =>
                t["createdAt"] == task["createdAt"]
                );

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    leading: Checkbox(
                      value: task["done"],
                      activeColor: Colors.deepPurple,
                      onChanged: (v) => toggleTask(i, v!),
                    ),
                    title: Text(
                      task["title"],
                      style: TextStyle(
                        decoration:
                        task["done"] ? TextDecoration.lineThrough : null,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _editDialog(i, task),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => deleteTask(i),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
  // ================= ADD DIALOG (COLORED + IMPROVED) =================
  void _addDialog() {
    TextEditingController c = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          "New Task",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.deepPurple,
          ),
        ),
        content: TextField(
          controller: c,
          decoration: InputDecoration(
            hintText: "Enter task name...",
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Cancel",
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              if (c.text.trim().isNotEmpty) {
                addTask(c.text.trim());
              }
              Navigator.pop(context);
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }
  // ================= EDIT DIALOG =================
  void _editDialog(int i, Map task) {
    TextEditingController c =
    TextEditingController(text: task["title"]);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(" Edit Task  ✏️"),
        content: TextField(controller: c),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
            ),
            onPressed: () {
              updateTask(i, c.text);
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  // ================= CONFIRM LOGOUT =================
  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          "Logout",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Colors.grey,
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white, // ⭐ THIS FIXES TEXT VISIBILITY
              padding: const EdgeInsets.symmetric(horizontal: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              logout();
            },
            child: const Text(
              "LOGOUT",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= CONFIRM CLEAR =================
  void _confirmClear() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(
          "Clear All Tasks",
          style: TextStyle(color: Colors.red),
        ),
        content: const Text("This will delete all tasks permanently."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () {
              Navigator.pop(context);
              clearAll();
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  // ================= WIDGETS =================
  Widget _stat(String title, int count, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      width: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text("$count",
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color)),
          Text(title),
        ],
      ),
    );
  }

  Widget _chip(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: selectedFilter == label,
        onSelected: (_) => setState(() => selectedFilter = label),
        selectedColor: Colors.deepPurple.shade100,
      ),
    );
  }
}