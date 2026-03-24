// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, prefer_const_constructors_in_immutables
import 'package:flappy_bird/Layouts/Widgets/widget_bird.dart';
import 'package:flappy_bird/Resources/strings.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../Global/constant.dart';
import '../../Global/functions.dart';
import '../../Services/update_service.dart';
import '../Widgets/widget_gradient _button.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({Key? key}) : super(key: key);
  @override
  State<StartScreen> createState() => _StartScreenState();
}
class _StartScreenState extends State<StartScreen> {

  final myBox = Hive.box('user');

  @override
  void initState() {
    // Todo : initialize the database  <---
    init();
    super.initState();
    // Check for updates after a short delay
    Future.delayed(Duration(seconds: 2), () {
      if (mounted) {
        UpdateService.autoCheckForUpdates(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery
        .of(context)
        .size;
    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: background(Str.image),
        child: Column(
          children: [
            // Flappy bird text
            Container(
              margin: EdgeInsets.only(top: size.height * 0.25),
                child: myText("FlappyBird", Colors.white,70)),
            Bird(yAxis, birdWidth, birdHeight),
            _buttons(),
            AboutUs(size: size,),
            BuyTheGame(size: size,)
          ],
        ),
      ),
    );
  }
}

// three buttons
Column _buttons(){
  return Column(
    children: [
      Button(buttonType: "text",height: 60,width: 278,icon: Icon(Icons.play_arrow_rounded,size: 60,color: Colors.green,),page: Str.gamePage,),
      Button(buttonType: "icon",height: 60,width: 110,icon: Icon(Icons.settings,size: 40,color: Colors.grey.shade900,),page: Str.settings,),
    ],
  );
}

class AboutUs extends StatelessWidget {
  final Size size;
  AboutUs({required this.size,Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return  Container(
      margin: EdgeInsets.only(top: size.height * 0.15),
      child: GestureDetector(onTap: (){
        showDialog(context: context, builder: (context) {
          return dialog(context);
        },);
      },child: myText("About Us",Colors.white,20)),
    );
  }
}

class BuyTheGame extends StatelessWidget {
  final Size size;
  BuyTheGame({required this.size,Key? key}) : super(key: key);

  Future<void> _launchInstagram() async {
    final Uri url = Uri.parse('https://www.instagram.com/memes41236/?utm_source=qr&r=nametag');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 15),
      child: GestureDetector(
        onTap: () {
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                title: Text(
                  "Buy the Game",
                  style: TextStyle(fontFamily: "Magic4", fontSize: 24, color: Colors.black),
                  textAlign: TextAlign.center,
                ),
                content: Text(
                  "Message me if you are interested to buy the game or wanna make some apps",
                  style: TextStyle(fontSize: 16, color: Colors.black87),
                  textAlign: TextAlign.center,
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text("Cancel", style: TextStyle(color: Colors.grey)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _launchInstagram();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                    ),
                    child: Text("Open Instagram", style: TextStyle(color: Colors.white)),
                  ),
                ],
              );
            },
          );
        },
        child: myText("Buy the Game", Colors.white, 20),
      ),
    );
  }
}
