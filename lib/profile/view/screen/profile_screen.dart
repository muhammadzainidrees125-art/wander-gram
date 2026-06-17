import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:wander_gram/feed/data/post_model.dart';
import 'package:wander_gram/profile/view/screen/editprofile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final fallbackUsername = currentUser?.email?.split('@')[0] ?? 'user';

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Text(
          fallbackUsername,
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
        actions: [
          IconButton(
            onPressed: () {
              FirebaseAuth.instance.signOut();
            },
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),
      body: StreamBuilder(
        stream: FirebaseDatabase.instance
            .ref('users/${currentUser?.uid}')
            .onValue,
        builder: (context, userSnapshot) {
          String name = fallbackUsername;
          String bio = '';
          String profileImageUrl = '';

          if (userSnapshot.hasData &&
              userSnapshot.data!.snapshot.value != null) {
            final userData = Map<String, dynamic>.from(
              userSnapshot.data!.snapshot.value as Map,
            );
            name = userData['name'] ?? fallbackUsername;
            bio = userData['bio'] ?? '';
            profileImageUrl = userData['profileImageUrl'] ?? '';
          }

          return StreamBuilder(
            stream: FirebaseDatabase.instance.ref('posts').onValue,
            builder: (context, postSnapshot) {
              List<PostModel> userPosts = [];

              if (postSnapshot.hasData &&
                  postSnapshot.data!.snapshot.value != null) {
                final rawData = Map<String, dynamic>.from(
                  postSnapshot.data!.snapshot.value as Map,
                );

                final allPosts = rawData.entries.map((e) {
                  return PostModel.fromJson(
                    Map<String, dynamic>.from(e.value),
                    e.key,
                  );
                }).toList();

                userPosts = allPosts
                    .where((post) => post.userId == currentUser?.uid)
                    .toList();

                userPosts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
              }

              return SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 16),

                    // Avatar
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xffF09433),
                            Color(0xffDC2743),
                            Color(0xffBC1888),
                          ],
                          begin: Alignment.bottomLeft,
                          end: Alignment.topRight,
                        ),
                        image: profileImageUrl.isNotEmpty
                            ? DecorationImage(
                                image: NetworkImage(profileImageUrl),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: profileImageUrl.isEmpty
                          ? const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 45,
                            )
                          : null,
                    ),

                    const SizedBox(height: 16),

                    // Posts + Followers row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _StatColumn(count: userPosts.length, label: 'Posts'),
                        const SizedBox(width: 40),
                        const _StatColumn(count: 0, label: 'Followers'),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Name + bio
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    if (bio.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        bio,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Edit profile button
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const EditProfileScreen(),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.grey),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                          child: const Text(
                            'Edit Profile',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                    const Divider(color: Color(0xff1A1A1A), height: 1),

                    // Posts grid
                    userPosts.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 60),
                            child: Text(
                              'Abhi koi post nahi hai',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 2,
                                  mainAxisSpacing: 2,
                                ),
                            itemCount: userPosts.length,
                            itemBuilder: (context, index) {
                              final post = userPosts[index];
                              return post.imageUrl.isNotEmpty
                                  ? Image.network(
                                      post.imageUrl,
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      color: const Color(0xff1A1A1A),
                                      child: const Icon(
                                        Icons.image,
                                        color: Colors.grey,
                                      ),
                                    );
                            },
                          ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final int count;
  final String label;

  const _StatColumn({required this.count, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$count',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}
