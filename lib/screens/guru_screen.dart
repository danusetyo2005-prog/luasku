import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../utils/ruang_service.dart';
import '../utils/app_theme.dart';
import '../data/materi_data.dart';

class GuruScreen extends StatefulWidget {
  const GuruScreen({super.key});
  @override
  State<GuruScreen> createState() => _GuruScreenState();
}
class _GuruScreenState extends State<GuruScreen> {
  final password = TextEditingController(), judul = TextEditingController(), teks = TextEditingController(), video = TextEditingController(), pdf = TextEditingController(), filter = TextEditingController();
  String? token;
  String? sekolahPilihan, kelasPilihan;
  PlatformFile? pilihanVideo;
  Future<void> pilihVideo() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['mp4'], withData: true);
    if (!mounted || result == null) return;
    if (result.files.single.size > 50 * 1024 * 1024) { setState(() => pesan = 'Video maksimal 50 MB.'); return; }
    setState(() => pilihanVideo = result.files.single);
  }
  Future<void> unggahVideo() async {
    final file = pilihanVideo;
    if (file == null) return;
    final response = await http.post(Uri.parse(RuangService.chat).resolve('/api/ruang/video').replace(queryParameters: {'modul': modul.toString()}), headers: {'Authorization': 'Bearer $token', 'Content-Type': 'video/mp4'}, body: file.bytes ?? (throw Exception('Video tidak dapat dibaca.'))).timeout(const Duration(minutes: 3));
    if (response.statusCode != 200) throw Exception('Upload video gagal: ${response.statusCode} ${response.body}');
    video.text = jsonDecode(response.body)['video'] as String;
  }
  Widget daftarSiswa() {
    final sekolah = nilai.map((n) => n['s'].toString()).toSet().toList()..sort();
    final kelas = nilai.where((n) => sekolahPilihan == null || n['s'] == sekolahPilihan).map((n) => n['k'].toString()).toSet().toList()..sort();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      DropdownButton<String>(isExpanded: true, value: sekolah.contains(sekolahPilihan) ? sekolahPilihan : null, hint: const Text('Semua sekolah'), items: [const DropdownMenuItem<String>(value: null, child: Text('Semua sekolah')), for (final s in sekolah) DropdownMenuItem(value:s,child:Text(s))], onChanged: (v) => setState(() { sekolahPilihan=v; kelasPilihan=null; })),
      DropdownButton<String>(isExpanded:true,value:kelas.contains(kelasPilihan)?kelasPilihan:null,hint:const Text('Semua kelas'),items:[const DropdownMenuItem<String>(value:null,child:Text('Semua kelas')),for(final k in kelas) DropdownMenuItem(value:k,child:Text(k))],onChanged:(v)=>setState(()=>kelasPilihan=v)),
      if(nilai.isEmpty) const Text('Belum ada profil siswa yang tersinkron. Masuk sebagai siswa terlebih dahulu.'),
      for(final n in nilai.where((n)=>(sekolahPilihan==null||n['s']==sekolahPilihan)&&(kelasPilihan==null||n['k']==kelasPilihan))) ListTile(leading:const Icon(Icons.person),title:Text('${n['n']}'),subtitle:Text("${n['k']} • ${n['s']}"),trailing:const Icon(Icons.chevron_right),onTap:()=>showDialog<void>(context:context,builder:(ctx)=>AlertDialog(title:Text('${n['n']}'),content:Text("Kelas: ${n['k']}\nSekolah: ${n['s']}\nLatihan: ${n['l']}\nKuis: ${n['q']??'-'}\nGame: ${n['g']??'-'}"),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Tutup'))])))
    ]);
  }
  String pesan = '';
  bool busy = false;
  int modul = 1;
  Map materi = {};
  List nilai = [];
  @override
  void dispose() { for(final c in [password,judul,teks,video,pdf,filter]) {c.dispose();} super.dispose(); }
  Future<void> run(Future<void> Function() f) async {
    setState(() {busy=true;pesan='';});
    try {await f();} catch(e) {if(mounted) pesan=e.toString();} finally {if(mounted) setState(()=>busy=false);}
  }
  void isi() {final m = materi['$modul'] as Map? ?? {};judul.text=m['judul']?.toString()??'';teks.text=m['teks']?.toString()??'';video.text=m['video']?.toString()??'';pdf.text=m['pdf']?.toString()??'';}
  Future<void> refresh() async {final n=await RuangService.request('nilai',token:token);final m=await RuangService.request('materi');if(!mounted)return;nilai=n as List;materi=m as Map;isi();}
  Widget field(String label,TextEditingController c,{bool secret=false,int lines=1})=>Padding(padding:const EdgeInsets.symmetric(vertical:6),child:TextField(controller:c,obscureText:secret,maxLines:lines,decoration:InputDecoration(labelText:label,border:const OutlineInputBorder())));
  @override
  Widget build(BuildContext context) => Scaffold(appBar:AppBar(title:const Text('Luasku | Ruang Guru'),actions:[if(token!=null) IconButton(tooltip:'Keluar',onPressed:()=>setState((){token=null;nilai=[];password.clear();}),icon:const Icon(Icons.logout))]),body:ListView(padding:const EdgeInsets.all(20),children:[
    if(busy) const LinearProgressIndicator(),
    if(pesan.isNotEmpty) kotak(Text(pesan)),
    if(token==null) kotak(Column(children:[const Icon(Icons.school,size:48),const Text('Masuk sebagai guru'),field('Kata sandi guru',password,secret:true),FilledButton(onPressed:busy?null:()=>run(() async {final r=await RuangService.request('login',body:{'password':password.text});if(!mounted)return;token=r['token'] as String;password.clear();await refresh();}),child:const Text('Masuk'))])) else ...[
      kotak(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${nilai.length} profil siswa',style:Theme.of(context).textTheme.headlineSmall),const Text('Rekap nilai yang telah dikirim siswa. Mode demonstrasi.'),TextButton(onPressed:busy?null:()=>run(refresh),child:const Text('Muat ulang nilai')),daftarSiswa()])),
      kotak(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Kelola bahan ajar',style:Theme.of(context).textTheme.headlineSmall),DropdownButton<int>(value:modul,isExpanded:true,items:[for(var i=1;i<=3;i++) DropdownMenuItem(value:i,child:Text(daftarModul[i-1].judul))],onChanged:busy?null:(v)=>setState((){modul=v!;pilihanVideo=null;isi();})),field('Judul tambahan',judul),field('Penjelasan / bahan ajar',teks,lines:5),OutlinedButton.icon(onPressed:busy?null:()=>run(pilihVideo),icon:const Icon(Icons.video_file),label:Text(pilihanVideo?.name ?? 'Pilih video MP4 dari perangkat')),if(video.text.isNotEmpty) const Text('Video tersimpan tersedia'),field('Tautan PDF HTTPS',pdf),FilledButton.icon(onPressed:busy?null:()=>run(()async{await unggahVideo();await RuangService.request('materi',token:token,body:{'modul':modul,'judul':judul.text,'teks':teks.text,'video':video.text,'pdf':pdf.text});if(!mounted)return;await refresh();if (video.text.isEmpty && pilihanVideo != null) throw Exception('Video belum tersimpan pada modul '+modul.toString());pilihanVideo=null;if(mounted) pesan='Materi dipublikasikan.';}),icon:const Icon(Icons.publish),label:const Text('Simpan dan publikasikan'))]))
    ]
  ]));
}
