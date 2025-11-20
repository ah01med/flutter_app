import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:belajarhub/screens/learner/learner_chat_screen.dart';
import 'package:belajarhub/utils/constants.dart';
import 'package:belajarhub/utils/theme.dart';

class LearnerChatListScreen extends StatelessWidget {
  const LearnerChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Messages"),
        backgroundColor: gradientStart,
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [gradientStart, gradientMiddle, gradientEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection(colChats)
              .where("users", arrayContains: currentUserId)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final docs = snapshot.data!.docs;

            if (docs.isEmpty) {
              return const Center(
                child: Text(
                  "No conversations yet.",
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }

            // 🔥 Remove duplicate chats by user pair
            final Map<String, QueryDocumentSnapshot> uniqueChats = {};

            for (var doc in docs) {
              final users = List<String>.from(doc["users"]);
              users.sort();
              final key = "${users[0]}_${users[1]}";

              if (!uniqueChats.containsKey(key)) {
                uniqueChats[key] = doc;
              }
            }

            final chats = uniqueChats.values.toList();

            return ListView.builder(
              itemCount: chats.length,
              itemBuilder: (context, index) {
                final chat = chats[index];
                final users = List<String>.from(chat["users"]);

                final otherUserId =
                users.firstWhere((u) => u != currentUserId);

                return FutureBuilder<DocumentSnapshot>(
                  future: FirebaseFirestore.instance
                      .collection(colUsers)
                      .doc(otherUserId)
                      .get(),
                  builder: (context, userSnap) {
                    if (!userSnap.hasData) {
                      return const ListTile(
                        title: Text("Loading...",
                            style: TextStyle(color: Colors.white)),
                      );
                    }

                    final data =
                    userSnap.data!.data() as Map<String, dynamic>?;

                    final name = data?["displayName"] ?? "Unknown User";

                    return FutureBuilder<QuerySnapshot>(
                      future: chat.reference
                          .collection("messages")
                          .orderBy("timestamp", descending: true)
                          .limit(1)
                          .get(),
                      builder: (context, msgSnap) {
                        String lastMsg = "Start chatting...";
                        String time = "";

                        if (msgSnap.hasData &&
                            msgSnap.data!.docs.isNotEmpty) {
                          final msg = msgSnap.data!.docs.first;
                          lastMsg = msg["text"] ?? "";

                          final ts = msg["timestamp"];
                          if (ts is Timestamp) {
                            final dt = ts.toDate();
                            time =
                            "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
                          }
                        }

                        return Container(
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: Colors.white24),
                            ),
                          ),
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Colors.white24,
                              child: Icon(Icons.person,
                                  color: Colors.white, size: 26),
                            ),
                            title: Text(
                              name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              lastMsg,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white70),
                            ),
                            trailing: Text(
                              time,
                              style: const TextStyle(color: Colors.white54),
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => LearnerChatScreen(
                                    otherUserId: otherUserId,
                                    otherUserName: name,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
