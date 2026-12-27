import 'package:elbalad_app/core/app/theme/app_style.dart';
import 'package:elbalad_app/core/services/moderation.dart';
import 'package:elbalad_app/features/home/presention/widget/custom_back_button.dart';
import 'package:flutter/material.dart';

class BlockedUsersScreen extends StatelessWidget {
  const BlockedUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = ModerationRepo();
    return Scaffold(
      appBar: AppBar(
        title: const Text('المحظورين'),
        leading: CustomBackButton(),
      ),
      body: StreamBuilder(
        stream: repo.blockedUsers(),
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text('حصل خطأ، حاول تاني'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data!.docs;
          if (docs.isEmpty) {
            return Center(
              child: Text('مفيش حد محظور', style: AppStyles.text16Bold),
            );
          }
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) => ListTile(
              title: Text(docs[i].data()['name'] as String? ?? 'مستخدم'),
              trailing: TextButton(
                onPressed: () => repo.unblock(docs[i].id),
                child: const Text('إلغاء الحظر'),
              ),
            ),
          );
        },
      ),
    );
  }
}
