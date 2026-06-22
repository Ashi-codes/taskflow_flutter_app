import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import 'login_screen.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../services/api_service.dart';

import '../models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

  // week 4
  List<dynamic> users = [];
  bool isLoadingUsers = false;
  String userError = "";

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
    fetchUsers();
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
  Future<void> fetchUsers() async {
    try {
      setState(() {
        isLoadingUsers = true;
        userError = "";
      });

      users = await ApiService.fetchUsers();

      print("Users Loaded: ${users.length}");

      setState(() {
        isLoadingUsers = false;
      });
    } catch (e) {
      print("ERROR => $e");

      setState(() {
        isLoadingUsers = false;
        userError = e.toString();
      });
    }
  }



  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();

    final key = 'tasks_${userEmail ?? "guest"}';

    prefs.setString(key, json.encode(tasks));
  }
  // ================= CRUD =================
  void addTask(String title) {
    void addTask(String title) {
      Provider.of<TaskProvider>(
        context,
        listen: false,
      ).addTask(title);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Task Added Successfully"),
        ),
      );
    }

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
    Provider.of<TaskProvider>(
      context,
      listen: false,
    ).updateTask(index, title);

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
    Provider.of<TaskProvider>(
      context,
      listen: false,
    ).deleteTask(index);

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
    Provider.of<TaskProvider>(
      context,
      listen: false,
    ).toggleTask(index, value);
  }
  void clearAll() {
    Provider.of<TaskProvider>(
      context,
      listen: false,
    ).clearAll();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("All Tasks Cleared"),
        backgroundColor: Colors.deepPurple,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
    );
  }

  // ================= FILTER =================
  List<Map<String, dynamic>> get filteredTasks {
    var temp = Provider.of<TaskProvider>(
      context,
      listen: false,
    ).tasks;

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
    final taskProvider = Provider.of<TaskProvider>(context);
    final tasks = taskProvider.tasks;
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

      body: SafeArea(
        child: Column(

          children: [
        // loged in with
            Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.deepPurple, Colors.purpleAccent],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 18, //  avatar
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person, color: Colors.deepPurple, size: 18),
                    ),
                    const SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        FirebaseAuth.instance.currentUser?.email ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13, //txt
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // ================= SEARCH =================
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

            // ================= STATS =================
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _stat("Total", total, Colors.blue),
                _stat("Done", done, Colors.green),
                _stat("Pending", pending, Colors.orange),
              ],
            ),

            const SizedBox(height: 10),

            // ================= FILTER CHIPS =================
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ["All", "Completed", "Pending"]
                    .map((e) => _chip(e))
                    .toList(),
              ),
            ),

            const SizedBox(height: 10),

            // ================= MAIN CONTENT =================
      Expanded(
        child: ListView(
          children: [

                    // ================= USERS LOADING =================
                    if (isLoadingUsers)
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(),
                      ),

                    // ================= USERS ERROR =================
                    if (userError.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          userError,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),

                    // ================= USERS LIST =================
                    if (!isLoadingUsers && users.isNotEmpty)
                      SizedBox(
                        height: 170,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: users.length,
                          itemBuilder: (context, index) {
                            final user = users[index];

                            return Container(
                              width: 200,
                              margin: const EdgeInsets.all(8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: const [
                                  BoxShadow(
                                    blurRadius: 5,
                                    color: Colors.black12,
                                  )
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircleAvatar(
                                    radius: 26,
                                    backgroundImage: NetworkImage(
                                      'https://i.pravatar.cc/150?img=${user.id}',
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    user.name,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    user.email,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),

                    const SizedBox(height: 10),

                    StreamBuilder(
                      stream: FirebaseFirestore.instance.collection("users").snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const CircularProgressIndicator();
                        }

                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Text("No Firestore users found");
                        }

                        final firestoreUsers = snapshot.data!.docs;

                        return SizedBox(
                          height: 160,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: firestoreUsers.length,
                            itemBuilder: (context, index) {
                              final user = firestoreUsers[index];

                              return Container(
                                width: 180,
                                margin: const EdgeInsets.all(8),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: const [
                                    BoxShadow(blurRadius: 5, color: Colors.black12),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.person, size: 40, color: Colors.deepPurple),
                                    const SizedBox(height: 10),
                                    Text(
                                      user["email"],
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),

                    // ================= TASKS =================
                    filteredTasks.isEmpty
                        ? const Padding(
                      padding: EdgeInsets.only(top: 80),
                      child: Column(
                        children: [
                          Icon(
                            Icons.task_alt_rounded,
                            size: 70,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 10),
                          Text("No Tasks Yet"),
                        ],
                      ),
                    )
                    :ListView.builder(
                      padding: const EdgeInsets.only(bottom: 80),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredTasks.length,
                      itemBuilder: (context, index) {
                        final task = filteredTasks[index];
                        final i = tasks.indexWhere(
                                (t) => t["createdAt"] == task["createdAt"]);

                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: const [
                              BoxShadow(
                                blurRadius: 5,
                                color: Colors.black12,
                              )
                            ],
                          ),
                          child: ListTile(
                            leading: Checkbox(
                              value: task["done"],
                              activeColor: Colors.deepPurple,
                              onChanged: (v) => toggleTask(i, v!),
                            ),

                            title: Text(task["title"]),

                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blue,
                                  ),
                                  onPressed: () => _editDialog(i, task),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => deleteTask(i),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

          ],
        ),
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
            onPressed: () {
              if (c.text.trim().isEmpty) return;

              Provider.of<TaskProvider>(context, listen: false)
                  .addTask(c.text.trim());

              Navigator.pop(context);

              if (!context.mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Task Added Successfully "),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text("Add"),
          )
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