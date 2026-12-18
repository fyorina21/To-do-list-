
import 'package:flutter/material.dart';
import 'task.dart';
import 'screens/add_task_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() {
    return _MyAppState();
  }
}

class _MyAppState extends State<MyApp> {

  bool isDarkMode = false;

  void changeTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),

      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),

      themeMode: isDarkMode
          ? ThemeMode.dark
          : ThemeMode.light,

      home: HomeScreen(
        isDarkMode: isDarkMode,
        changeTheme: changeTheme,
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {

  final bool isDarkMode;
  final VoidCallback changeTheme;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.changeTheme,
  });

  @override
  State<HomeScreen> createState() {
    return _HomeScreenState();
  }
}

class _HomeScreenState extends State<HomeScreen> {

  List<Task> tasks = [];

  // Add a new task
  void openAddTaskScreen() async {

    final newTask = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddTaskScreen(),
      ),
    );

    if (newTask != null) {
      setState(() {
        tasks.add(
          Task(
            title: newTask['title']!,
            description: newTask['description']!,
            priority: newTask['priority']!,
          ),
        );
      });
    }
  }

  // Edit an existing task
  void editTask(int index) async {

    final updatedTask = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (context) => AddTaskScreen(
          title: tasks[index].title,
          description: tasks[index].description,
          priority: tasks[index].priority,
        ),
      ),
    );

    if (updatedTask != null) {
      setState(() {
        tasks[index].title = updatedTask['title']!;
        tasks[index].description = updatedTask['description']!;
        tasks[index].priority = updatedTask['priority']!;
      });
    }
  }

  // Delete a task and allow undo
  void deleteTask(int index) {

    Task deletedTask = tasks[index];

    setState(() {
      tasks.removeAt(index);
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Task deleted'),

        action: SnackBarAction(
          label: 'UNDO',

          onPressed: () {
            setState(() {
              tasks.insert(index.clamp(0, tasks.length), deletedTask);
            });
          },
        ),
      ),
    );
  }

  // Mark a task as completed
  void markTask(int index, bool value) {
    setState(() {
      tasks[index].isCompleted = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My To-Do List'),

        actions: [
          IconButton(
            onPressed: widget.changeTheme,

            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            Text(
              'Total Tasks: ${tasks.length}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: tasks.length,

                itemBuilder: (context, index) {
                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 500),

                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: child,
                      );
                    },

                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),

                      margin: const EdgeInsets.symmetric(vertical: 5),

                      decoration: BoxDecoration(
                        color: tasks[index].isCompleted
                            ? Colors.green.withValues(alpha: 0.1)
                            : Theme.of(context).cardColor,

                        borderRadius: BorderRadius.circular(10),
                      ),

                      child: ListTile(

                        leading: Checkbox(
                          value: tasks[index].isCompleted,

                          onChanged: (value) {
                            markTask(index, value!);
                          },
                        ),

                        title: Text(
                          tasks[index].title,

                          style: TextStyle(
                            decoration: tasks[index].isCompleted
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),

                        subtitle: Text(
                          '${tasks[index].description} | ${tasks[index].priority}',
                        ),

                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [

                            // Edit button
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.blue,
                              ),

                              onPressed: () {
                                editTask(index);
                              },
                            ),

                            // Delete button
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),

                              onPressed: () {
                                deleteTask(index);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed: openAddTaskScreen,

                child: const Text('Add New Task'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
