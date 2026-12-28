// Build a local startup cache from the game's exact WebGL2 programs.
// Node tools/pack_programs.cjs path/to/timing.json (from unoptimised "startup" test).
// GLSL emitted by the Godot 4.8 exporter is MIT-licensed. See NOTICES.txt.
const fs=require('node:fs'),path=require('node:path'),zlib=require('node:zlib');
const all=JSON.parse(fs.readFileSync(process.argv[2],'utf8')).programList;
const lines=[],ids=new Map();
function encode(src){
 return src.split('\n').map(line=>{
   if(!ids.has(line)){ids.set(line,lines.length); lines.push(line)}
   return ids.get(line);
 });
}
// The first 20 programs implement engine initialisation. Start preparing the
// scene shaders while Godot builds the city and loads the sound bank.
const pairs=all.slice(20).map(({sh,attr})=>{
 if(attr.length||sh.length!==2||!sh[1].includes('gl_Position')||sh[0].includes('gl_Position'))throw Error('Unexpected shader layout');
 return sh.map(encode);
});
if(pairs.length<35 || pairs.length>90 || !['lamp_a','floor_color','source_view','highlights','_micro','_warm'].every(term=>all.slice(20).some(z=>z.sh[0].includes(term))))throw Error('Incomplete visual pass capture');
const packed=zlib.gzipSync(JSON.stringify([lines,pairs]),{level:9});
fs.writeFileSync(path.join(__dirname,'scene-programs.gz'),packed);
console.log(pairs.length,'programs',packed.length,'bytes');
