import 'dart:convert';
import 'package:cricbuzz/apikey.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Player {
  final String id;
  final String name;
  final String teamName;
  final String faceImageId;

  Player(
      {required this.id,
      required this.name,
      required this.teamName,
      required this.faceImageId});

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id'],
      name: json['name'],
      teamName: json['teamName'],
      faceImageId: json['faceImageId'],
    );
  }
}

class PlayerList extends StatefulWidget {
  @override
  _PlayerListState createState() => _PlayerListState();
}

class _PlayerListState extends State<PlayerList> {
  late Future<List<Player>> futurePlayers;

  @override
  void initState() {
    super.initState();
    futurePlayers = fetchPlayers();
  }

  Future<List<Player>> fetchPlayers() async {
    String uri =
        "https://cricbuzz-cricket.p.rapidapi.com/stats/v1/player/trending";

    final response = await http.get(Uri.parse(uri), headers: {
      'X-RapidAPI-Key': ApiKey.apikey,
      'X-RapidAPI-Host': 'cricbuzz-cricket.p.rapidapi.com'
    });
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body)['player'];
      return data.map((json) => Player.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load players');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Trending Players'),
      ),
      body: Container(
        height: 200, // Set a fixed height
        child: FutureBuilder<List<Player>>(
          future: futurePlayers,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else {
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  return PlayerCard(player: snapshot.data![index]);
                },
              );
            }
          },
        ),
      ),
    );
  }
}

class PlayerCard extends StatelessWidget {
  final Player player;

  const PlayerCard({required this.player});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(8.0),
      child: SizedBox(
        width: 150,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: AssetImage("assets/cric.png"),
            ),
            SizedBox(height: 8),
            Text(player.name),
            Text(player.teamName),
          ],
        ),
      ),
    );
  }
}
