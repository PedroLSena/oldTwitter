import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:oldtwitter/features/replies/presentation/providers/replies_provider.dart';
import 'package:oldtwitter/core/app_theme.dart';
import 'package:timeago/timeago.dart' as timeago;

class ReplyCard extends StatelessWidget {
  final Map<String, dynamic> reply;
  final int tweetId;

  const ReplyCard({
    super.key,
    required this.reply,
    required this.tweetId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: 4.0,
      ),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.light 
            ? OldTwitterTheme.white 
            : const Color(0xFF192734),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.brightness == Brightness.light 
              ? const Color(0xFFE1E8ED) 
              : const Color(0xFF38444D),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            spreadRadius: 0,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: OldTwitterTheme.primaryBlue,
                  child: Text(
                    reply['user_login'][0].toUpperCase(),
                    style: const TextStyle(
                      color: OldTwitterTheme.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '@${reply['user_login']}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.brightness == Brightness.light 
                              ? OldTwitterTheme.darkGray 
                              : OldTwitterTheme.white,
                        ),
                      ),
                      Text(
                        timeago.format(
                          DateTime.parse(reply['created_at']),
                          locale: 'pt_BR',
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: OldTwitterTheme.mediumGray,
                        ),
                      ),
                    ],
                  ),
                ),
                if (reply['can_delete'] == true)
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert,
                      color: OldTwitterTheme.mediumGray,
                    ),
                    onSelected: (value) async {
                      if (value == 'delete') {
                        final shouldDelete = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Excluir resposta'),
                            content: const Text(
                              'Tem certeza que deseja excluir esta resposta? Esta ação não pode ser desfeita.'
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(false),
                                child: const Text('CANCELAR'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(true),
                                style: TextButton.styleFrom(
                                  foregroundColor: OldTwitterTheme.red,
                                ),
                                child: const Text('EXCLUIR'),
                              ),
                            ],
                          ),
                        ) ?? false;

                        if (shouldDelete) {
                          try {
                            await context.read<RepliesProvider>().deleteReply(
                              tweetId,
                              reply['id'],
                            );
                            
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Resposta excluída com sucesso'),
                                  backgroundColor: OldTwitterTheme.green,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Erro ao excluir resposta: ${e.toString()}'),
                                  backgroundColor: OldTwitterTheme.red,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              );
                            }
                          }
                        }
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: OldTwitterTheme.red),
                            SizedBox(width: 8),
                            Text(
                              'Excluir',
                              style: TextStyle(color: OldTwitterTheme.red),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              reply['message'],
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.brightness == Brightness.light 
                    ? OldTwitterTheme.darkGray 
                    : OldTwitterTheme.white,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}



