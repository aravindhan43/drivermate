import 'package:flutter/material.dart';

import 'src/app.dart';
import 'src/bootstrap/app_bootstrap.dart';

Future<void> main() async {
  final bootstrap = await bootstrapApplication();
  runApp(OwnerDriverApp(bootstrap: bootstrap));
}
