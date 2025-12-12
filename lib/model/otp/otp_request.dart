class OtpRequest {
  String? phonenumber;
  String? password;
  String? device;
  String? fcmtoken;

  OtpRequest({this.phonenumber, this.password, this.device, this.fcmtoken});

  OtpRequest.fromJson(Map<String, dynamic> json) {
    phonenumber = json['phonenumber'];
    password = json['password'];
    device = json['device'];
    fcmtoken = json['fcmtoken'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['phonenumber'] = phonenumber;
    data['password'] = password;
    data['device'] = device;
    data['fcmtoken'] = fcmtoken;
    return data;
  }
}
