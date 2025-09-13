import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app/common/routes/asset_routes.dart';
import 'package:todo_app/cubit/todo_cubit.dart';
import 'package:todo_app/models/todo_model.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).shadowColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          "Task Tracker",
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
              Navigator.pushNamed(context, "/history");
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Icon(Icons.history, size: 24, color: Color(0xff2f2f2f)),
            ),
          ),
        ],
      ),
      body: BlocBuilder<TodoCubit, List<Todo>>(
        builder: (context, todos) {
          if (todos.isEmpty) {
            return Center(
              child: Stack(
                children: [
                  Image.asset(AssetImages.todoHome, height: 400, width: 400),
                  Positioned(
                    bottom: 75,
                    left: 100,
                    child: Text(
                      "Tasks you add will appear here ",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 16,
                        color: Color(0xff2f2f2f),
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            itemCount: todos.length,
            itemBuilder: (context, index) {
              final todo = todos[index];
              final bottomMargin = index == todos.length - 1 ? 80.0 : 4.0;
              return TaskItem(bottomMargin: bottomMargin, todo: todo);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        foregroundColor: Colors.white,
        backgroundColor: Theme.of(context).primaryColor,
        onPressed: () {
          Navigator.pushReplacementNamed(context, "/update");
        },
        child: Icon(Icons.add),
      ),
    );
  }
}

class TaskItem extends StatefulWidget {
  const TaskItem({super.key, required this.bottomMargin, required this.todo});

  final double bottomMargin;
  final Todo todo;

  @override
  State<TaskItem> createState() => _TaskItemState();
}

class _TaskItemState extends State<TaskItem> {
  late bool isCompleted = widget.todo.isCompleted;
  String get priorityText {
    switch (widget.todo.priority) {
      case 0:
        return "Nice To Do";
      case 1:
        return "Should Do";
      case 2:
        return "Must Do";
      default:
        return "Do It Later";
    }
  }

  Color get color {
    switch (widget.todo.priority) {
      case 0:
        return Colors.blue;
      case 1:
        return Colors.purple;
      case 2:
        return Colors.red;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isCompleted ? 0.8 : 1.0,
      child: Container(
        margin: EdgeInsets.only(
          left: 12,
          top: 4,
          right: 16,
          bottom: widget.bottomMargin,
        ),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(12)),
          boxShadow: isCompleted
              ? []
              : [
                  BoxShadow(
                    color: Colors.black38,
                    offset: Offset(0.5, 0.5),
                    blurRadius: 1,
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    widget.todo.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xff2f2f2f),
                      letterSpacing: 0.6,
                      overflow: TextOverflow.fade,
                      decoration: isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isCompleted = !isCompleted;
                    });
                  },
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 200),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? Theme.of(context).primaryColor
                          : Colors.transparent,
                      border: Border.all(
                        color: isCompleted
                            ? Theme.of(context).primaryColor
                            : Colors.grey,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: isCompleted
                        ? Icon(Icons.check, color: Colors.white, size: 18)
                        : null,
                  ),
                ),
              ],
            ),
            if (widget.todo.description.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(right: 20),
                child: Text(
                  widget.todo.description,
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    color: Color(0xff2f2f2f).withAlpha(200),
                    overflow: TextOverflow.fade,
                    decoration: isCompleted
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
              ),
            ],
            SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(vertical: 2, horizontal: 8),
                  decoration: BoxDecoration(
                    color: color.withAlpha(25),
                    borderRadius: BorderRadius.all(Radius.circular(4)),
                    border: Border.all(color: color, width: 0.5),
                  ),
                  child: Text(
                    priorityText,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: color,
                      overflow: TextOverflow.fade,
                    ),
                  ),
                ),
                Text(
                  "Last updated: ${widget.todo.lastUpdated.hour}:${widget.todo.lastUpdated.minute} ${widget.todo.lastUpdated.day}/${widget.todo.lastUpdated.month}/${widget.todo.lastUpdated.year}",
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 12,
                    color: Color(0xff2f2f2f).withAlpha(150),
                    overflow: TextOverflow.fade,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
