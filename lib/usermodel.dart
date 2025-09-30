class Usermodel {
  String uid;
  String username;
  String email;
  String password;
  String confirmpassw;
  String imagepath;



  Usermodel({
    required this.uid,
    required this.username,
    required this.email,
    required this.password,
    required this.confirmpassw,
    required this.imagepath,

  });

  Map<String,dynamic> toMap(){
    return{
      'uid':uid,
      'username': username,
      'email':email,
      'password':password,
      'confirmpass': confirmpassw,
      'image': imagepath

    };
  }
  factory Usermodel.fromMap(Map<String,dynamic>map){
    return Usermodel(
        uid: map['uid']??'N/A',
        username: map['username']??'N/A',
        email: map['email']??'N/A',
        password: map['password']??'N/A',
        confirmpassw: map['confirmpass']??'N/A',
        imagepath: map['image']??'N/A');
  }
}