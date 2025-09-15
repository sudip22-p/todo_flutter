import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app/cubit/todo_cubit.dart';
import 'package:todo_app/models/todo.dart';
import 'package:todo_app/screens/history.dart';
import 'package:todo_app/screens/home_page.dart';
import 'package:todo_app/screens/splash_screen.dart';
import 'package:todo_app/screens/update_todo.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(TodoAdapter());
  await Hive.openBox<Todo>('todos');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TodoCubit(),
      child: MaterialApp(
        title: 'Task Tracker',
        theme: ThemeData(
          primaryColor: Color(0xff1890ff),
          shadowColor: Color(0xfff5f9fa),
        ),
        initialRoute: "/",
        routes: {
          "/": (context) => const SplashScreen(),
          "/home": (context) => const HomePage(),
          "/update": (context) => const UpdateTask(),
          "/history": (context) => const History(),
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
