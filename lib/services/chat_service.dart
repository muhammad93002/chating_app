import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import '../models/message_model.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'file_utils.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final AudioRecorder _audioRecorder = AudioRecorder();

  // Send message
  Future<void> sendMessage(String receiverId, String message) async {
    final String currentUserId = _auth.currentUser!.uid;
    final Timestamp timestamp = Timestamp.now();

    MessageModel newMessage = MessageModel(
      senderId: currentUserId,
      receiverId: receiverId,
      message: message,
      type: MessageType.text,
      timestamp: timestamp,
    );

    List<String> ids = [currentUserId, receiverId];
    ids.sort();
    String chatRoomId = ids.join("_");

    await _firestore
        .collection('chat_rooms')
        .doc(chatRoomId)
        .collection('messages')
        .add(newMessage.toMap());
  }

  // Send voice message
  Future<void> sendVoiceMessage(String receiverId, String path) async {
    final String currentUserId = _auth.currentUser!.uid;
    final Timestamp timestamp = Timestamp.now();
    String fileName = 'v_${DateTime.now().millisecondsSinceEpoch}.m4a';
    Uint8List audioBytes;

    if (kIsWeb) {
      final response = await http.get(Uri.parse(path));
      audioBytes = response.bodyBytes;
    } else {
      audioBytes = await readFileAsBytes(path);
    }

    TaskSnapshot snapshot = await _storage.ref('chat_audio/$fileName').putData(
      audioBytes,
      SettableMetadata(contentType: 'audio/m4a'),
    );
    String audioUrl = await snapshot.ref.getDownloadURL();

    MessageModel newMessage = MessageModel(
      senderId: currentUserId,
      receiverId: receiverId,
      message: '[Voice Message]',
      type: MessageType.voice,
      timestamp: timestamp,
      audioUrl: audioUrl,
    );

    List<String> ids = [currentUserId, receiverId];
    ids.sort();
    String chatRoomId = ids.join("_");

    await _firestore
        .collection('chat_rooms')
        .doc(chatRoomId)
        .collection('messages')
        .add(newMessage.toMap());
  }

  // Stream messages
  Stream<QuerySnapshot> getMessages(String receiverId) {
    final String currentUserId = _auth.currentUser!.uid;
    List<String> ids = [currentUserId, receiverId];
    ids.sort();
    String chatRoomId = ids.join("_");

    return _firestore
        .collection('chat_rooms')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // Start recording
  Future<void> startRecording() async {
    if (await _audioRecorder.hasPermission()) {
      if (kIsWeb) {
        await _audioRecorder.start(const RecordConfig(), path: '');
      } else {
        final dir = await getApplicationDocumentsDirectory();
        String filePath = '${dir.path}/${DateTime.now().millisecondsSinceEpoch}.m4a';
        await _audioRecorder.start(const RecordConfig(), path: filePath);
      }
    }
  }

  // Stop recording and return path
  Future<String?> stopRecording() async {
    return await _audioRecorder.stop();
  }
}
