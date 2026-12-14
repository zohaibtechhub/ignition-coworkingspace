import 'package:flutter/material.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class StaffAccountTileWidget extends StatelessWidget {
  const StaffAccountTileWidget({
    super.key,
    required this.staff,
    required this.roleLabel,
    required this.branchLabel,
    required this.onMenuSelected,
  });

  final Map<String, dynamic> staff;
  final String roleLabel;
  final String branchLabel;
  final void Function(String action) onMenuSelected;

  @override
  Widget build(BuildContext context) {
    final name = '${staff['name'] ?? ''}'.trim();
    final email = '${staff['email'] ?? ''}'.trim();
    final disabled = staff['disabled'] == true;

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
                    TextWidget(
                      title: '$roleLabel · $branchLabel',
                      textAlign: TextAlign.start,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      textColor: AppColors.textSecondary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: disabled
                            ? AppColors.warning.withValues(alpha: 0.16)
                            : AppColors.success.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: TextWidget(
                        title: disabled ? 'Disabled' : 'Active',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        textColor: disabled
                            ? AppColors.warning
                            : AppColors.success,
                      ),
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
                    value: 'status',
                    child: Text(disabled ? 'Enable' : 'Disable'),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Remove',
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
