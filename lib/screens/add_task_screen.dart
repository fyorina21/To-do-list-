
import 'package:flutter/material.dart';

class AddTaskScreen extends StatefulWidget {
  final String? title;
  final String? description;
  final String? priority;

  const AddTaskScreen({
    super.key,
    this.title,
    this.description,
    this.priority,
  });

  @override
  State<AddTaskScreen> createState() {
    return _AddTaskScreenState();
  }
}

class _AddTaskScreenState extends State<AddTaskScreen> {

  late TextEditingController titleController;
  late TextEditingController descriptionController;

  String priority = 'Medium';

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(
      text: widget.title ?? '',
    );

    descriptionController = TextEditingController(
      text: widget.description ?? '',
    );

    priority = widget.priority ?? 'Medium';
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title == null ? 'Add New Task' : 'Edit Task',
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Task Title',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            DropdownButtonFormField<String>(
              value: priority,

              decoration: const InputDecoration(
                labelText: 'Priority',
                border: OutlineInputBorder(),
              ),

              items: ['Low', 'Medium', 'High'].map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item),
                );
              }).toList(),

              onChanged: (value) {
                setState(() {
                  priority = value!;
                });
              },
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed: () {
                  if (titleController.text.trim().isNotEmpty) {
                    Navigator.pop(
                      context,
                      {
                        'title': titleController.text,
                        'description': descriptionController.text,
                        'priority': priority,
                      },
                    );
                  }
                },

                child: Text(
                  widget.title == null ? 'Save Task' : 'Update Task',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
