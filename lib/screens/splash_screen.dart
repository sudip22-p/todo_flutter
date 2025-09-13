import 'package:flutter/material.dart';
import 'package:todo_app/common/routes/asset_routes.dart';
// import 'package:todo_app/common/widgets/svg_viewer.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: Theme.of(context).primaryColor,
        child: Stack(
          children: [
            // SvgViewer.fromAsset(
            //   path: AssetIcons.checkmark,
            //   size: 200,
            //   colorFilter: ColorFilter.mode(Colors.yellow, BlendMode.srcIn),
            // ),
            Positioned(
              top: 150,
              left: 0,
              right: 0,
              child: Image.asset(
                AssetImages.checkmark,
                height: 200,
                width: 200,
              ),
            ),
            Positioned(
              top: 320,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  "TASK TRACKER",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            // SvgViewer.fromAsset(path: AssetIcons.addTodo, size: 32),
            Positioned(
              bottom: 50,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  "V 1.0.0",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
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
