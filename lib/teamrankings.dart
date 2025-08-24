import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'apikey.dart';

class RankingScreen extends StatefulWidget {
  @override
  _RankingScreenState createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen> {
  List<dynamic> rankings = [];

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    String uri =
        "https://cricbuzz-cricket.p.rapidapi.com/stats/v1/rankings/teams?formatType=test";

    final response = await http.get(Uri.parse(uri), headers: {
      'X-RapidAPI-Key': ApiKey.apikey,
      'X-RapidAPI-Host': 'cricbuzz-cricket.p.rapidapi.com'
    });
    if (response.statusCode == 200) {
      final body = response.body;
      if (body != null && body.isNotEmpty) {
        setState(() {
          final decodedData = json.decode(body);
          if (decodedData != null &&
              decodedData['rank'] != null &&
              decodedData['rank'] is List) {
            rankings = decodedData['rank'];
          } else {
            throw Exception('Rankings data is invalid');
          }
        });
      } else {
        throw Exception('Response body is null or empty');
      }
    } else {
      throw Exception('Failed to load rankings: ${response.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('ICC Cricket Rankings'),
      ),
      body: rankings.isEmpty
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: DataTable(
                columnSpacing: 10,
                columns: [
                  DataColumn(label: Text('Rank')),
                  DataColumn(label: Text('Name')),
                  DataColumn(label: Text('Rating')),
                  DataColumn(label: Text('Points')),
                  DataColumn(label: Text('Last Updated On')),
                ],
                rows: rankings.map((rank) {
                  return DataRow(cells: [
                    DataCell(Text(rank['rank']?.toString() ?? '')),
                    DataCell(Text(rank['name'] ?? '')),
                    DataCell(Text(rank['rating']?.toString() ?? '')),
                    DataCell(Text(rank['points']?.toString() ?? '')),
                    DataCell(Text(rank['lastUpdatedOn'] ?? '')),
                  ]);
                }).toList(),
              ),
            ),
    );
  }
}
