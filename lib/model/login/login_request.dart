class LoginRequest {
  String? phonenumber;


  LoginRequest({this.phonenumber});

  LoginRequest.fromJson(Map<String, dynamic> json) {
    phonenumber = json['phonenumber'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['phonenumber'] = phonenumber;
    return data;
  }
}
