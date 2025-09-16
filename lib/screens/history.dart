import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:todo_app/common/routes/asset_routes.dart';
import 'package:todo_app/cubit/todo_cubit.dart';
import 'package:todo_app/models/todo.dart';
import 'package:intl/intl.dart';

class History extends StatefulWidget {
  const History({super.key});

  @override
  State<History> createState() => _HistoryState();
}

class _HistoryState extends State<History> {
  int filter = 0; // 0: All, 1: Completed, 2: Pending
  String _getHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final d = DateTime(date.year, date.month, date.day);

    if (d == today) return "Today";
    if (d == yesterday) return "Yesterday";
    // Format: 14 Sep 2025
    return DateFormat('d MMM yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).shadowColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          "Task History",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: Color(0xff2f2f2f),
            letterSpacing: 1.2,
          ),
        ),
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
          final sortedTodos = [...todos]
            ..sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
          // Group todos by date header
          final Map<String, List<Todo>> grouped = {};
          for (final todo in sortedTodos) {
            if (filter == 1 && !todo.isCompleted) continue;
            if (filter == 2 && todo.isCompleted) continue;
            final header = _getHeader(todo.lastUpdated);
            //checks if the map already has a list for this header. If not, it creates a new empty list. &  adds the current todo to the list for that header.
            grouped.putIfAbsent(header, () => []).add(todo);
          }
          //we can't iterate map so converting them to list.
          final headers = grouped.keys.toList();
          return ListView.builder(
            itemCount: headers.length,
            itemBuilder: (context, index) {
              final header = headers[index];
              final tasks = grouped[header]!;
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
                            label: "Uncompleted",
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
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 8,
                    ),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        header,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ),
                  ),
                  ...List.generate(tasks.length, (i) {
                    final todo = tasks[i];
                    final isLast =
                        (index == headers.length && i == tasks.length);
                    final bottomMargin = isLast ? 80.0 : 4.0;
                    if (filter == 0 ||
                        (filter == 1 && todo.isCompleted) ||
                        (filter == 2 && !todo.isCompleted)) {
                      return TaskItem(bottomMargin: bottomMargin, todo: todo);
                    } else {
                      return const SizedBox.shrink();
                    }
                  }),
                ],
              );
            },
          );
        },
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
