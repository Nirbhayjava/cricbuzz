import 'dart:async';

import 'package:cricbuzz/apikey.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:video_player/video_player.dart';

class MatchInfoWindow extends StatefulWidget {
  final int matchId; // Receive match ID
  MatchInfoWindow({Key? key, required this.matchId}) : super(key: key);

  @override
  _MatchInfoWindowState createState() => _MatchInfoWindowState();
}

class _MatchInfoWindowState extends State<MatchInfoWindow> {
  late Future<Map<String, dynamic>> _matchDataFuture;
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

    late ScrollController _scrollController;
  late Timer _timer;
    int _currentIndex = 0;
  @override
  void initState() {
    super.initState();
      _scrollController = ScrollController();
    _startAutoScroll();
    _matchDataFuture = _fetchMatchData(widget.matchId);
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

  Future<Map<String, dynamic>> _fetchMatchData(int matchId) async {
    // Fetch match data based on match ID from your API
    String apiUrl =
        "https://cricbuzz-cricket.p.rapidapi.com/mcenter/v1/$matchId"; // Example API URL
    final response = await http.get(Uri.parse(apiUrl), headers: {
      'X-RapidAPI-Key': ApiKey.apikey,
      'X-RapidAPI-Host': 'cricbuzz-cricket.p.rapidapi.com'
    });
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load match data');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Match Details'),
        backgroundColor: Colors.blue,
      ),
      body: FutureBuilder(
        future: _matchDataFuture,
        builder: (context, AsyncSnapshot<Map<String, dynamic>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          } else {
            final matchData = snapshot.data!;
            final matchInfo = matchData['matchInfo'];
            final venueInfo = matchData['venueInfo'];
            final team1 = matchInfo['team1'];
            final team2 = matchInfo['team2'];

            final matchStartTime = DateTime.fromMillisecondsSinceEpoch(
                matchInfo['matchStartTimestamp']);
            final now = DateTime.now();
            final diff = matchStartTime.difference(now);
            final days = diff.inDays;
            final hours = diff.inHours.remainder(24);
            final minutes = diff.inMinutes.remainder(60);
            final seconds = diff.inSeconds.remainder(60);
            final timeRemaining = '$days days $hours:$minutes:$seconds';

            return SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                   _buildHorizontalTabBar(),
                  SizedBox(height: 24),
                  CountdownTimerWidget(matchStartTime: matchStartTime),
                 Container(
  width: double.infinity,
  child: Card(
    elevation: 4,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Match ID: ${matchInfo['matchId']}',
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          Text(
            'Series: ${matchInfo['series']['name']}',
            style: TextStyle(fontSize: 16),
          ),
          Text(
            'Match Description: ${matchInfo['matchDescription']}',
            style: TextStyle(fontSize: 16),
          ),
          Text(
            'Match Type: ${matchInfo['matchType']}',
            style: TextStyle(fontSize: 16),
          ),
          Text(
            'Match Format: ${matchInfo['matchFormat']}',
            style: TextStyle(fontSize: 16),
          ),
          Text(
            'Status: ${matchInfo['status']}',
            style: TextStyle(fontSize: 16),
          ),
          SizedBox(height: 16),
          Text(
            'Venue: ${venueInfo['ground']}, ${venueInfo['city']}, ${venueInfo['country']}',
            style: TextStyle(fontSize: 16),
          ),
          Text(
            'Established: ${venueInfo['established']}',
            style: TextStyle(fontSize: 16),
          ),
          Text(
            'Floodlights: ${venueInfo['floodlights'] ? 'Yes' : 'No'}',
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    ),
  ),
),

                  SizedBox(height: 24),
                  _buildTeamCard(team1),
                  SizedBox(height: 24),
                  _buildTeamCard(team2),
                  SizedBox(height: 24),
                ],
              ),
            );
          }
        },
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


  Widget _buildTeamCard(Map<String, dynamic> team) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.green, Colors.blue],
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Team (${team['name']}):',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(
                    team['playerDetails'].length,
                    (index) {
                      final player = team['playerDetails'][index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: _buildPlayerCard(player),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

Widget _buildPlayerCard(Map<String, dynamic> player) {
  return SizedBox(
    height: 160, // Set a fixed height for all cards
    child: SizedBox(
      width: 120,
      child: Card(
        elevation: 2,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person, color: Colors.blue),
              SizedBox(height: 8),
              Text(
                '${player['name']}',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 4),
              Text(
                '${player['role']}',
                style: TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

}

class CountdownTimerWidget extends StatelessWidget {
  final DateTime matchStartTime;

  CountdownTimerWidget({required this.matchStartTime});

  @override
  Widget build(BuildContext context) {
    Duration remainingTime = matchStartTime.difference(DateTime.now());
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Match Starts In:",
            style: TextStyle(
                fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
          ),
          SizedBox(height: 10),
          CountdownTimer(
            duration: remainingTime,
            textStyle: TextStyle(fontSize: 20, color: Colors.red),
          ),
        ],
      ),
    );
  }
}

class CountdownTimer extends StatefulWidget {
  final Duration duration;
  final TextStyle textStyle;

  CountdownTimer({required this.duration, required this.textStyle});

  @override
  _CountdownTimerState createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<CountdownTimer> {
  late Duration _remainingTime;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _remainingTime = widget.duration;
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_remainingTime.inSeconds > 0) {
        setState(() {
          _remainingTime = _remainingTime - Duration(seconds: 1);
        });
      } else {
        _timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      '${_remainingTime.inDays}d ${_remainingTime.inHours.remainder(24)}h ${_remainingTime.inMinutes.remainder(60)}m ${_remainingTime.inSeconds.remainder(60)}s',
      style: widget.textStyle,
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
