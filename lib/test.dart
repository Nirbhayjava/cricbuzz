import 'package:cricbuzz/leagues.dart';
import 'package:cricbuzz/officialdashboard.dart';
import 'package:cricbuzz/recentMatches.dart';
import 'package:cricbuzz/teamrankings.dart';
import 'package:cricbuzz/upcomingMatches.dart';
import 'package:flutter/material.dart';

class MyNavigationBar extends StatefulWidget {
  const MyNavigationBar({super.key});
  @override
  _MyNavigationBarState createState() => _MyNavigationBarState();
}

class _MyNavigationBarState extends State<MyNavigationBar> {
  int _selectedIndex = 0;
  static List<Widget> _widgetOptions = <Widget>[
    VideoPlayerScreen(),
    UpcomingMatches(),
    RecentMatches(),
    RankingScreen()
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text(
            'All Bout Cricket',
            style: TextStyle(
                fontFamily: "Times New Roman",
                fontSize: 30.0,
                wordSpacing: 3,
                fontWeight: FontWeight.bold,
                color: Colors.white),
          ),
          backgroundColor: Color.fromRGBO(132, 157, 196, 2)),
          drawer: Drawer(
            child: ListView(
              children: [ 
                Container(
                height: 300,
                width: MediaQuery.of(context).size.width * 1.0,
                decoration: BoxDecoration(
                  color: Colors.grey,
               
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ListTile(
                      leading: CircleAvatar(
                        backgroundImage: AssetImage("assets/player.jpg"),
                      ),
                      title: Text(
                        "Premium Content",
                        style: TextStyle(color: Colors.white, fontSize: 20),
                      ),
                      subtitle: Text(
                        "Made by Samreen & Bhawna",
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  ],
                ),
              ),
                ListTile(
              title: Text('Leagues'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => LeagueScreen()),
                );
              },
            ),],
            ),
          ),
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: "Home",
                backgroundColor: Color.fromARGB(255, 169, 133, 209)),
            BottomNavigationBarItem(
                icon: Icon(Icons.sports_cricket),
                label: "Upcoming",
                backgroundColor: Color.fromARGB(255, 224, 107, 107)),
            BottomNavigationBarItem(
              icon: Icon(Icons.recent_actors),
              label: "Recent",
              backgroundColor: Color.fromARGB(255, 145, 207, 173),
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.numbers),
              label: "Team Ranking",
              backgroundColor: Color.fromARGB(255, 206, 172, 148),
            ),
          ],
          type: BottomNavigationBarType.shifting,
          currentIndex: _selectedIndex,
          selectedItemColor: Colors.black,
          iconSize: 20,
          onTap: _onItemTapped,
          elevation: 5),
    );
  }
}
