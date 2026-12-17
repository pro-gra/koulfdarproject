import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';

/// Frontend demo mode: no Firebase project is initialized or contacted.
void main(){WidgetsFlutterBinding.ensureInitialized();runApp(const ProviderScope(child:KoulfdarApp()));}
