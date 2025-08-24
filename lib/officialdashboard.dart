import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'apikey.dart';

class Player {
  final String id;
  final String name;
  final String teamName;
  final String faceImageId;
  final String faceImageUrl;

  Player(
      {required this.id,
      required this.name,
      required this.teamName,
      required this.faceImageId,
      required this.faceImageUrl});

  // factory Player.fromJson(Map<String, dynamic> json) {
  //   return Player(
  //     id: json['id'],
  //     name: json['name'],
  //     teamName: json['teamName'],
  //     faceImageId: json['faceImageId'],
  //   );
  // }
}

class VideoPlayerScreen extends StatefulWidget {
  @override
  _VideoPlayerScreenState createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late List<String> _videoUrls = [
    'https://firebasestorage.googleapis.com/v0/b/shopping-4f249.appspot.com/o/main.mp4?alt=media&token=ff36baac-d837-476c-9654-44e7c9a1fb38',
    'https://firebasestorage.googleapis.com/v0/b/shopping-4f249.appspot.com/o/main.mp4?alt=media&token=ff36baac-d837-476c-9654-44e7c9a1fb38',
    'https://firebasestorage.googleapis.com/v0/b/shopping-4f249.appspot.com/o/main.mp4?alt=media&token=ff36baac-d837-476c-9654-44e7c9a1fb38',
    'https://firebasestorage.googleapis.com/v0/b/shopping-4f249.appspot.com/o/main.mp4?alt=media&token=ff36baac-d837-476c-9654-44e7c9a1fb38',
    'https://firebasestorage.googleapis.com/v0/b/shopping-4f249.appspot.com/o/main.mp4?alt=media&token=ff36baac-d837-476c-9654-44e7c9a1fb38',
  ];

  late List<String> _photoUrls = [
    'https://img1.hscicdn.com/image/upload/f_auto,t_ds_wide_w_1120,q_50/lsci/db/PICTURES/CMS/379800/379867.6.jpg',
    'https://imgeng.jagran.com/images/2023/apr/RCBvCSK1681736902010.jpg',
    'https://images.news18.com/ibnlive/uploads/2024/03/gt-srh-ipl-2024-2024-03-7e0668b573cfa0b68f62135cff36ac1f.jpg?impolicy=website&width=640&height=480',
    'https://images.news18.com/ibnlive/uploads/2022/09/india-women-vs-england-women-2022-live-score-2nd-odi-updates-photo-bcci-women.jpg',
    'https://images.news18.com/ibnlive/uploads/2024/03/mi-rr-ipl-2024.jpg-2024-03-f7a4a7d7a33297051268903f1c4670ee.jpg?impolicy=website&width=640&height=480',
  ];

  late List<dynamic> _newsData = [];
  late Future<List<Player>> futurePlayers;
  late ScrollController _scrollController;
  late Timer _timer;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    fetchNews();
    futurePlayers = fetchPlayers();
    _scrollController = ScrollController();
    _startAutoScroll();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _timer.cancel();
    super.dispose();
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(Duration(seconds: 2), (timer) {
      if (_currentIndex < _videoUrls.length - 1) {
        _currentIndex++;
      } else {
        _currentIndex = 0;
      }
      _scrollController.animateTo(_currentIndex * 250.0,
          duration: Duration(milliseconds: 500), curve: Curves.ease);
    });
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
    List<Player> players = [];
    
    for (var playerData in data) {
      String playerName = playerData['name'];
      String? imageUrl = await fetchPlayerImageUrl(playerName);
      print("--->${imageUrl}");
      players.add(Player(
        id: playerData['id'],
        name: playerName,
        teamName: playerData['teamName'],
        faceImageId: playerData['faceImageId'],
        faceImageUrl: imageUrl ?? '',
      ));
    }
    
