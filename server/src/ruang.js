import express from 'express';
import { randomBytes, timingSafeEqual } from 'node:crypto';
import { readFileSync, writeFileSync, renameSync, mkdirSync } from 'node:fs';
import { resolve } from 'node:path';
export function ruang(app, limiter) {
  const dir = resolve('data'); mkdirSync(dir, {recursive:true});
  const file = resolve(dir,'ruang.json');
  let db = {materi:{}, nilai:{}};
  try { db = JSON.parse(readFileSync(file,'utf8')); } catch(e) { if(e.code !== 'ENOENT') throw e; }
  const save = () => {writeFileSync(file+'.tmp',JSON.stringify(db));renameSync(file+'.tmp',file);};
  const sessions = new Map();
  const teacher = (req,res,next) => {const token = (req.headers.authorization || '').replace(/^Bearer /,'');const expiry=sessions.get(token);if(!expiry || expiry<Date.now()) return res.status(401).json({error:'Masuk sebagai guru terlebih dahulu.'});next();};
  app.post('/api/ruang/login',limiter,(req,res)=>{
    const expected=process.env.TEACHER_PASSWORD || ''; const actual=String(req.body?.password || '');
    if(expected.length<12) return res.status(503).json({error:'Atur TEACHER_PASSWORD minimal 12 karakter di server/.env.'});
    const a=Buffer.from(actual), b=Buffer.from(expected);
    if(a.length!==b.length || !timingSafeEqual(a,b)) return res.status(401).json({error:'Kata sandi salah.'});
    const token=randomBytes(32).toString('hex'); sessions.set(token,Date.now()+8*3600000);res.json({token});
  });
  app.post('/api/ruang/pemeriksa',limiter,(req,res)=>{
    const a=Buffer.from(String(req.body?.password || ''));
    const b=Buffer.from(process.env.REVIEWER_PASSWORD || '');
    if(b.length<12) return res.status(503).json({error:'Password pemeriksa belum diatur.'});
    if(a.length!==b.length || !timingSafeEqual(a,b)) return res.status(401).json({error:'Password salah.'});
    res.json({ok:true});
  });
  const videos = resolve(dir,'videos'); mkdirSync(videos,{recursive:true});
  app.use('/media', express.static(videos, {setHeaders: res => res.setHeader('Cross-Origin-Resource-Policy','cross-origin')}));
  app.post('/api/ruang/video',teacher,express.raw({type:'video/mp4',limit:'50mb'}),(req,res)=>{
    if(!Buffer.isBuffer(req.body)||req.body.length<12||!req.body.subarray(0,4096).includes(Buffer.from('ftyp'))) return res.status(400).json({error:'File MP4 tidak valid.'});
    const modul = Number(req.query.modul);
    if (![1,2,3].includes(modul)) return res.status(400).json({error:'Pilih modul 1, 2 atau 3.'});
    const name=randomBytes(16).toString('hex')+'.mp4';
    writeFileSync(resolve(videos,name),req.body);
    const url='/media/'+name;
    db.materi[modul]={judul:'',teks:'',pdf:'',...db.materi[modul],video:url};
    save();
    res.json({video:url,modul});
  });
  app.get('/api/ruang/materi',(_req,res)=>res.json(db.materi));
  app.post('/api/ruang/materi',teacher,(req,res)=>{
    const {modul,judul,teks,video,pdf}=req.body || {};
    if(![1,2,3].includes(modul)) return res.status(400).json({error:'Modul tidak valid'});
    for(const url of [video,pdf]) {if(url && (typeof url!=='string'||!/^https:\/\//i.test(url) && !(url===video && /^\/media\/[a-f0-9]{32}\.mp4$/.test(url)))) return res.status(400).json({error:'Gunakan tautan HTTPS.'});}
    db.materi[modul]={judul:String(judul||'').slice(0,200),teks:String(teks||'').slice(0,12000),video:String(video||db.materi[modul]?.video||'').slice(0,2000),pdf:String(pdf||'').slice(0,2000)};save();res.json({ok:true});
  });
  // Mode demonstrasi: identitas siswa masih berbasis profil lokal, bukan akun terverifikasi.
  app.post('/api/ruang/nilai',limiter,(req,res)=>{
    const {n,k,s,l,q,g}=req.body || {};if(![n,k,s].every(v=>typeof v==='string'&&v.trim()&&v.length<=120)) return res.status(400).json({error:'Profil tidak valid'});
    const score=v=>Number.isInteger(v)&&v>=0&&v<=100?v:null;
    const key=JSON.stringify([n,k,s].map(v=>v.trim().toLowerCase()));
    db.nilai[key]={n,k,s,l:Object.fromEntries([1,2,3].map(i=>[i,score(l?.[i])])),q:score(q),g:Number.isInteger(g)&&g>=0&&g<=10000?g:null};save();res.json({ok:true});
  });
  app.get('/api/ruang/nilai',teacher,(_req,res)=>res.json(Object.values(db.nilai)));
}
