import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:elbalad_app/core/widget/block_filter_widget.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:star_menu/star_menu.dart';

class ModerationRepo {
  final _db = FirebaseFirestore.instance;
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  /// type: 'review' | 'image' | 'user'
  Future<void> report({
    required String type,
    required String targetId,
    required String ownerId,
    required String reason,
  }) => _db.collection('reports').add({
    'type': type,
    'targetId': targetId,
    'ownerId': ownerId,
    'reason': reason,
    'reporterId': _uid,
    'status': 'pending',
    'createdAt': FieldValue.serverTimestamp(),
  });

  CollectionReference<Map<String, dynamic>> get _blocked =>
      _db.collection('users').doc(_uid).collection('blocked');

  // نسخة عند الطرف التاني عشان هو كمان ميشوفنيش.
  DocumentReference<Map<String, dynamic>> _mirror(String userId) =>
      _db.collection('users').doc(userId).collection('blockedBy').doc(_uid);

  Future<void> block(String userId, {String? name}) =>
      (_db.batch()
            ..set(_blocked.doc(userId), {
              'name': name,
              'createdAt': FieldValue.serverTimestamp(),
            })
            ..set(_mirror(userId), {'createdAt': FieldValue.serverTimestamp()}))
          .commit();

  Future<void> unblock(String userId) =>
      (_db.batch()
            ..delete(_blocked.doc(userId))
            ..delete(_mirror(userId)))
          .commit();

  Stream<Set<String>> blockedByIds() => _db
      .collection('users')
      .doc(_uid)
      .collection('blockedBy')
      .snapshots()
      .map((s) => s.docs.map((d) => d.id).toSet());

  Stream<QuerySnapshot<Map<String, dynamic>>> blockedUsers() =>
      _blocked.snapshots();

  Stream<Set<String>> blockedIds() =>
      _blocked.snapshots().map((s) => s.docs.map((d) => d.id).toSet());
}

/// حطه جنب كل تقييم أو صورة أو بروفايل.
class ModerationMenu extends StatelessWidget {
  const ModerationMenu({
    super.key,
    required this.type,
    required this.targetId,
    required this.ownerId,
    this.onShare,
    this.ownerName,
  });

  final String type, targetId, ownerId;
  final VoidCallback? onShare;
  final String? ownerName;

  static const _reasons = [
    'محتوى مسيء',
    'محتوى غير لائق',
    'احتيال أو سبام',
    'سبب آخر',
  ];

  @override
  Widget build(BuildContext context) {
    // المشاركة للكل، والإبلاغ والحظر للمسجلين على حسابات غيرهم.
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final canModerate = uid != null && uid != ownerId;
    if (!canModerate && onShare == null) return const SizedBox.shrink();

    // star_menu بيطلع NaN لو فيه عنصر واحد بس، فنعرض المشاركة كزرار عادي.
    if (!canModerate) {
      return IconButton(
        icon: const Icon(Icons.share, color: Colors.white),
        tooltip: 'مشاركة',
        onPressed: onShare,
      );
    }

    final menu = StarMenuController();
    Widget action(IconData icon, String label, VoidCallback onTap) =>
        IconButton.filled(
          icon: Icon(icon),
          tooltip: label,
          onPressed: () {
            menu.closeMenu!();
            onTap();
          },
        );

    return BlockedFilter(
      includeBlockedBy: false,
      builder: (blocked) => StarMenu(
        controller: menu,
        params: const StarMenuParameters(
          shape: MenuShape.circle,
          // ربع دايرة لتحت ولليمين، لأن الأيقونة فوق على الشمال في العربي.
          circleShapeParams: CircleShapeParams(
            radiusX: 90,
            radiusY: 90,
            startAngle: 270,
            endAngle: 360,
          ),
          checkItemsScreenBoundaries: true,
        ),
        items: [
          if (onShare != null) action(Icons.share, 'مشاركة', onShare!),
          if (canModerate) ...[
            action(Icons.flag_outlined, 'إبلاغ', () => report(context)),
            if (blocked.contains(ownerId))
              action(Icons.lock_open, 'إلغاء الحظر', () => unblock(context))
            else
              action(Icons.block, 'حظر المستخدم', () => block(context)),
          ],
        ],
        child: IconButton(
          icon: const Icon(Icons.more_vert, color: Colors.white),
          onPressed: () {},
        ),
      ),
    );
  }

  Future<void> unblock(BuildContext context) => _run(
    ScaffoldMessenger.of(context),
    () => ModerationRepo().unblock(ownerId),
    'تم إلغاء الحظر',
  );

  Future<void> report(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final reason = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final r in _reasons)
              ListTile(title: Text(r), onTap: () => Navigator.pop(ctx, r)),
          ],
        ),
      ),
    );
    if (reason == null) return;
    await _run(
      messenger,
      () => ModerationRepo().report(
        type: type,
        targetId: targetId,
        ownerId: ownerId,
        reason: reason,
      ),
      'تم إرسال البلاغ',
    );
  }

  Future<void> block(BuildContext context) => _run(
    ScaffoldMessenger.of(context),
    () => ModerationRepo().block(ownerId, name: ownerName),
    'تم حظر المستخدم',
  );

  Future<void> _run(
    ScaffoldMessengerState messenger,
    Future<void> Function() action,
    String done,
  ) async {
    try {
      await action();
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('حصل خطأ، حاول تاني')),
      );
    }
  }
}

/// القوايم بتخفي اللي حاظرني بس، وفاضية لو المستخدم زائر.
