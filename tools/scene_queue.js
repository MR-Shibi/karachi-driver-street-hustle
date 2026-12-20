// WebGL warmup for the pinned Godot 4.8 Web export. Compiles only this game's
// original programs, on the same context. A miss uses the normal linker.
const mtvQueue=(()=>{
 const prepared=new Map();
 let bank=null,links=0,ready=false,hits=0;
 const release=gl=>{
   for(const program of prepared.values())gl.deleteProgram(program);
   prepared.clear(); bank=null;
 };
 if(typeof DecompressionStream==='function' && !location.search.includes('cold=1')){
   const bytes=Uint8Array.from(atob('PROGRAM_BYTES'),x=>x.charCodeAt(0));
   const stream=new Blob([bytes]).stream().pipeThrough(new DecompressionStream('gzip'));
   new Response(stream).json().then(([lines,pairs])=>{
     if(links<19)bank=pairs.map(pair=>pair.map(ids=>ids.map(i=>lines[i]).join('\n')));
   }).catch(()=>{bank=null});
 }
 function warm(gl){
   if(!bank||!gl.getExtension('KHR_parallel_shader_compile'))return;
   for(const [f,v] of bank){
     const p=gl.createProgram();
     if(!p)break;
     for(const [type,source] of [[gl.FRAGMENT_SHADER,f],[gl.VERTEX_SHADER,v]]){
       const s=gl.createShader(type);
       gl.shaderSource(s,source);
       gl.compileShader(s);
       gl.attachShader(p,s);
       gl.deleteShader(s);
     }
     gl.linkProgram(p);
     prepared.set(f+'\0'+v,p);
   }
   ready=true;
   bank=null;
   window.setTimeout(()=>release(gl),45000);
 }
 return function(gl,old,table){
   links++;
   if(links===19){
     try{warm(gl)}catch{release(gl)}
   }
   if(ready && prepared.size && !old.mtvBound && !old.mtvFeedback && !old.mtvLinked && old.mtvStages?.length===2){
     const [f,v]=old.mtvStages;
     old.mtvStages=null;
     const k=f.mtvText+'\0'+v.mtvText;
     const p=prepared.get(k);
     if(p){
       prepared.delete(k);
       if(gl.getProgramParameter(p,gl.LINK_STATUS)){
         // Preserve the exporter's bookkeeping and the original attachments
         // for program cleanup. A linked executable survives stage detachment.
         for(const shader of gl.getAttachedShaders(p))gl.detachShader(p,shader);
         gl.attachShader(p,f);gl.attachShader(p,v);
         p.name=old.name;
         p.uniformIdCounter=old.uniformIdCounter;
         p.maxUniformLength=p.maxAttributeLength=p.maxUniformBlockNameLength=0;
         p.mtvLinked=true;
         table[p.name]=p;
         gl.deleteProgram(old);
         hits++;
         if(!prepared.size && location.hash==='#qa')console.log('Perf prepared programs',hits);
         return p;
       }
       gl.deleteProgram(p);
     }
   }
   gl.linkProgram(old);
   old.mtvLinked=true;
   old.mtvStages=null;
   return old;
 }
})();
