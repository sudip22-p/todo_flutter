import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:todo_app/common/routes/asset_routes.dart';
import 'package:todo_app/cubit/todo_cubit.dart';
import 'package:todo_app/models/todo_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int filter = 0; // 0: All, 1: Completed, 2: Pending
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
              return Column(
                children: [
                  if (index == 0) ...[
                    //filters
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          SearchFilterItem(
                            label: "All",
                            isActive: filter == 0,
                            onClick: () {
                              setState(() {
                                filter = 0;
                              });
                            },
                          ),
                          const SizedBox(width: 8),
                          SearchFilterItem(
                            label: "Completed",
                            isActive: filter == 1,
                            icon: Icons.check_circle_outline,
                            onClick: () {
                              setState(() {
                                filter = 1;
                              });
                            },
                          ),
                          const SizedBox(width: 8),
                          SearchFilterItem(
                            label: "Pending",
                            isActive: filter == 2,
                            icon: Icons.pending_actions,
                            onClick: () {
                              setState(() {
                                filter = 2;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (filter == 0 &&
                      todo.lastUpdated.isAfter(
                        DateTime.now().subtract(Duration(days: 1)),
                      )) ...[
                    TaskItem(bottomMargin: bottomMargin, todo: todo),
                  ] else if (filter == 1 &&
                      todo.isCompleted &&
                      todo.lastUpdated.isAfter(
                        DateTime.now().subtract(Duration(days: 1)),
                      )) ...[
                    TaskItem(bottomMargin: bottomMargin, todo: todo),
                  ] else if (filter == 2 &&
                      !todo.isCompleted &&
                      todo.lastUpdated.isAfter(
                        DateTime.now().subtract(Duration(days: 1)),
                      )) ...[
                    TaskItem(bottomMargin: bottomMargin, todo: todo),
                  ],
                ],
              );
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
      child: Padding(
        padding: EdgeInsets.only(bottom: widget.bottomMargin),
        child: Slidable(
          key: Key(widget.todo.id),
          endActionPane: ActionPane(
            motion: const DrawerMotion(),
            extentRatio: 0.5,
            children: [
              SlidableAction(
                onPressed: (_) async {
                  Navigator.pushNamed(
                    context,
                    "/update",
                    arguments: {'todo': widget.todo, 'isEdit': true},
                  );
                },
                backgroundColor: Colors.blueGrey,
                foregroundColor: Colors.white,
                icon: Icons.edit,
                label: 'Edit',
              ),
              SlidableAction(
                onPressed: (_) async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text("Delete Task"),
                      content: Text("Delete '${widget.todo.name}'?"),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text("Cancel"),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(
                            "Delete",
                            style: TextStyle(color: Colors.redAccent),
                          ),
                        ),
                      ],
                    ),
                  );

                  if (confirmed == true) {
                    if (context.mounted) {
                      context.read<TodoCubit>().deleteTodo(widget.todo.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Task deleted successfully"),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    }
                  }
                },
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                icon: Icons.delete,
                label: 'Delete',
              ),
            ],
          ),
          child: Container(
            margin: EdgeInsets.only(left: 16, top: 4, right: 18),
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
                          context.read<TodoCubit>().toggleCompletion(
                            widget.todo.id,
                          );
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
                          decoration: isCompleted
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                    ),
                    Text(
                      "Last updated: ${widget.todo.lastUpdated.hour.toString().padLeft(2, '0')}:${widget.todo.lastUpdated.minute.toString().padLeft(2, '0')} ~ ${widget.todo.lastUpdated.day}/${widget.todo.lastUpdated.month}/${widget.todo.lastUpdated.year}",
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
        ),
      ),
    );
  }
}

class SearchFilterItem extends StatelessWidget {
  final dynamic label;
  final dynamic icon;
  final bool isActive;
  final VoidCallback? onClick;

  const SearchFilterItem({
    super.key,
    required this.label,
    this.icon,
    required this.isActive,
    required this.onClick,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onClick,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isActive == true
                ? Theme.of(context).primaryColor
                : Color(0xFF535353),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isActive == true
                  ? Theme.of(context).primaryColor.withAlpha(38)
                  : Color(0xFF535353).withAlpha(38),
              spreadRadius: 0,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            icon != null
                ? Icon(
                    icon,
                    size: 16,
                    color: isActive == true
                        ? Theme.of(context).primaryColor
                        : Color(0xff2f2f2f),
                  )
                : const SizedBox.shrink(),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontFamily: "Figtree",
                fontWeight: FontWeight.w500,
                color: isActive == true
                    ? Theme.of(context).primaryColor
                    : Color(0xFF535353),
                fontSize: 12,
              ),
            ),
            icon == null ? const SizedBox(width: 8) : const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
