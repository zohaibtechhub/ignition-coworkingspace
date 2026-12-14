import 'package:flutter/material.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class StaffUserTileWidget extends StatelessWidget {
  const StaffUserTileWidget({
    super.key,
    required this.user,
    required this.branchLabel,
    required this.onMenuSelected,
  });

  final Map<String, dynamic> user;
  final String branchLabel;
  final void Function(String action) onMenuSelected;

  @override
  Widget build(BuildContext context) {
    final name = '${user['name'] ?? ''}'.trim();
    final email = '${user['email'] ?? ''}'.trim();
    final blocked = user['blocked'] == true;

    return Padding(
      padding: EdgeInsets.only(bottom: AppSize.h1),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.line),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(AppSize.w4, 12, 8, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextWidget(
                      title: name.isEmpty ? '—' : name,
                      textAlign: TextAlign.start,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      textColor: AppColors.ink,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    TextWidget(
                      title: email.isEmpty ? '—' : email,
                      textAlign: TextAlign.start,
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      textColor: AppColors.textSecondary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextWidget(
                            title: branchLabel,
                            textAlign: TextAlign.start,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            textColor: AppColors.textSecondary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: blocked
                                ? AppColors.error.withValues(alpha: 0.12)
                                : AppColors.success.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: TextWidget(
                            title: blocked ? 'Blocked' : 'Active',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            textColor: blocked
                                ? AppColors.error
                                : AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Actions',
                onSelected: onMenuSelected,
                icon: const Icon(Icons.more_vert_rounded, color: AppColors.ink),
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  const PopupMenuItem(
                    value: 'password',
                    child: Text('Change password'),
                  ),
                  PopupMenuItem(
                    value: 'block',
                    child: Text(blocked ? 'Unblock' : 'Block'),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Delete',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
