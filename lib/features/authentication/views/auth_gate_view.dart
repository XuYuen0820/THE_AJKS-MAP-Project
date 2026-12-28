// Path: lib/features/authentication/views/auth_gate_view.dart
import 'package:flutter/material.dart';
import '../../../app/dependencies.dart';
import '../../dashboard/views/dashboard_view.dart';
import '../../dashboard/views/admin_dashboard_view.dart';
import '../../dashboard/views/invigilator_dashboard_view.dart';
import '../../dashboard/views/lead_invigilator_dashboard_view.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'login_view.dart';

class AuthGateView extends StatefulWidget {
  final AuthViewModel viewModel;

  const AuthGateView({super.key, required this.viewModel});

  @override
  State<AuthGateView> createState() => _AuthGateViewState();
}

class _AuthGateViewState extends State<AuthGateView> {
  @override
  Widget build(BuildContext context) {
    // Ref: 08_mvvm.md > ListenableBuilder | https://docs.flutter.dev/learn/pathway/tutorial/listenable-builder.md
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        if (widget.viewModel.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = widget.viewModel.currentUser;
        if (user == null) {
          return LoginView(viewModel: dependency());
        }

        return DashboardView(user: user, viewModel: dependency());
      },
    );
  }
}
