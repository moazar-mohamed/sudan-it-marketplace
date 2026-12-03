import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/l10n_extension.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';

/// Blocking in conversations: `chat_blocks/{customerId}_{companyId}`, and
/// `{customerId}_{technicianId}` for a technician. The security rules refuse
/// messages while one stands, in every conversation of the two; a company's
/// block does not close the conversation of an order or service request that
/// is still open.
class ChatBlock {
  const ChatBlock({this.byCustomer = false, this.byCompany = false});

  final bool byCustomer;
  final bool byCompany;
}

/// The two sides. Exactly one of [companyId] and [technicianId] is set.
typedef ChatBlockPair = ({
  String customerId,
  String companyId,
  String technicianId,
});

enum ChatBlockState { none, mine, theirs }

/// Why the viewer cannot write: they blocked the other side, the other side
/// closed it, or nothing. [workOpen]: this conversation's order or request is
/// not over.
ChatBlockState chatBlockState(
  ChatBlock? block, {
  required bool isCustomer,
  required bool workOpen,
}) {
  if (block == null) return ChatBlockState.none;
  final byCompany = block.byCompany && !workOpen;
  final mine = isCustomer ? block.byCustomer : byCompany;
  final theirs = isCustomer ? byCompany : block.byCustomer;
  if (mine) return ChatBlockState.mine;
  return theirs ? ChatBlockState.theirs : ChatBlockState.none;
}

class ChatBlockStore {
  DocumentReference<Map<String, dynamic>> _doc(ChatBlockPair pair) =>
      FirebaseFirestore.instance
          .collection('chat_blocks')
          .doc('${pair.customerId}_${pair.companyId}${pair.technicianId}');

  Stream<ChatBlock> watch(ChatBlockPair pair) =>
      _doc(pair).snapshots().map((snapshot) {
        final data = snapshot.data();
        return ChatBlock(
          byCustomer: data?['byCustomer'] == true,
          byCompany: data?['byCompany'] == true,
        );
      });

  Future<void> save(ChatBlockPair pair, ChatBlock block) => _doc(pair).set({
    'customerId': pair.customerId,
    'companyId': pair.companyId,
    'technicianId': pair.technicianId,
    'byCustomer': block.byCustomer,
    'byCompany': block.byCompany,
    'updatedAt': FieldValue.serverTimestamp(),
  });
}

final chatBlockStoreProvider = Provider<ChatBlockStore>(
  (ref) => ChatBlockStore(),
);

final chatBlockProvider = StreamProvider.autoDispose
    .family<ChatBlock, ChatBlockPair>((ref, pair) async* {
      if (pair.customerId.isEmpty ||
          (pair.companyId.isEmpty && pair.technicianId.isEmpty)) {
        return;
      }
      try {
        yield* ref.watch(chatBlockStoreProvider).watch(pair);
      } catch (_) {
        // Unreadable: the conversation stays as it is; the rules decide.
      }
    });

/// Blocks or unblocks as the customer or the company, after asking.
Future<void> toggleChatBlock(
  BuildContext context,
  WidgetRef ref, {
  required ChatBlockPair pair,
  required ChatBlock block,
  required bool isCustomer,
  required String name,
  bool workOpen = false,
}) async {
  final l10n = context.l10n;
  final blocking = isCustomer ? !block.byCustomer : !block.byCompany;
  if (blocking) {
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.chatBlockConfirm(name)),
        content: Text(
          [
            isCustomer ? l10n.chatBlockExplain : l10n.chatBlockExplainCompany,
            if (isCustomer && workOpen) l10n.chatBlockOrderGoesOn,
          ].join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l10n.chatDraftCancel),
          ),
          TextButton(
            key: const ValueKey('chat-block-confirm'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(
              l10n.chatBlock,
              style: TextStyle(color: context.colors.errorText),
            ),
          ),
        ],
      ),
    );
    if (sure != true || !context.mounted) return;
  }
  try {
    await ref
        .read(chatBlockStoreProvider)
        .save(
          pair,
          ChatBlock(
            byCustomer: isCustomer ? blocking : block.byCustomer,
            byCompany: isCustomer ? block.byCompany : blocking,
          ),
        );
    if (context.mounted) {
      showAppSnackBar(
        context,
        blocking ? l10n.chatBlocked : l10n.chatUnblocked,
        tone: AppTone.success,
      );
    }
  } catch (_) {
    if (context.mounted) {
      showAppSnackBar(context, l10n.chatBlockFailed, tone: AppTone.error);
    }
  }
}

/// The «⋮» menu of a conversation: blocks the other side, or undoes it.
class ChatBlockMenu extends ConsumerWidget {
  const ChatBlockMenu({
    super.key,
    required this.pair,
    required this.isCustomer,
    required this.name,
    required this.workOpen,
  });

  final ChatBlockPair pair;
  final bool isCustomer;
  final String name;
  final bool workOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final block = ref.watch(chatBlockProvider(pair)).asData?.value;
    if (block == null) return const SizedBox.shrink();
    final mine = isCustomer ? block.byCustomer : block.byCompany;
    // A company's block does not close an open order's conversation, so it is
    // offered there only once that is over.
    if (!isCustomer && !mine && workOpen) return const SizedBox.shrink();
    return PopupMenuButton<bool>(
      key: const ValueKey('chat-block-menu'),
      tooltip: context.l10n.chatOptions,
      onSelected: (_) => toggleChatBlock(
        context,
        ref,
        pair: pair,
        block: block,
        isCustomer: isCustomer,
        name: name,
        workOpen: workOpen,
      ),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: true,
          child: Row(
            children: [
              Icon(
                mine ? Icons.lock_open_outlined : Icons.block,
                size: 20,
                color: mine ? null : context.colors.errorText,
              ),
              const SizedBox(width: 12),
              Text(mine ? context.l10n.chatUnblock : context.l10n.chatBlock),
            ],
          ),
        ),
      ],
    );
  }
}

/// Takes the composer's place in a conversation that is closed by a block.
class ChatBlockedBar extends ConsumerWidget {
  const ChatBlockedBar({
    super.key,
    required this.state,
    required this.pair,
    required this.isCustomer,
    required this.name,
  });

  final ChatBlockState state;
  final ChatBlockPair pair;
  final bool isCustomer;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final block = ref.watch(chatBlockProvider(pair)).asData?.value;
    final mine = state == ChatBlockState.mine;
    return AppBottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            mine ? context.l10n.chatBlockedByYou : context.l10n.chatCannotSend,
            key: const ValueKey('chat-blocked-text'),
            textAlign: TextAlign.center,
            style: TextStyle(color: context.colors.textSecondary),
          ),
          if (mine && block != null)
            TextButton(
              key: const ValueKey('chat-unblock'),
              onPressed: () => toggleChatBlock(
                context,
                ref,
                pair: pair,
                block: block,
                isCustomer: isCustomer,
                name: name,
              ),
              child: Text(context.l10n.chatUnblock),
            ),
        ],
      ),
    );
  }
}
