import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:razorpay_web/razorpay_web.dart';

import 'fail.dart';
import 'success.dart';

class League {
  final int id;
  final String name;
  final String code;
  final String imagePath;

  League({
    required this.id,
    required this.name,
    required this.code,
    required this.imagePath,
  });
}

class LeagueScreen extends StatefulWidget {
  @override
  _LeagueScreenState createState() => _LeagueScreenState();
}

class _LeagueScreenState extends State<LeagueScreen> {
  late Razorpay _razorpay;

  int total = 5000;

  @override
  void initState() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    super.initState();
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => Success()));
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => Fail()));
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    // Handle external wallet response if needed
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Leagues"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('leagues').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          final List<League> leagues = snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return League(
              id: data['id'],
              name: data['name'],
              code: data['code'],
              imagePath: data['image_path'],
            );
          }).toList();

          final screenWidth = MediaQuery.of(context).size.width;
          int crossAxisCount = screenWidth > 600 ? 4 : 2;

          return GridView.builder(
            padding: EdgeInsets.all(8),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: leagues.length,
            itemBuilder: (context, index) {
              return LeagueCard(league: leagues[index], razorpay: _razorpay, total: total);
            },
          );
        },
      ),
    );
  }
}

class LeagueCard extends StatelessWidget {
  final League league;
  final Razorpay razorpay;
  final int total;

  const LeagueCard({required this.league, required this.razorpay, required this.total});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        openPaymentPortal(context); // Open Razorpay checkout
      },
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
                child: Image.network(
                  league.imagePath,
                  fit: BoxFit.fill,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.star,
                    color: Colors.orange,
                    size: 24,
                  ),
                  Text(
                    league.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    league.code,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void openPaymentPortal(BuildContext context) {
    var options = {
      'key': 'rzp_test_abHik7bpW2XS0D',
      'amount': "${total * 100}",
      'name': 'John',
      'description': 'Payment',
      'external': {'wallets': ['paytm']}
    };

    try {
      razorpay.open(options);
    } catch (e) {
      debugPrint(e.toString());
    }
  }
}
