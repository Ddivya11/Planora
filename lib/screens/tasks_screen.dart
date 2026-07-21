import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/firestore_service.dart';
import '../widgets/gradient_background.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final FirestoreService firestore = FirestoreService();

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  String selectedCategory = "Academic";
  String selectedPriority = "Medium";
  String selectedFilter = "All";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 15),

                const Text(
                  "PLANORA",
                  style: TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    color: Color(0xFF5B4BDB),
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  "Plan your day. Own your progress.",
                  style: TextStyle(fontSize: 15, color: Colors.black54),
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ChoiceChip(
                      label: const Text("All"),
                      selected: selectedFilter == "All",
                      onSelected: (_) {
                        setState(() {
                          selectedFilter = "All";
                        });
                      },
                    ),

                    ChoiceChip(
                      label: const Text("Pending"),
                      selected: selectedFilter == "Pending",
                      onSelected: (_) {
                        setState(() {
                          selectedFilter = "Pending";
                        });
                      },
                    ),

                    ChoiceChip(
                      label: const Text("Completed"),
                      selected: selectedFilter == "Completed",
                      onSelected: (_) {
                        setState(() {
                          selectedFilter = "Completed";
                        });
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Expanded(
                  child: StreamBuilder<List<TaskModel>>(
                    stream: firestore.getTasks(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.task_alt,
                                size: 80,
                                color: Color(0xFF6C63FF),
                              ),
                              SizedBox(height: 20),
                              Text(
                                "No tasks yet!",
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                "Tap + to create your first task.",
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      }

                      List<TaskModel> tasks = snapshot.data!;

                      if (selectedFilter == "Pending") {
                        tasks = tasks
                            .where((task) => !task.isCompleted)
                            .toList();
                      } else if (selectedFilter == "Completed") {
                        tasks = tasks
                            .where((task) => task.isCompleted)
                            .toList();
                      }

                      return ListView.builder(
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          final task = tasks[index];

                          Color priorityColor;

                          switch (task.priority) {
                            case "High":
                              priorityColor = Colors.red.shade100;
                              break;
                            case "Medium":
                              priorityColor = Colors.amber.shade100;
                              break;
                            default:
                              priorityColor = Colors.green.shade100;
                          }

                          return Card(
                            color: priorityColor,
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: ListTile(
                              leading: Checkbox(
                                value: task.isCompleted,
                                onChanged: (_) async {
                                  await firestore.toggleTask(
                                    task.id,
                                    task.isCompleted,
                                  );
                                },
                              ),
                              title: Text(
                                task.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  decoration: task.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (task.description.isNotEmpty)
                                    Text(task.description),
                                  const SizedBox(height: 4),
                                  Text("${task.category} • ${task.priority}"),
                                ],
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () async {
                                  await firestore.deleteTask(task.id);
                                },
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text("Add Task"),
        onPressed: () {
          titleController.clear();
          descriptionController.clear();

          selectedCategory = "Academic";
          selectedPriority = "Medium";

          showDialog(
            context: context,
            builder: (_) {
              return StatefulBuilder(
                builder: (context, setDialogState) {
                  return AlertDialog(
                    title: const Text("Add Task"),
                    content: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(
                            controller: titleController,
                            decoration: const InputDecoration(
                              labelText: "Title",
                            ),
                          ),

                          const SizedBox(height: 12),

                          TextField(
                            controller: descriptionController,
                            decoration: const InputDecoration(
                              labelText: "Description",
                            ),
                          ),

                          const SizedBox(height: 12),

                          DropdownButtonFormField<String>(
                            value: selectedCategory,
                            decoration: const InputDecoration(
                              labelText: "Category",
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: "Academic",
                                child: Text("Academic"),
                              ),
                              DropdownMenuItem(
                                value: "Work",
                                child: Text("Work"),
                              ),
                              DropdownMenuItem(
                                value: "Personal",
                                child: Text("Personal"),
                              ),
                              DropdownMenuItem(
                                value: "Health",
                                child: Text("Health"),
                              ),
                              DropdownMenuItem(
                                value: "Other",
                                child: Text("Other"),
                              ),
                            ],
                            onChanged: (value) {
                              setDialogState(() {
                                selectedCategory = value!;
                              });
                            },
                          ),

                          const SizedBox(height: 12),

                          DropdownButtonFormField<String>(
                            value: selectedPriority,
                            decoration: const InputDecoration(
                              labelText: "Priority",
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: "High",
                                child: Text("High"),
                              ),
                              DropdownMenuItem(
                                value: "Medium",
                                child: Text("Medium"),
                              ),
                              DropdownMenuItem(
                                value: "Low",
                                child: Text("Low"),
                              ),
                            ],
                            onChanged: (value) {
                              setDialogState(() {
                                selectedPriority = value!;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Cancel"),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          if (titleController.text.trim().isEmpty) return;

                          await firestore.addTask(
                            title: titleController.text.trim(),
                            description: descriptionController.text.trim(),
                            category: selectedCategory,
                            priority: selectedPriority,
                          );

                          if (!context.mounted) return;

                          Navigator.pop(context);
                        },
                        child: const Text("Save"),
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
