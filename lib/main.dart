import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
void main() async{ 
   runApp(MaterialApp(
    home: homepage(),
   ));
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  }
 /* class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sign Up and Login through Firebase',
      debugShowCheckedModeBanner: false,
      home: homepage(),
    );
  }
}*/
class homepage extends StatelessWidget{
  @override
  Widget build(BuildContext context){
   return Scaffold(
    appBar: AppBar(title: Row(children: [
    Icon(Icons.home),
    SizedBox(width: 5,),
    Text('Home'),
    ]
    )
    ),
    body: Column(mainAxisAlignment: MainAxisAlignment.center,
      children: [
              Text('Welcome to my App',
                style: TextStyle(
                  fontSize: 30,
                ),
              ),
           SizedBox(height: 5,),
      Row(mainAxisAlignment: MainAxisAlignment.center,
      children: [
      TextButton(
        child: Text('Registor', 
        style: TextStyle(
          fontSize: 20,
        ),
        ),
        onPressed: (){Navigator.push(context, MaterialPageRoute(builder: (_)=> RegistrationForm()));}
        ),
       // SizedBox(width: 10,),
        Text('or',
         style: TextStyle(
          fontSize: 20,
        ),
        ),
      // SizedBox(width: 10,),
        TextButton(onPressed: (){Navigator.push(context, MaterialPageRoute(builder: (_)=> LoginForm()));

        }, child: Text('Login',
         style: TextStyle(
          fontSize: 20,
        ),
        )
        )
      ],    
      )
      ],
    ),
   );
  }
}
class RegistrationForm extends StatefulWidget {

  @override
_RegistrationFormState createState()=> _RegistrationFormState();
}

class _RegistrationFormState extends State<RegistrationForm>{
  final _formkey= GlobalKey<FormState>();
  TextEditingController passwordcontroller=TextEditingController();
  TextEditingController confirmpasswordcontroller=TextEditingController();
  String name='', email='', password='';
  String number='';
  bool ischeck=true;

