import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

Future<void> openQuickQuizForTopic(
  BuildContext context, {
  required String topic,
}) {
  final encoded = Uri.encodeComponent(topic.trim());
  return context.push('/quiz/create?topic=$encoded');
}
