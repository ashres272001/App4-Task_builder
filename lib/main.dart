import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// Main app widget
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TaskHomePage(),
    );
  }
}

// Simple model class for one task
class TaskItem {
  String title;
  String detail;
  bool isDone;

  TaskItem({
    required this.title,
    required this.detail,
    this.isDone = false,
  });
}

// Main home page (stateful because tasks change)
class TaskHomePage extends StatefulWidget {
  const TaskHomePage({super.key});

  @override
  State<TaskHomePage> createState() => _TaskHomePageState();
}

class _TaskHomePageState extends State<TaskHomePage> {
  // List to store all tasks
  final List<TaskItem> tasks = [];

  // Controllers to read input from dialog fields
  final TextEditingController titleController = TextEditingController();
  final TextEditingController detailController = TextEditingController();

  // Opens a dialog to add a task
  void openAddTaskDialog() {
    // Clear old text before showing dialog
    titleController.clear();
    detailController.clear();

    // Shows popup dialog
    showDialog(
      context: context,
      builder: (context) {
        // Alert dialog UI
        return AlertDialog(
          // Dialog title
          title: const Text("Add Task"),

          scrollable: true,

          
          content: SingleChildScrollView(
            child: Column(
              // Keeps column only as tall as needed
              mainAxisSize: MainAxisSize.min,
              children: [
                // Input for task title
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: "Task Heading",
                    border: OutlineInputBorder(),
                  ),
                ),

                // Space between fields
                const SizedBox(height: 12),

                // Input for task detail
                TextField(
                  controller: detailController,
                  decoration: const InputDecoration(
                    labelText: "Task Detail",
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),

          // Buttons at the bottom
          actions: [
            // Cancel button closes dialog
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),

            // Add button saves the task
            ElevatedButton(
              onPressed: addTask,
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  // Adds a task to the list
  void addTask() {
    // Reads title input
    final String title = titleController.text.trim();

    // Reads detail input
    final String detail = detailController.text.trim();

    // If either field is empty, show message
    if (title.isEmpty || detail.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter both heading and detail.")),
      );
      return;
    }

    // Add task to list and update UI
    setState(() {
      tasks.add(TaskItem(title: title, detail: detail));
    });

    // Close the dialog after adding
    Navigator.pop(context);
  }

  // Toggles a task done/not done
  void toggleDone(int index, bool? value) {
    setState(() {
      tasks[index].isDone = value ?? false;
    });
  }

  // Deletes a task from the list
  void deleteTask(int index) {
    setState(() {
      tasks.removeAt(index);
    });
  }

  // Clean up controllers when page closes
  @override
  void dispose() {
    titleController.dispose();
    detailController.dispose();
    super.dispose();
  }

  // Builds the main UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // App bar title
      appBar: AppBar(
        title: const Text("HW4 - Task Tracker"),
      ),

      // Floating button to add tasks
      floatingActionButton: FloatingActionButton(
        onPressed: openAddTaskDialog,
        child: const Icon(Icons.add),
      ),

      // If no tasks, show message; otherwise show list
      body: tasks.isEmpty
          ? const Center(
              child: Text(
                "No tasks yet.\nTap + to add one.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              // Number of items
              itemCount: tasks.length,

              // Builds each task row
              itemBuilder: (context, index) {
                final task = tasks[index];

                // Allows swipe to delete
                return Dismissible(
                  key: ValueKey("${task.title}-$index"),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => deleteTask(index),

                  // Background shown when swiping
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: const Icon(Icons.delete),
                  ),

                  // List item UI
                  child: ListTile(
                    // Checkbox for done
                    leading: Checkbox(
                      value: task.isDone,
                      onChanged: (value) => toggleDone(index, value),
                    ),

                    // Task title text
                    title: Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 18,
                        decoration:
                            task.isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),

                    // Task detail text
                    subtitle: Text(
                      task.detail,
                      style: TextStyle(
                        decoration:
                            task.isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
