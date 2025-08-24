import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cricbuzz/test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class Login extends StatefulWidget {
  const Login({Key? key}) : super(key: key);

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  TextEditingController loginEmailController = TextEditingController();
  TextEditingController loginPasswordController = TextEditingController();
  TextEditingController registerNameController = TextEditingController();
  TextEditingController registerEmailController = TextEditingController();
  TextEditingController registerPasswordController = TextEditingController();

  GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();
  GlobalKey<FormState> registerFormKey = GlobalKey<FormState>();

  bool _isLoginForm = true; // To toggle between login and registration

   Future<void> signin() async{

    try{
   UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(email: loginEmailController.text, password: loginPasswordController.text);

       if(userCredential.user!.uid.isNotEmpty)
       {
         Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => MyNavigationBar()));
       }

       else
       {
          Fluttertoast.showToast(
          msg:
              "Error occured",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM_LEFT,
          timeInSecForIosWeb: 4,
          backgroundColor: Colors.green,
          textColor: Colors.white,
          fontSize: 16.0);
       }
    }
    catch(ex)
    {
Fluttertoast.showToast(
          msg:
              "$ex",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM_LEFT,
          timeInSecForIosWeb: 4,
          backgroundColor: Colors.red,
          textColor: Colors.white,
          fontSize: 16.0);
    }


   }

   Future<void> signUp() async {
    UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: registerEmailController.text, password: registerPasswordController.text);

    if(userCredential.user!.uid.isNotEmpty)
    {
      final response = await FirebaseFirestore.instance.collection("users").add({
        "name" : registerNameController.text,
        "email" : registerEmailController.text,
        "password" : registerPasswordController.text,
        "uid" : userCredential.user!.uid,
      });

      Fluttertoast.showToast(
          msg:
              "Register Success",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM_LEFT,
          timeInSecForIosWeb: 4,
          backgroundColor: Colors.green,
          textColor: Colors.white,
          fontSize: 16.0);
    }
    else
    {
       Fluttertoast.showToast(
          msg:
              "Register Failed",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM_LEFT,
          timeInSecForIosWeb: 4,
          backgroundColor: Colors.green,
          textColor: Colors.white,
          fontSize: 16.0);
    }
   }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.blueAccent,
          title: Text("Welcome"),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                height: 300,
                width: MediaQuery.of(context).size.width * 1.0,
                decoration: BoxDecoration(
                  color: Colors.grey,
                  image: DecorationImage(
                    image: AssetImage("assets/live.jpg"),
                    opacity: 0.2,
                    fit: BoxFit.fill,
                  ),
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
                        "Welcome To All Bout Cricket",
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
              _isLoginForm ? buildLoginForm() : buildRegisterForm(),
              TextButton(
                onPressed: () {
                  setState(() {
                    _isLoginForm = !_isLoginForm;
                  });
                },
                child: Text(_isLoginForm ? 'Register' : 'Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildLoginForm() {
    return Form(
      key: loginFormKey,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(20),
            child: TextFormField(
              decoration: InputDecoration(
                hintText: "Enter Email",
                labelText: "Enter Email",
              ),
              controller: loginEmailController,
              validator: (value) {
                if (value!.isEmpty) {
                  return "Field is mandatory";
                }
                return null;
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20),
            child: TextFormField(
              decoration: InputDecoration(
                hintText: "Enter Password",
                labelText: "Enter Password",
              ),
              controller: loginPasswordController,
              obscureText: true,
              validator: (value) {
                if (value!.isEmpty) {
                  return "Field is mandatory";
                }
                return null;
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20),
            child: ElevatedButton.icon(
              onPressed: () {
                if (loginFormKey.currentState!.validate()) {
                  signin();
                }
              },
              icon: Icon(Icons.send),
              label: Text("Login"),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildRegisterForm() {
    return Form(
      key: registerFormKey,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(20),
            child: TextFormField(
              decoration: InputDecoration(
                hintText: "Enter Name",
                labelText: "Enter Name",
              ),
              controller: registerNameController,
              validator: (value) {
                if (value!.isEmpty) {
                  return "Field is mandatory";
                }
                return null;
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20),
            child: TextFormField(
              decoration: InputDecoration(
                hintText: "Enter Email",
                labelText: "Enter Email",
              ),
              controller: registerEmailController,
              validator: (value) {
                if (value!.isEmpty) {
                  return "Field is mandatory";
                }
                return null;
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20),
            child: TextFormField(
              decoration: InputDecoration(
                hintText: "Enter Password",
                labelText: "Enter Password",
              ),
              controller: registerPasswordController,
              obscureText: true,
              validator: (value) {
                if (value!.isEmpty) {
                  return "Field is mandatory";
                }
                return null;
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20),
            child: ElevatedButton.icon(
              onPressed: () {
                if (registerFormKey.currentState!.validate()) {
                 signUp();
                }
              },
              icon: Icon(Icons.send),
              label: Text("Register"),
            ),
          ),
        ],
      ),
    );
  }
}
