import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:signbright_ai_ui/recognition/local_model.dart';
void main(){
 TestWidgetsFlutterBinding.ensureInitialized();
 test('held-out fixture matches Python export',() async {
 final m=await LocalModel.load();
 final d=jsonDecode(await rootBundle.loadString('assets/model/demo.json')) as Map;
 final x=(d['frames'] as List).map((r)=>(r as List).map((v)=>(v as num).toDouble()).toList()).toList();
 final p=m.predict(x);
 expect(p['label'],d['label']);
 expect(p['confidence'],closeTo((d['confidence'] as num).toDouble(),1e-5));
 expect(()=>m.predict([]),throwsArgumentError);
 });
}
