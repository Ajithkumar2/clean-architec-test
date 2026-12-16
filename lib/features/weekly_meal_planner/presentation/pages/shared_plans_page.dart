import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../locator.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../domain/entities/meal_plan.dart';
import '../../domain/entities/plan_invite.dart';
import '../bloc/shared_plans_bloc.dart';
import '../bloc/shared_plans_event.dart';
import '../bloc/shared_plans_state.dart';
import '../bloc/week_menu_bloc.dart';
import '../bloc/week_menu_event.dart';

@RoutePage()
class SharedPlansPage extends StatelessWidget {
  const SharedPlansPage({super.key});

  Future<void> _showCreatePlanDialog(BuildContext context) async {
    final bloc = context.read<SharedPlansBloc>();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _SingleTextFieldDialog(
        title: 'Create Shared Plan',
        labelText: 'Plan Name',
        hintText: 'e.g. Family Meal Plan',
        confirmLabel: 'Create',
        emptyError: 'Plan name cannot be empty',
      ),
    );
    if (name != null && context.mounted) {
      bloc.add(CreateSharedPlanRequested(name));
    }
  }

  Future<void> _showInviteDialog(BuildContext context, MealPlan plan) async {
    final bloc = context.read<SharedPlansBloc>();
    final email = await showDialog<String>(
      context: context,
      builder: (_) => _SingleTextFieldDialog(
        title: 'Invite to "${plan.name}"',
        labelText: 'Member Email',
        hintText: 'partner@example.com',
        confirmLabel: 'Send Invite',
        emptyError: 'Email cannot be empty',
        keyboardType: TextInputType.emailAddress,
      ),
    );
    if (email != null && context.mounted) {
      bloc.add(InviteMemberRequested(plan: plan, toEmail: email));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.read<AuthBloc>().state;
    final currentUid = authState is Authenticated ? authState.user.uid : '';

    return BlocProvider<SharedPlansBloc>(
      create: (_) =>
          locator<SharedPlansBloc>()..add(const SharedPlansStarted()),
      child: Builder(
        builder: (context) {
          return BlocConsumer<SharedPlansBloc, SharedPlansState>(
            listenWhen: (previous, current) =>
                previous.actionCounter != current.actionCounter,
            listener: (context, state) {
              if (state.successMessage != null) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(state.successMessage!),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
              } else if (state.errorMessage != null) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(state.errorMessage!),
                      backgroundColor: theme.colorScheme.error,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
              }

              if (state.shouldReloadPlanner) {
                final weekStart =
                    context.read<WeekMenuBloc>().state.currentWeekStart;
                context
                    .read<WeekMenuBloc>()
                    .add(LoadWeekMenuEvent(weekStart: weekStart));
              }
            },
            builder: (context, state) {
              return Scaffold(
                appBar: AppBar(
                  title: const Text('Shared Meal Plans'),
                  elevation: 0,
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.add_rounded),
                      tooltip: 'Create Shared Plan',
                      onPressed: state.isSubmitting
                          ? null
                          : () => _showCreatePlanDialog(context),
                    ),
                  ],
                ),
                body: state.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          if (state.pendingInvites.isNotEmpty) ...[
                            Text(
                              'Pending Invites',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...state.pendingInvites.map(
                              (invite) => _InviteCard(
                                invite: invite,
                                isSubmitting: state.isSubmitting,
                                onAccept: () => context
                                    .read<SharedPlansBloc>()
                                    .add(AcceptInviteRequested(invite)),
                                onDecline: () => context
                                    .read<SharedPlansBloc>()
                                    .add(DeclineInviteRequested(invite)),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          Text(
                            'Your Plans',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Card(
                            elevation: state.activePlanId == null ? 2 : 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: state.activePlanId == null
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.outlineVariant
                                        .withValues(alpha: 0.5),
                                width: state.activePlanId == null ? 1.5 : 1,
                              ),
                            ),
                            child: ListTile(
                              leading: const Icon(Icons.person_rounded),
                              title: const Text('Personal Plan'),
                              subtitle: const Text('Private to your account'),
                              trailing: state.activePlanId == null
                                  ? Chip(
                                      label: const Text('Active'),
                                      backgroundColor:
                                          theme.colorScheme.primaryContainer,
                                    )
                                  : TextButton(
                                      onPressed: state.isSubmitting
                                          ? null
                                          : () => context
                                              .read<SharedPlansBloc>()
                                              .add(
                                                const SwitchActivePlanRequested(
                                                  null,
                                                ),
                                              ),
                                      child: const Text('Use'),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (state.sharedPlans.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 24),
                              child: Center(
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.group_outlined,
                                      size: 44,
                                      color: theme.colorScheme.onSurfaceVariant
                                          .withValues(alpha: 0.5),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'No shared plans yet',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Create a shared plan and invite family or friends by email.',
                                      textAlign: TextAlign.center,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    FilledButton.tonalIcon(
                                      icon: const Icon(Icons.add_rounded),
                                      label: const Text('Create Shared Plan'),
                                      onPressed: state.isSubmitting
                                          ? null
                                          : () =>
                                              _showCreatePlanDialog(context),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            ...state.sharedPlans.map((plan) {
                              final isActive = state.activePlanId == plan.id;
                              final isOwner = plan.ownerUid == currentUid;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Card(
                                  elevation: isActive ? 2 : 1,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    side: BorderSide(
                                      color: isActive
                                          ? theme.colorScheme.primary
                                          : theme.colorScheme.outlineVariant
                                              .withValues(alpha: 0.5),
                                      width: isActive ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(Icons.group_rounded),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                plan.name,
                                                style: theme
                                                    .textTheme.titleMedium
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            if (isActive)
                                              Chip(
                                                label: const Text('Active'),
                                                backgroundColor: theme
                                                    .colorScheme
                                                    .primaryContainer,
                                              )
                                            else
                                              TextButton(
                                                onPressed: state.isSubmitting
                                                    ? null
                                                    : () => context
                                                        .read<SharedPlansBloc>()
                                                        .add(
                                                          SwitchActivePlanRequested(
                                                            plan.id,
                                                          ),
                                                        ),
                                                child: const Text('Use'),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          children: plan.members.map((member) {
                                            final label =
                                                (member.displayName
                                                            ?.trim()
                                                            .isNotEmpty ??
                                                        false)
                                                    ? member.displayName!
                                                    : (member.email.isNotEmpty
                                                        ? member.email
                                                        : member.uid);
                                            return Chip(
                                              label: Text(label),
                                              visualDensity:
                                                  VisualDensity.compact,
                                              materialTapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                            );
                                          }).toList(),
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            TextButton.icon(
                                              icon: const Icon(
                                                Icons.person_add_alt_1_rounded,
                                                size: 18,
                                              ),
                                              label: const Text('Invite'),
                                              onPressed: state.isSubmitting
                                                  ? null
                                                  : () => _showInviteDialog(
                                                        context,
                                                        plan,
                                                      ),
                                            ),
                                            const SizedBox(width: 8),
                                            TextButton.icon(
                                              icon: Icon(
                                                isOwner
                                                    ? Icons
                                                        .delete_outline_rounded
                                                    : Icons.exit_to_app_rounded,
                                                size: 18,
                                                color: theme.colorScheme.error,
                                              ),
                                              label: Text(
                                                isOwner ? 'Delete' : 'Leave',
                                                style: TextStyle(
                                                  color:
                                                      theme.colorScheme.error,
                                                ),
                                              ),
                                              onPressed: state.isSubmitting
                                                  ? null
                                                  : () => context
                                                      .read<SharedPlansBloc>()
                                                      .add(
                                                        LeaveSharedPlanRequested(
                                                          plan,
                                                        ),
                                                      ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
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

class _InviteCard extends StatelessWidget {
  final PlanInvite invite;
  final bool isSubmitting;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _InviteCard({
    required this.invite,
    required this.isSubmitting,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    final sender =
        (invite.fromDisplayName?.trim().isNotEmpty ?? false)
            ? invite.fromDisplayName!
            : invite.fromEmail;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              invite.planName,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text('Invited by $sender'),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: isSubmitting ? null : onDecline,
                  child: const Text('Decline'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: isSubmitting ? null : onAccept,
                  child: const Text('Accept'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SingleTextFieldDialog extends StatefulWidget {
  final String title;
  final String labelText;
  final String hintText;
  final String confirmLabel;
  final String emptyError;
  final TextInputType keyboardType;

  const _SingleTextFieldDialog({
    required this.title,
    required this.labelText,
    required this.hintText,
    required this.confirmLabel,
    required this.emptyError,
    this.keyboardType = TextInputType.text,
  });

  @override
  State<_SingleTextFieldDialog> createState() => _SingleTextFieldDialogState();
}

class _SingleTextFieldDialogState extends State<_SingleTextFieldDialog> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: widget.keyboardType,
          decoration: InputDecoration(
            labelText: widget.labelText,
            hintText: widget.hintText,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            isDense: true,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return widget.emptyError;
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
