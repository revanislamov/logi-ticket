import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_repository.dart';
import '../data/inbox_repository.dart';

/// Ekran açıq olduqca uyğun bildirişi oxunmuş edir.
class MarkRead extends ConsumerStatefulWidget {
  const MarkRead({required this.noticeId, required this.child, super.key});

  final String noticeId;
  final Widget child;

  @override
  ConsumerState<MarkRead> createState() => _MarkReadState();
}

class _MarkReadState extends ConsumerState<MarkRead> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(inboxProvider, (_, next) {
      final unread = (next.value ?? const []).any(
        (n) => n.id == widget.noticeId && n.unread > 0,
      );
      final uid = ref.read(currentUserProvider)?.uid;
      if (!unread || uid == null) return;
      unawaited(
        ref
            .read(inboxRepositoryProvider)
            .markRead(uid, widget.noticeId)
            // İnternet yoxdursa, növbəti açılışda oxunmuş olacaq.
            .catchError((Object _) {}),
      );
    }, fireImmediately: true);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
