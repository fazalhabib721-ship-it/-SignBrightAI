import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/services.dart';
class LocalModel {
  final Map<String,dynamic> data;
  LocalModel(this.data);
  static Future<LocalModel> load() async => LocalModel(jsonDecode(await rootBundle.loadString('assets/model/linear.json')) as Map<String,dynamic>);
  Map<String,dynamic> predict(List<List<double>> x) {
    if(x.length!=60 || x.any((r)=>r.length!=126 || r.any((v)=>!v.isFinite)) || !x.any((r)=>r.any((v)=>v!=0))) throw ArgumentError('Expected 60 nonzero landmark frames');
    final mean=List.generate(126,(j)=>x.fold<double>(0,(s,r)=>s+r[j])/60);
    final sd=List.generate(126,(j)=>math.sqrt(x.fold<double>(0,(s,r)=>s+math.pow(r[j]-mean[j],2).toDouble())/60));
    final features=<double>[for(int i=0;i<60;i+=6) ...x[i],...mean,...sd];
    final w=data['weights'] as List; final b=data['bias'] as List;
    final scores=List.generate(w.length,(i){double s=(b[i] as num).toDouble(); for(int j=0;j<features.length;j++){s+=(w[i][j] as num).toDouble()*features[j];} return s;});
    int best=0; for(int i=1;i<scores.length;i++){if(scores[i]>scores[best]) best=i;}
    final confidence=1/scores.fold<double>(0,(s,v)=>s+math.exp(v-scores[best]));
    final label=data['labels'][best] as String; final words=data['words'][label] as List;
    return {'label':label,'confidence':confidence,'english_text':words[0],'urdu_text':words[1]};
  }
}
