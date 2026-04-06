import 'package:cloud_firestore/cloud_firestore.dart';

enum MessageType { text, voice }

class MessageModel {
  final String senderId;
  final String receiverId;
  final String message;
  final MessageType type;
  final Timestamp timestamp;
  final String? audioUrl; // if type is voice

  MessageModel({
    required this.senderId,
    required this.receiverId,
    required this.message,
    required this.type,
    required this.timestamp,
    this.audioUrl,
  });

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      message: map['message'] ?? '',
      type: map['type'] == 'voice' ? MessageType.voice : MessageType.text,
      timestamp: map['timestamp'] ?? Timestamp.now(),
      audioUrl: map['audioUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'receiverId': receiverId,
      'message': message,
      'type': type.name,
      'timestamp': timestamp,
      'audioUrl': audioUrl,
    };
  }
}
