// Data definition or helper for sign.

import 'package:flutter/material.dart';

class Sign {
  const Sign(this.english, this.urdu, this.icon, {this.label});
  final String english;
  final String urdu;
  final IconData icon;
  final String? label;
}