 Future<void> registerwithFirebase() async{
  try{
    final UserCredential=await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('User Registered Successfully!'))
    );
    print("User UID: ${UserCredential.user!.uid}");
    Navigator.pop(context);
  }
  on FirebaseAuthException catch(e){
    String errormsg='Registration Failed!';
    if(e.code=='email-already-in-use'){
      errormsg='Email already in use';
    }
    if(e.code=='invalid-email'){
      errormsg='Invalid Email format';
    }
    if(e.code=='weak-password'){
      errormsg='Password too weak';
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(errormsg))
    );
  }
 }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: Text('User Registration',),),
        body: Padding(padding: EdgeInsets.all(20),
        child: Form(key: _formkey,
        child: ListView(
          children: [
            //Name
            TextFormField(
              
              decoration: InputDecoration( label: Text('Name'), icon: Icon(Icons.person)),
              validator: (value){
                if(value==null|| value.trim().isEmpty){
                  return 'Please Enter your name';
                }
                return null;
              },
              onSaved: (value)=> name=value!,
            ), 
            SizedBox(height: 16,),
            //Email
            TextFormField(
              decoration: InputDecoration( label: Text('Email'), icon: Icon(Icons.email)),
              validator: (value){
                if(value==null|| !value.contains('@')){
                  return 'Please Enter your email';
                }
                return null;
              },
              onSaved: (value)=> email=value!,
            ),
            SizedBox(height: 16,),
            //Mobile Number
            TextFormField(
             decoration: InputDecoration( label: Text('Mobile Number'), icon: Icon(Icons.phone)),
              validator: (value){
                if(value==null|| value.length!=10){
                  return 'Please Enter a valid mobile number';
                }
                return null;
              },
              onSaved: (value)=> number=value!,
            ),
            SizedBox(height: 16,),
            //Password
            TextFormField( controller: passwordcontroller,
              obscureText: ischeck,
             decoration: InputDecoration( label: Text('Password'), icon: Icon(Icons.password_sharp), suffixIcon: IconButton(onPressed: (){setState((){ischeck=!ischeck;});}, icon: Icon(ischeck? Icons.visibility_off: Icons.visibility))),
              validator: (value){
                if(value==null|| value.length<6){
                  return 'Pasword should contain atleast 6 characters';
                }
                return null;
              },
              onSaved: (value)=> password=value!,
            ),
            SizedBox(height: 16,),
            //Confirm Password
            TextFormField( controller: confirmpasswordcontroller,
              obscureText: ischeck,
                decoration: InputDecoration( label: Text('Confirm Password'), icon: Icon(Icons.password_sharp),suffixIcon: IconButton(onPressed: (){setState(() {
                  ischeck=!ischeck;
                });}, icon: Icon(ischeck? Icons.visibility_off: Icons.visibility))),
              validator: (value){
                if(value==null|| value!=passwordcontroller.text){
                  return 'Password do not match';
                }
                return null;
              },
              onSaved: (value)=> password=value!,
            ),
            SizedBox(height: 16,),
            Row(mainAxisAlignment: MainAxisAlignment.center,
               children: [ 
              ElevatedButton(
                onPressed: () async {
                _formkey.currentState!.reset();
                passwordcontroller.clear();
                confirmpasswordcontroller.clear();
                }, 
                child: Text('Reset')
                ),
              SizedBox(width: 10,),
            ElevatedButton(onPressed: () async {
                if(_formkey.currentState!.validate()){
                  _formkey.currentState!.save();
                   print('Name: $name \nEmail: $email \nMobile Number: $number \nPassword: $password');
            } 
             await registerwithFirebase();
            }, child: Text('Register'),)
            ]
            )
          ],
        ),
        ),
        )
        );
  }
}
class LoginForm extends StatefulWidget{
  @override
 _LoginFormState createState() => _LoginFormState();
}
class _LoginFormState extends State<LoginForm>{
  final _formkey= GlobalKey<FormState>();
  String email='', password='';
  bool isloading = false, showpassword = false;

Future <void>LoginUser() async{
 try{
  setState(() {
    isloading=true;
  });
  await FirebaseAuth.instance.signInWithEmailAndPassword(
    email: email.trim(),
     password: password.trim(),
     );
     ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Login Successful!'))
     );
     Navigator.pushReplacement(context,
      MaterialPageRoute(builder: (_)=> Dashboard()));
 }
 on FirebaseAuthException catch(e){
  String msg='Login Failed!';
  if(e.code=='user-not-found')
  {
    msg='No user found for this email.';
  }
  else if(e.code=='wrong-password'){
    msg='Incorrect Password';
  }
   ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(msg)),
   );
 }
}

  @override
 Widget build(BuildContext context) {
    return  Scaffold(
      appBar: AppBar(title: Row(
        children: [
          Icon(Icons.login),
          Text('Login'),
        ],
      ),
       ),
     body: SingleChildScrollView(
     child: Padding(padding: EdgeInsets.all(20),
      child: Form(key: _formkey,
       child: Column(
        children: [
          TextFormField(
            decoration: InputDecoration(labelText: 'Email', icon: Icon(Icons.email)),
            validator: (val){
             if(val==null|| !val.contains('@')){
              return 'Enter valid Email';
             }
              return null;
            },
            onSaved: (val)=> email=val!,
          ),
          SizedBox(height: 16,),
          TextFormField(
            obscureText: !showpassword,
            decoration: InputDecoration(labelText: 'Password', icon: Icon(Icons.password),
            suffix: IconButton(
              icon: Icon(showpassword? Icons.visibility: Icons.visibility_off),
              onPressed: (){setState(() {
                showpassword=!showpassword;
              }
              );
              },
              ), 
            ),
            validator: (val){
              if(val==null|| val.length<6){
                return 'Password must contain 6+ characters';
                }
                return null;
            },
            onSaved: (val)=>password=val!,
          ),
          SizedBox(height: 16,),
          ElevatedButton(onPressed:
            isloading? null
            :() async{
              if(_formkey.currentState!.validate()){
                _formkey.currentState!.save();
                await LoginUser();
              }
            },
           child: Text('Login')
           ),
        ],
       )
       )
     )
     ),
    );
  }
}
class Dashboard extends StatelessWidget{
  @override
  Widget build(BuildContext context) {
    return Scaffold(
     appBar: AppBar(title: Row(
       children: [
        Icon(Icons.dashboard),
         Text('Dashboard'),
       ],
     ),
     ),
     body: Container(
      child: Text('Welcome to my Dashboard!'),
     ),
    );
  }
}

