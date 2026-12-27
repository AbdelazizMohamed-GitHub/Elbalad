import 'package:elbalad_app/core/services/moderation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class BlockedFilter extends StatefulWidget {
  const BlockedFilter({
    super.key,
    required this.builder,
    this.includeBlockedBy = true,
  });

  /// true للقوايم: يرجع اللي حاظرني. false لزرار البروفايل: اللي أنا حاظرهم.
  final bool includeBlockedBy;

  final Widget Function(Set<String> blocked) builder;

  @override
  State<BlockedFilter> createState() => _BlockedFilterState();
}

class _BlockedFilterState extends State<BlockedFilter> {
  // الـ stream بيتعمل مرة واحدة، مش مع كل build.
  late final Stream<Set<String>> _stream =
      FirebaseAuth.instance.currentUser == null
      ? Stream.value(<String>{})
      : ModerationRepo().blockedIds();

  late final Stream<Set<String>> _byStream =
      FirebaseAuth.instance.currentUser == null || !widget.includeBlockedBy
      ? Stream.value(<String>{})
      : ModerationRepo().blockedByIds();

  @override
  Widget build(BuildContext context) => StreamBuilder<Set<String>>(
    stream: _stream,
    builder: (_, mine) => StreamBuilder<Set<String>>(
      stream: _byStream,
      builder: (_, theirs) => widget.builder(
        (widget.includeBlockedBy ? theirs.data : mine.data) ?? const {},
      ),
    ),
  );
}
