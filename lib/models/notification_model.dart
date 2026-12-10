import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

//i will have to app this packages later
class notification_model extends Equatable{
  //define the variables needed for the order

  //user defined data
  final String message;
  final DateTime time;
  final bool status;


  const notification_model({required this.message,required this.time, required this.status});

  notification_model copyWith({
    String? message,
    DateTime? time,
    bool? status,

  }){
    return notification_model(
      message:message??this.message,
      time:time??this.time,
      status:status??this.status,

    ) ;
  }
  Map<String,dynamic> toMap() {
    return {
      'message': message,
      'time': time,
      'status': status,

    };
  }
  factory notification_model.fromSnapshot(DocumentSnapshot snap){

    return notification_model(message:snap['message'],time: snap['time'].toDate(), status: snap['status']);
  }

  factory notification_model.fromJson(Map<String, dynamic> snap) {
    return notification_model(message:snap['message'],time: snap['time'].toDate(), status: snap['status']);

  }
  String  toJson()=>json.encode(toMap());

  @override
  bool get stringify=>true;
  @override
  List<Object?> get props {
    return[
      message,
      time,
      status,

    ];
  }



}
