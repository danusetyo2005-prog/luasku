import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { ruang } from './ruang.js';
test('teacher login, protected routes, materials and score persistence',()=>{
 const old=process.cwd(),dir=mkdtempSync(join(tmpdir(),'luasku-'));process.chdir(dir);
 const routes={};const app={get:(p,...f)=>routes['GET '+p]=f,post:(p,...f)=>routes['POST '+p]=f};
 const pass='test-only-password-123';process.env.TEACHER_PASSWORD=pass;
 function call(method,path,body={},token=''){let status=200,data;const req={body,headers:{authorization:'Bearer '+token}};const res={status(n){status=n;return this;},json(v){data=v;return this;}};const handlers=routes[method+' /api/ruang/'+path];let i=0;const next=()=>handlers[i++](req,res,next);next();return {status,data};}
 try {ruang(app,(_q,_s,n)=>n());assert.equal(call('GET','nilai').status,401);assert.equal(call('POST','login',{password:'wrong'}).status,401);const token=call('POST','login',{password:pass}).data.token;assert.ok(token);assert.equal(call('POST','materi',{modul:1}).status,401);assert.equal(call('POST','materi',{modul:1,judul:'Luas',video:'https://example.com/a.mp4'},token).status,200);assert.equal(call('GET','materi').data[1].judul,'Luas');assert.equal(call('POST','nilai',{n:'Test',k:'7A',s:'Demo',l:{1:80},q:90,g:120}).status,200);assert.equal(call('GET','nilai',{},token).data[0].g,120);ruang(app,(_q,_s,n)=>n());assert.equal(call('GET','materi').data[1].judul,'Luas');}finally{process.chdir(old);rmSync(dir,{recursive:true,force:true});delete process.env.TEACHER_PASSWORD;}
});
