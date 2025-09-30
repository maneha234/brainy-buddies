import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class UserVideoPage extends StatefulWidget {
  @override
  _UserVideoPageState createState() => _UserVideoPageState();
}

class _UserVideoPageState extends State<UserVideoPage> {
  final DatabaseReference _database =
  FirebaseDatabase.instance.ref('video_links');
  List<Map<String, dynamic>> _videos = [];

  @override
  void initState() {
    super.initState();
    _fetchVideos();
  }

  void _fetchVideos() {
    _database.onValue.listen((event) {
      final data = event.snapshot.value;
      final List<Map<String, dynamic>> loadedVideos = [];

      if (data != null && data is Map<dynamic, dynamic>) {
        data.forEach((key, value) {
          loadedVideos.add({
            'title': value['title'],
            'url': value['url'],
            'image': value['image'],
          });
        });
      }

      setState(() {
        _videos = loadedVideos;
      });
    });
  }

  void _openPlayer(String videoUrl) {
    final videoId = YoutubePlayer.convertUrlToId(videoUrl);
    if (videoId != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VideoPlayerScreen(videoId: videoId),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:  Text(
          'POEMS',
          style: TextStyle(color: Colors.white, fontSize: 27),
        ),
        backgroundColor: Colors.purple.shade200,
        centerTitle: true,
      ),
      body: _videos.isEmpty
          ? Center(child: Text('Loading Wait.....'))
          : GridView.builder(
        padding: EdgeInsets.all(12),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, // 2 per row
          childAspectRatio: 0.75,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: _videos.length,
        itemBuilder: (context, index) {
          final video = _videos[index];
          Uint8List imageBytes = base64Decode(video['image']);
          return GestureDetector(
            onTap: () => _openPlayer(video['url']),
            child: Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 6,
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                      child: Image.memory(
                        imageBytes,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                        vertical: 8, horizontal: 8),
                    color: Colors.purple.shade50,
                    child: Text(
                      video['title'],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.purple.shade900,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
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

class VideoPlayerScreen extends StatefulWidget {
  final String videoId;

  const VideoPlayerScreen({required this.videoId});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.videoId,
      flags: YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        forceHD: true,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayerBuilder(
      player: YoutubePlayer(
        controller: _controller,
        showVideoProgressIndicator: true,
      ),
      builder: (context, player) {
        var isLandscape =
            MediaQuery.of(context).orientation == Orientation.landscape;

        return Scaffold(
          appBar: isLandscape
              ? null // ✅ Hide AppBar in landscape for fullscreen
              : AppBar(
            title: Text("Poem Video"),
            backgroundColor: Colors.purple.shade200,
          ),
          body: Center(
            child: isLandscape
                ? player // ✅ Fullscreen in landscape
                : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9, // ✅ Keeps video ratio
                  child: player,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
