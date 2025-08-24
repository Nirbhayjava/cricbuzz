import 'package:cricbuzz/liveMatches.dart';
import 'package:cricbuzz/recentMatches.dart';
import 'package:cricbuzz/upcomingMatches.dart';
import 'package:flutter/material.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Cricbuzz Dashboard'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildCard(
              title: 'Upcoming Matches',
              imagePath: 'assets/live.jpg',
              onTap: () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const UpcomingMatches()));
              },
            ),
            _buildCard(
              title: 'Recent Matches',
              imagePath: 'assets/live.jpg',
              onTap: () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const RecentMatches()));
              },
            ),
            _buildCard(
              title: 'Live Matches',
              imagePath: 'assets/live.jpg',
              onTap: () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const LiveMatches()));
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(
      {required String title,
      required String imagePath,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: EdgeInsets.all(16.0),
        elevation: 4.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16.0)),
              child: Image.asset(
                imagePath,
                fit: BoxFit.fitWidth,
                alignment: Alignment.center,
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: Dashboard(),
  ));
}
