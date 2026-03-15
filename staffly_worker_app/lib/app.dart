import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staffly_worker_app/theme/app_theme.dart';
import 'package:staffly_worker_app/routes/app_routes.dart';
import 'package:staffly_worker_app/providers/auth_provider.dart';
import 'package:staffly_worker_app/providers/job_provider.dart';
import 'package:staffly_worker_app/providers/shift_provider.dart';
import 'package:staffly_worker_app/providers/wallet_provider.dart';
import 'package:staffly_worker_app/providers/worker_state_provider.dart';

class StafflyApp extends StatelessWidget {
  const StafflyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => JobProvider()),
        ChangeNotifierProvider(create: (_) => ShiftProvider()),
        ChangeNotifierProvider(create: (_) => WalletProvider()),
        ChangeNotifierProvider(create: (_) => WorkerStateProvider()),
      ],
      child: MaterialApp(
        title: 'Staffly Worker App',
        theme: AppTheme.lightTheme(),
        onGenerateRoute: AppRoutes.generateRoute,
        initialRoute: AppRoutes.splash,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
