// Local-only, dependency-free review server. Serve just the 11 exported files.
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const dir = path.resolve(process.argv[2] || '.');
const port = Number(process.argv[3] || 8096);
const host = '127.0.0.1';
const files = new Map([
  ['index.html', 'text/html; charset=utf-8'],
  ['index.wasm','application/wasm'],
  ['index.pck','application/octet-stream'],
  ...['index.js','index.audio.worklet.js','index.audio.position.worklet.js'].map(f=>[f,'application/javascript']),
  ...['index.png','index.icon.png','index.apple-touch-icon.png'].map(f=>[f,'image/png']),
  ...['BUILD.txt','NOTICES.txt'].map(f=>[f,'text/plain; charset=utf-8'])
]);
for (const name of files.keys()) {
  if (!fs.lstatSync(path.join(dir,name)).isFile()) throw Error('Missing export file '+name);
}
const server = http.createServer((req,res)=>{
  const url = req.url.split('?')[0];
  const name = url==='/' ? 'index.html' : url.slice(1);
  if (req.headers.host!==host+':'+port || !files.has(name) || !['GET','HEAD'].includes(req.method)){
    res.writeHead(404); res.end(); return;
  }
  const file=path.join(dir,name);
  fs.stat(file,(err,info)=>{
    if (err){res.writeHead(404);res.end();return}
    res.writeHead(200,{
      'Content-Type':files.get(name),'Content-Length':info.size,
      'Cache-Control':'no-store','X-Content-Type-Options':'nosniff',
      'Cross-Origin-Resource-Policy':'same-origin'
    });
    if (req.method==='HEAD'){res.end();return}
    fs.createReadStream(file).on('error',()=>res.destroy()).pipe(res);
  });
});
server.listen(port,host,()=>{
  console.log(fs.readFileSync(path.join(dir,'BUILD.txt'),'utf8').trim());
  console.log('Open http://'+host+':'+port+'/ in a browser. Press Ctrl+C to stop.');
});
if (process.argv.includes('--one-hour')) {
  setTimeout(()=>server.close(),3600000).unref();
}