    return players;
  } else {
    throw Exception('Failed to load players');
  }
}

  Future<String?> fetchPlayerImageUrl(String fullName) async {

  try {
    print(fullName);
    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('players')
        .where('fullname', isEqualTo: fullName.trim())
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      // Assuming the field containing the image URL is named 'imageUrl'
      var imageUrl = querySnapshot.docs.first.get('image_path');
           if (imageUrl != null) {
        String imageUrlString = imageUrl as String;
        print('Image URL retrieved: $imageUrlString');
        return imageUrlString;
      } else {
        print('Image URL is null');
        return null;
      }
    } else {
      print('Player not found');
      return null;
    }
  } catch (e) {
    print('Error fetching player image URL: $e');
    return null;
  }
}

  Future<void> fetchNews() async {
    String uri = "https://cricbuzz-cricket.p.rapidapi.com/news/v1/index";

    final response = await http.get(Uri.parse(uri), headers: {
      'X-RapidAPI-Key': ApiKey.apikey,
      'X-RapidAPI-Host': 'cricbuzz-cricket.p.rapidapi.com'
    });

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      setState(() {
        _newsData = jsonData['storyList'];
      });
    } else {
      throw Exception('Failed to load news');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              height: 350,
              width: MediaQuery.of(context).size.width * 1.0,
              child: Image(
                image: AssetImage("assets/live.jpg"),
                fit: BoxFit.fill,
              ),
            ),
            SizedBox(height: 30),
            Container(
              margin: EdgeInsets.symmetric(vertical: 10.0),
              padding: EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Text(
                "LATEST MATCH HIGHLIGHTS",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 30),
            _buildHorizontalTabBar(),
            SizedBox(height: 30),
            Container(
              margin: EdgeInsets.symmetric(vertical: 10.0),
              padding: EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Text(
                "TRENDING PLAYERS",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 30),
            Container(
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
            SizedBox(height: 30),
            Container(
              margin: EdgeInsets.symmetric(vertical: 10.0),
              padding: EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Text(
                "LATEST NEWS",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 30),
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: _newsData.length,
              itemBuilder: (BuildContext context, int index) {
                final item = _newsData[index];
                if (item.containsKey('story')) {
                  final story = item['story'];
                  return ListTile(
                    title: Text(
                      story['hline'],
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(story['intro']),
                    leading: Image.network(
                      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ2kZ2l2f4CkpdRRFTwQj2tyXPbW1bLANaNyyaX8L2DNOa893CqejH9C04b-0TtuEoD99A&usqp=CAU',
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                    onTap: () {
                      // Handle tap
                    },
                  );
                }
                return SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalTabBar() {
    return Container(
      height: 200,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        itemCount: _videoUrls.length,
        itemBuilder: (context, index) {
          return InkWell(
            onTap: () {
              showDialog(
                context: context,
                builder: (_) => VideoPopup(
                  videoUrl: _videoUrls[index],
                ),
              );
            },
            child: Container(
              margin: EdgeInsets.all(8),
              width: 250,
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      _photoUrls[index],
                      fit: BoxFit.cover,
                    ),
                  ),
                  Center(
                    child: Icon(
                      Icons.play_circle_fill,
                      size: 50,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class VideoPopup extends StatefulWidget {
  final String videoUrl;

  const VideoPopup({Key? key, required this.videoUrl}) : super(key: key);

  @override
  _VideoPopupState createState() => _VideoPopupState();
}

class _VideoPopupState extends State<VideoPopup> {
  late VideoPlayerController _controller;
  late Future<void> _initializeVideoPlayerFuture;
  bool _isPlaying = false;

  double? _totalWidth;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.network(widget.videoUrl)
      ..initialize().then((_) {
        setState(() {}); // Update the state once initialization is complete
      });

    _controller.addListener(() {
      setState(() {}); // Update the state when video state changes
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTapDown: (details) {
                _totalWidth = MediaQuery.of(context).size.width - 40;
                final seekPosition =
                    (_controller.value.duration!.inMilliseconds *
                            details.localPosition.dx /
                            _totalWidth!)
                        .round();
                _controller.seekTo(Duration(milliseconds: seekPosition));
              },
              child: SizedBox(
                width: MediaQuery.of(context).size.width -
                    40, // Adjust width as needed
                height: 300, // Adjust height as needed
                child: Stack(
                  children: [
                    VideoPlayer(_controller),
                    Positioned(
                      top: 5,
                      left: 5,
                      child: IconButton(
                        icon: Icon(
                          _controller.value.isPlaying
                              ? Icons.pause
                              : Icons.play_arrow,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          setState(() {
                            _isPlaying = !_isPlaying;
                            if (_isPlaying) {
                              _controller.play();
                            } else {
                              _controller.pause();
                            }
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_controller.value.isInitialized && _controller.value.isPlaying)
              Container(
                height: 10, // Adjust the height of the seek bar
                child: VideoProgressIndicator(
                  _controller,
                  allowScrubbing: true,
                  padding: EdgeInsets.symmetric(horizontal: 10),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(); // Close the dialog
          },
          child: Text('Close'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    super.dispose();
    _controller.dispose();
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
              backgroundImage: _getImageProvider(player.faceImageUrl),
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

ImageProvider _getImageProvider(String? imageUrl) {
  if (imageUrl != null && imageUrl.isNotEmpty) {
    return NetworkImage(imageUrl);
  } else {
    return AssetImage("assets/player.jpg");
  }
}
