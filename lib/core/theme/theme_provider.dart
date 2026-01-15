import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Just the StateProvider to toggle between Dark and Light
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);