import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app/cubit/todo_cubit.dart';
import 'package:todo_app/models/todo_model.dart';

class UpdateTask extends StatefulWidget {
  const UpdateTask({super.key});

  @override
  State<UpdateTask> createState() => _UpdateTaskState();
}

class _UpdateTaskState extends State<UpdateTask> {
  int priority = 0;
  String taskName = "";
  String description = "";
  late bool isEdit;
  Todo? todo;

  late TextEditingController taskNameController;
  late TextEditingController descriptionController;

  @override
  void initState() {
    super.initState();
    taskNameController = TextEditingController();
    descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    taskNameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      todo = args['todo'] as Todo?;
      isEdit = args['isEdit'] as bool? ?? false;
      if (isEdit && todo != null) {
        taskName = todo!.name;
        description = todo!.description;
        priority = todo!.priority;
        taskNameController.text = taskName;
        descriptionController.text = description;
      }
    } else {
      isEdit = false;
      todo = null;

      taskNameController.text = "";
      descriptionController.text = "";
    }
  }

  void editTask(String id) {
    final name = taskNameController.text.trim();
    final desc = descriptionController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Task name cannot be empty"),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    if (name.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Task name must be at least 3 characters long"),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    final todoCubit = BlocProvider.of<TodoCubit>(context);
    todoCubit.editTodo(name, desc, priority, id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Task updated successfully"),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 1),
      ),
    );
    Navigator.pushReplacementNamed(context, "/home");
  }

  void addNewTask() {
    final name = taskNameController.text.trim();
    final desc = descriptionController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Task name cannot be empty"),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    if (name.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Task name must be at least 3 characters long"),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    final todoCubit = BlocProvider.of<TodoCubit>(context);
    todoCubit.addTodo(name, desc, priority);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Task added successfully"),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 1),
      ),
    );
    Navigator.pushReplacementNamed(context, "/home");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).shadowColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          isEdit ? "Edit Task" : "Add Task",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: Color(0xff2f2f2f),
            letterSpacing: 1.2,
          ),
        ),
        actions: [
          GestureDetector(
            onTap: () {
              Navigator.pushReplacementNamed(context, "/home");
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Icon(Icons.close, size: 24, color: Color(0xff2f2f2f)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 16),
                  FormItem(
                    title: "Task Name",
                    hintText: "What needs to be done?",
                    controller: taskNameController,
                  ),
                  SizedBox(height: 32),
                  FormItem(
                    title: "Description",
                    hintText: "add extra description of task (optional)",
                    controller: descriptionController,
                  ),
                  SizedBox(height: 32),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Text(
                          "Priority",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: Color(0xff2f2f2f),
                          ),
                        ),
                      ),
                      SizedBox(height: 8),
                      //add high low and medium priority
                      Row(
                        children: [
                          ChoiceChip(
                            label: Text("Nice To Do"),
                            selected: priority == 0,
                            selectedColor: Colors.blue.withAlpha(120),
                            onSelected: (bool selected) {
                              setState(() {
                                priority = 0;
                              });
                            },
                          ),
                          SizedBox(width: 12),
                          ChoiceChip(
                            label: Text("Should Do"),
                            selected: priority == 1,
                            selectedColor: Colors.purple.withAlpha(180),
                            onSelected: (bool selected) {
                              setState(() {
                                priority = 1;
                              });
                            },
                          ),
                          SizedBox(width: 12),

                          ChoiceChip(
                            label: Text("Must Do"),
                            selected: priority == 2,
                            selectedColor: Colors.red.withAlpha(180),
                            onSelected: (bool selected) {
                              setState(() {
                                priority = 2;
                              });
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),
            GestureDetector(
              onTap: () {
                if (isEdit && todo != null) {
                  editTask(todo!.id);
                } else {
                  addNewTask();
                }
              },
              child: Container(
                padding: EdgeInsets.all(12),
                margin: EdgeInsets.only(left: 24, right: 24, bottom: 60),
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                  color: Theme.of(context).primaryColor,
                ),
                child: Center(
                  child: Text(
                    "Done",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.white,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FormItem extends StatelessWidget {
  final String title;
  final String hintText;
  final TextEditingController controller;
  const FormItem({
    super.key,
    required this.title,
    required this.hintText,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6),
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Color(0xff2f2f2f),
            ),
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          textDirection: TextDirection.ltr,
          controller: controller,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(
              color: Colors.black.withAlpha(105),
              fontSize: 13,
            ),
            filled: true,
            isCollapsed: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 13,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: Theme.of(context).primaryColor,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
