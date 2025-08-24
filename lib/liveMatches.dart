import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'matchInfoWindow.dart';

class LiveMatches extends StatefulWidget {
  const LiveMatches({Key? key}) : super(key: key);

  @override
  State<LiveMatches> createState() => _LiveMatchesState();
}

class _LiveMatchesState extends State<LiveMatches>
    with TickerProviderStateMixin {
  late TabController _tabController;
  Map<String, List<Widget>> matchCards = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 0, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
    loadMatches();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> loadMatches() async {
    String uri = "https://cricbuzz-cricket.p.rapidapi.com/matches/v1/live";

    final response = await http.get(Uri.parse(uri), headers: {
      'X-RapidAPI-Key': '34129dd02fmshabacb3c8430a5b1p1bcec6jsn3d2ce0f0b5b6',
      'X-RapidAPI-Host': 'cricbuzz-cricket.p.rapidapi.com'
    });

    if (response.statusCode == 200) {
      final jsonAns = jsonDecode(response.body);
      final List<dynamic> typeMatches = jsonAns["typeMatches"];
     
      if(typeMatches.isNotEmpty)
      {
     for (int i = 0; i < typeMatches.length; i++) 
      {
        List<dynamic> seriesMatches = typeMatches[i]["seriesMatches"];

        List<Widget> cards = [];
        for (var seriesMatch in seriesMatches) {
          if (seriesMatch.containsKey("seriesAdWrapper")) {
            var seriesAdWrapper = seriesMatch["seriesAdWrapper"];

            if (seriesAdWrapper.containsKey("matches")) {
              var matches = seriesAdWrapper["matches"];

              for (var match in matches) {
                var matchInfo = match["matchInfo"];
               cards.add(GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MatchInfoWindow(
                          matchId: matchInfo['matchId'], // Pass match ID
                        ),
                      ),
                    );
                  },
                  child: buildMatchCard(matchInfo),
                ));
              }
            }
          }
        }

        String tabType = typeMatches[i]["matchType"];
        matchCards[tabType] = cards.isNotEmpty ? cards : [Text('No matches found')];
      }
      }
else
{
   print("Nothing");
}
      _tabController = TabController(length: matchCards.length, vsync: this);
      setState(() {});
    }
    else
    {
      print("no");
    }
  }

 
  Widget buildMatchCard(Map<String, dynamic>? matchInfo) {
    if (matchInfo == null) {
      return SizedBox.shrink(); // Return an empty widget if matchInfo is null
    }

    return Card(
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              matchInfo['seriesName'] ?? 'Series Name Not Available',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 8),
            Text(
              matchInfo['matchDesc'] ?? 'Match Description Not Available',
              style: TextStyle(fontSize: 14),
            ),
            SizedBox(height: 8),
            Text(
              matchInfo['status'] ?? 'Status Not Available',
              style: TextStyle(fontSize: 14),
            ),
            SizedBox(height: 8),
            Text(
              'Team 1: ${matchInfo['team1']?['teamName'] ?? 'Team Name Not Available'}',
              style: TextStyle(fontSize: 14),
            ),
            Text(
              'Team 2: ${matchInfo['team2']?['teamName'] ?? 'Team Name Not Available'}',
              style: TextStyle(fontSize: 14),
            ),
            SizedBox(height: 8),
            Text(
              'Venue: ${matchInfo['venueInfo']?['ground'] ?? 'Venue Not Available'}, ${matchInfo['venueInfo']?['city'] ?? 'City Not Available'}',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: Text('Live Matches'),
          bottom: matchCards.isNotEmpty
              ? TabBar(
                  controller: _tabController,
                  tabs: matchCards.keys
                      .map((category) => Tab(text: category))
                      .toList(),
                )
              : null,
        ),
        body: matchCards.isNotEmpty
            ? TabBarView(
                controller: _tabController,
                children: matchCards.keys
                    .map((category) => _buildTabContent(category))
                    .toList(),
              )
            : Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _buildTabContent(String tabType) {
    if (matchCards.containsKey(tabType)) {
      return ListView(children: matchCards[tabType]!);
    } else {
      return Center(child: Text('No matches found'));
    }
  }
}

