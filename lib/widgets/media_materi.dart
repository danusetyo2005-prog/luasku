import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import '../utils/ruang_service.dart';
import '../utils/app_theme.dart';

class MediaMateri extends StatefulWidget {
  final int modul;
  const MediaMateri({super.key, required this.modul});
  @override
  State<MediaMateri> createState()=>_MediaMateriState();
}
class _MediaMateriState extends State<MediaMateri> {
  late Future<dynamic> data;
  @override
  void initState(){super.initState();data=RuangService.request('materi');}
  Future<void> buka(String url) async {try {final u=Uri.parse(url);if(u.scheme!='https'||!await launchUrl(u,mode:LaunchMode.externalApplication)) throw Exception();} catch(_){if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Tautan tidak dapat dibuka.')));}}
  @override
  Widget build(BuildContext context)=>kotak(FutureBuilder<dynamic>(future:data,builder:(context,s){
    if(s.connectionState!=ConnectionState.done)return const LinearProgressIndicator();
    if(s.hasError)return Column(children:[const Text('Bahan ajar tambahan belum dapat dimuat.'),TextButton(onPressed:()=>setState(()=>data=RuangService.request('materi')),child:const Text('Coba lagi'))]);
    final m=(s.data as Map?)?['${widget.modul}'] as Map? ?? {};
    final video=m['video']?.toString()??'', pdf=m['pdf']?.toString()??'';
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Bahan ajar dari guru',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),Text(m['judul']?.toString()??''),Text(m['teks']?.toString()??''),TextButton.icon(onPressed:()=>setState(()=>data=RuangService.request('materi')),icon:const Icon(Icons.refresh),label:const Text('Muat ulang video')),const SizedBox(height:8),if(video.isEmpty)const Text('Guru belum menambahkan video.') else if(Uri.tryParse(video)?.path.toLowerCase().endsWith('.mp4')??false) VideoMateri(key:ValueKey(video),url:video) else OutlinedButton.icon(onPressed:()=>buka(video),icon:const Icon(Icons.play_circle),label:const Text('Tonton video pembelajaran')),if(pdf.isNotEmpty) OutlinedButton.icon(onPressed:()=>buka(pdf),icon:const Icon(Icons.picture_as_pdf),label:const Text('Buka PDF'))]);
  }));
}
class VideoMateri extends StatefulWidget {
  final String url;
  const VideoMateri({super.key,required this.url});
  @override State<VideoMateri> createState()=>_VideoMateriState();
}
class _VideoMateriState extends State<VideoMateri>{
  late final VideoPlayerController c;
  late final Future<void> ready;
  @override void initState(){super.initState();c=VideoPlayerController.networkUrl(Uri.parse(RuangService.chat).resolve(widget.url));ready=c.initialize();}
  @override void dispose(){c.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>FutureBuilder<void>(future:ready,builder:(context,s){if(s.hasError)return Column(children:[const Text('Video gagal diputar di pemutar aplikasi.'),TextButton(onPressed:()=>launchUrl(Uri.parse(RuangService.chat).resolve(widget.url),mode:LaunchMode.externalApplication),child:const Text('Buka video langsung'))]);if(s.connectionState!=ConnectionState.done)return const LinearProgressIndicator();return Column(children:[AspectRatio(aspectRatio:c.value.aspectRatio,child:VideoPlayer(c)),VideoProgressIndicator(c,allowScrubbing:true),IconButton(onPressed:()=>setState((){if(c.value.isPlaying){c.pause();}else{c.play();}}),icon:Icon(c.value.isPlaying?Icons.pause:Icons.play_arrow))]);});
}
