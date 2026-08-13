import 'package:flutter/material.dart';
import 'package:damarota_new/features/reels/model/reels_model.dart';

class TrendsTabPageContent extends StatefulWidget {
  final List<Reel> reels;

  const TrendsTabPageContent({super.key, required this.reels});

  @override
  State<TrendsTabPageContent> createState() => _TrendsTabPageContentState();
}

class _TrendsTabPageContentState extends State<TrendsTabPageContent> {


  @override
  Widget build(BuildContext context) {
    return Center();
  }
}