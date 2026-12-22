
import 'dart:convert';

import 'package:flutter/services.dart';
import '../recognition/local_model.dart';
import '../recognition/local_scan.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/scan_history_entry.dart';
import '../models/sign.dart';

class PakSignApi {
  Sign _sign(Map<String, dynamic> data) => Sign(
    data['english_text'] as String, data['urdu_text'] as String,
    Icons.back_hand_outlined, label: data['label'] as String,
  );

  Future<List<Sign>> vocabulary() async {
    final rows = await Supabase.instance.client.from('signs').select().order('label');
    return rows.map((row) => _sign(row)).toList();
  }

  Future<List<ScanHistoryEntry>> history() async {
    final rows = await Supabase.instance.client.from('recognition_history').select().order('recognized_at', ascending: false).limit(100);
    if (rows.isEmpty) return [];
    final signs = {for (final sign in await vocabulary()) sign.label: sign};
    return [
      for (final row in rows)
        ScanHistoryEntry(
          sign: signs[row['label']] ??
            Sign(row['label'] as String, '', Icons.back_hand_outlined),
          source: row['source'] as String? ?? 'live_camera',
          time: DateTime.parse(row['recognized_at'] as String).toLocal(),
        ),
    ];
  }

  Future<Sign> demo({bool save = false}) async {
    final fixture=jsonDecode(await rootBundle.loadString('assets/model/demo.json')) as Map;
    final frames=(fixture['frames'] as List).map((r)=>(r as List).map((v)=>(v as num).toDouble()).toList()).toList();
    final data=(await LocalModel.load()).predict(frames);
    if(save) {
      await Supabase.instance.client.from('recognition_history').insert({
        'label':data['label'],'confidence':data['confidence'],'source':'recorded_demo'
      });
    }
    return _sign(data);
  }

  Future<Sign> recordAndPredict(BuildContext context) async {
    const order=String.fromEnvironment('PSL_HAND_ORDER');
    if(order!='left-right' && order!='right-left') throw Exception('Set PSL_HAND_ORDER after validating dataset conventions.');
    if(await const MethodChannel('signbright/device').invokeMethod<bool>('requestCamera')!=true) throw Exception('Camera permission denied');
    if(!context.mounted) throw Exception('Screen closed');
    final frames=await Navigator.push<List<List<double>>>(context,MaterialPageRoute(builder:(_)=>const LocalScan()));
    if(frames==null) throw Exception('Recording cancelled');
    final data=(await LocalModel.load()).predict(frames);
    if((data['confidence'] as double)<0.8) throw Exception('Low confidence. Try again.');
    try { await Supabase.instance.client.from('recognition_history').insert({'label':data['label'],'confidence':data['confidence']}); } catch(e) { if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Prediction succeeded; history not saved: $e'))); }
    return _sign(data);
  }
}

final pakSignApi=PakSignApi();
