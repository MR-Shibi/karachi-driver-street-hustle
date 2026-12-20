// Drive the extracted Godot Web build with real browser inputs. No save injection.
const {chromium}=require('playwright');
const fs=require('node:fs'), path=require('node:path'), http=require('node:http');
const [root,mode='career',channel='chrome',dest='build/evidence']=process.argv.slice(2);
fs.mkdirSync(dest,{recursive:true});
const server=http.createServer((req,res)=>{
 const leaf=path.basename(req.url.split('?')[0])||'index.html';
 if(!/^index[.][a-z0-9.]+$/.test(leaf)||!fs.existsSync(path.join(root,leaf))){res.writeHead(404);return res.end()}
 const file=path.join(root,leaf);
 res.setHeader('Content-Type',({'.html':'text/html','.js':'application/javascript','.wasm':'application/wasm','.pck':'application/octet-stream','.png':'image/png','.svg':'image/svg+xml'})[path.extname(file)]||'application/octet-stream');
 res.setHeader('Content-Length',fs.statSync(file).size);
 fs.createReadStream(file).pipe(res)
});
server.listen(0,'127.0.0.1',async()=>{
 let b,page,errors=[],v=[],old='',frames=0;
 const mobile=mode==='thumbs'||mode==='touch'||mode==='walktouch';
 const factor=mobile?0.625:1;
 const shot=async n=>{
   await page.waitForTimeout(400);
   await page.screenshot({path:path.resolve(dest,n+'.png'),timeout:90000});
   if(['abbu','district','after'].includes(n)){
     // Sample the centre away from HUD panels. A broken GL program can leave
     // text and overlays working, even while every opaque mesh is black.
     const lit=await page.evaluate(()=>{
       const src=document.querySelector('#canvas'),copy=document.createElement('canvas');
       copy.width=copy.height=64;
       const c=copy.getContext('2d');
       c.drawImage(src,src.width*.26,src.height*.24,src.width*.48,src.height*.45,0,0,64,64);
       const pixels=c.getImageData(0,0,64,64).data;
       let ok=0;
       for(let i=0;i<pixels.length;i+=4)if(pixels[i]+pixels[i+1]+pixels[i+2]>38)ok++;
       return ok/4096;
     });
     console.log('Scene visibility',n,lit);
     if(lit<.4)throw Error('Missing 3D scene at '+n);
   }
 };
 try{
 b=await chromium.launch({channel,headless:true,args:['--enable-webgl']});
 page=await b.newPage({viewport:{width:1280*factor,height:720*factor},hasTouch:mobile});
 if(mode==='profile'||mode==='startup'){
   // Only instrument draw calls in a detailed profile. Normal routes keep the browser API untouched.
   if(mode==='startup')await page.addInitScript(()=>{
     const src=new WeakMap(),programs=new WeakMap();
     const proto=WebGL2RenderingContext.prototype;
     window.probes=[];window.programList=[];window.attrs={};
     for(const key of ['shaderSource','attachShader','bindAttribLocation','linkProgram','getProgramParameter']){
       const fn=proto[key];
       proto[key]=function(a,b,c){
         const start=performance.now();
         if(key==='shaderSource')src.set(a,b);
         if(key==='bindAttribLocation'||key==='attachShader'||key==='linkProgram'){
           if(!programs.has(a))programs.set(a,{sh:[],attr:[]});
           const rec=programs.get(a);
           if(key==='attachShader')rec.sh.push(src.get(b));
           if(key==='bindAttribLocation')rec.attr.push([b,c]);
           if(key==='linkProgram'){rec.id=programList.length;programList.push(rec)}
         }
         const r=fn.apply(this,arguments);
         if(key==='getProgramParameter'&&performance.now()-start>20){
           if(!attrs.alpha)window.attrs=this.getContextAttributes();
           probes.push([programs.get(a)?.id,Math.round(start),Math.round(performance.now()-start)]);
         }
         return r;
       }
     }
   });
   await page.addInitScript(measure=>{
     const stats=window.gameStats={links:0,longChecks:0,samples:[]};
     const tick=t=>{stats.samples.push(t);requestAnimationFrame(tick)};
     requestAnimationFrame(tick);
     if(!measure)return;
     for(const fn of ['linkProgram','getProgramParameter']){
       const proto=WebGL2RenderingContext.prototype,original=proto[fn];
       proto[fn]=function(...args){
         const t=performance.now(),result=original.apply(this,args);
         if(fn==='linkProgram')stats.links++;
         else if(performance.now()-t>150)stats.longChecks++;
         return result;
       };
     }
     stats.draws=0;
     for(const fn of ['drawElements','drawArrays','drawElementsInstanced','drawArraysInstanced']){
       const proto=WebGL2RenderingContext.prototype,original=proto[fn];
       proto[fn]=function(...args){stats.draws++;return original.apply(this,args)};
     }
   },process.env.MTV_LIGHT!=='1');
 }
 if(mode==='lessons'||mode==='controls'||mode==='witness'||mode==='services'||mode==='homecall'){
   await page.addInitScript(()=>{
     // Passively monitor audio samples sent to the local Web Audio destination.
     const meters=[];
     const connect=AudioNode.prototype.connect;
     AudioNode.prototype.connect=function(...args){
       if(args[0]===this.context.destination){
         const meter=this.context.createAnalyser();
         connect.call(this,meter);
         meters.push(meter);
       }
       return connect.apply(this,args);
     };
     window.readPeak=()=>Math.max(0,...meters.map(m=>{
       const values=new Float32Array(m.fftSize);
       m.getFloatTimeDomainData(values);
       return Math.max(...values.map(Math.abs));
     }));
     // Simulate a host fullscreen button clicked by a player.
     window.addEventListener('keydown',e=>{
       if(e.key==='F8')document.documentElement.requestFullscreen();
     });
   });
 }
 page.on('console',m=>{
  const t=m.text();
  if(m.type()==='error')errors.push(t);
  if(t.startsWith('MTV ')){
   v=JSON.parse(t.slice(4));frames++;
   if(old!=v[0]+'/'+v[1]){old=v[0]+'/'+v[1];console.log('state',...v.slice(0,5),'Cr',v[6])}
  }else if(/Godot|WebGL|Karachi Driver|Perf |CPU us|ERROR/.test(t))console.log(t.slice(0,280))
 });
 page.on('pageerror',e=>errors.push(e.message));
 page.on('response',r=>{if(!r.ok())errors.push(r.status()+' '+r.url())});
 page.on('requestfailed',r=>errors.push('request '+r.url()));
 const wait=async(fn,description,timeout=90000)=>{
   let until=Date.now()+timeout;
   while(!fn()){
    if(errors.length||Date.now()>until)throw new Error(description+' at '+JSON.stringify(v)+' '+errors.slice(0,2));
    await page.waitForTimeout(30)
   }
 };
 const state=async(p,s)=>wait(()=>v[0]===p&&(!s||v[1]===s),'Expected '+p+'/'+s);
 const key=async k=>{await page.keyboard.press(k);await page.waitForTimeout(220)};
 const click=async(x,y)=>{
   if(mobile)await page.touchscreen.tap(x*factor,y*factor);else await page.mouse.click(x,y);
   await page.waitForTimeout(300)
 };
 const leaveBay=async()=>{
   await wait(()=>v[39]===true,'seated in bay');
   await shot('manual-exit');
   if(mobile){
     const touch=await page.context().newCDPSession(page);
     const held=async(type,x)=>touch.send('Input.dispatchTouchEvent',{type,touchPoints:x?[{id:0,x:x*factor,y:620*factor}]:[]});
     await held('touchStart',1190);
     await wait(()=>v[40]>=4.74,'drive to gate',10800);
     await held('touchMove',919);
     await wait(()=>v[42],'park at gate',2900);
     await held('touchEnd');await shot('gate-stopped');
     await click(638,516);await state('','idle');
     return;
   }
   await page.keyboard.down('w');
   await wait(()=>v[40]>=4.74,'drive to gate',9600);
   await page.keyboard.up('w'); await page.keyboard.down('Space');
   await wait(()=>v[42],'park at gate',2400);
   await page.keyboard.up('Space');await shot('gate-stopped');
   await key('e');await state('','idle');
 };
 const collectKeys=async()=>{
   await wait(()=>v[14]==='yard','first keys');
   await shot('abbu');
   await key('e');
   await page.keyboard.down('w');
   await wait(()=>v[17]<1.64,'walk to hatch',8000);
   await page.keyboard.up('w');
   await key('e');await leaveBay();
   if(v[13]!==50||v[27]!==0)throw Error('missing first repair objective');
 };
 const drive=async(z,brakes)=>{
   await page.keyboard.down('w');
   await wait(()=>v[3]-z < v[4]*v[4]/(2*brakes)+Math.max(0.7,0.19*v[4]),'drive to '+z,45000);
   await page.keyboard.up('w');await page.keyboard.down('s');
   await wait(()=>v[4]===0,'stop');
   await page.keyboard.up('s');
   console.log('stopped at',v[3],'target',z);
   if(Math.abs(v[3]-z)>5.45)throw Error('missed target');
 };
 const inspectCar=async()=>{
   await key('x');await state('chapter','idle');
   await wait(()=>v[14]==='street','on foot');
   const parked=v.slice(2,4);
   const walkAxis=async(axis,goal)=>{
     const direction=Math.sign(goal-v[axis]);
     if(Math.abs(goal-v[axis])<.28)return;
     const k=axis===16?(direction<0?'w':'s'):(direction<0?'d':'a');
     await page.keyboard.down(k);
     try{await wait(()=>direction*(goal-v[axis])<=.24,'walk to '+axis+' '+goal,18000)}
     finally{await page.keyboard.up(k)}
   };
   // Clear the open door before walking along an angled parked car.
   if(v[16]>-7.15)await walkAxis(16,-7.22);
   await walkAxis(17,91.12);
   await walkAxis(16,-11.8);
   await wait(()=>v[21]==='Hand over keys','Rashid available',40000);
   await shot('workshop');
   await key('e');await wait(()=>v[18]==='going'||v[18]==='checking','Ustad took keys');
   await wait(()=>v[18]==='checking','inspection');
   await shot('inspection');
   await wait(()=>v[18]==='report','report');
   await walkAxis(17,v[20]);
   await walkAxis(16,v[19]-.94);
   await wait(()=>v[21]==='Collect keys','beside Rashid',8000);
   if(v[2]!==parked[0]||v[3]!==parked[1])throw Error('car moved while parked');
   await key('e');await state('garage');
 };
 const t=Date.now();
 await page.goto(process.env.MTV_PAGES==='1'?'https://mr-shibi.github.io/karachi-driver-street-hustle/#qa':'http://127.0.0.1:'+server.address().port+'/#qa',{timeout:120000});
 await state('menu','idle');
 console.log('Scene constructed ms',Date.now()-t);
 await wait(()=>frames>=5,'first frames');
 console.log('First playable frames ms',Date.now()-t);
 await page.locator('#arriving').waitFor({state:'detached'});
 console.log('Resources',await page.evaluate(()=>performance.getEntriesByType('resource').map(r=>[r.name.split('/').pop(),Math.round(r.duration)])));
 console.log('WebGL', await page.evaluate(()=>{
  const ctx=document.querySelector('#canvas').getContext('webgl2');
  const ext=ctx?.getExtension('WEBGL_debug_renderer_info');
  return ext?ctx.getParameter(ext.UNMASKED_RENDERER_WEBGL):'Unreported';
 }));
 if(mode==='startup'){
   const stats=await page.evaluate(()=>({probes,attrs,programList}));
   console.log('Shader stalls',stats.attrs,JSON.stringify(stats.probes),stats.programList.length);
   fs.writeFileSync(path.join(dest,'timing.json'),JSON.stringify(stats));
   return;
 }
 await shot('title');
 if(v[35]!==0)throw Error('Browser profile was not fresh');
 {
   const phase=name=>wait(()=>v[32]===name,'lesson '+name,14000);
   if(mode==='lessons'){
     if(!(await page.title()).includes('Karachi Driver Street Hustle'))throw Error('unexpected game title');
     await click(130,564);await state('help');await key('Escape');await state('menu');
     await click(412,565);await state('settings');await click(655,608);await state('menu');
     await click(279,485);
   }else await key('q');
   await state('school');await phase('brief');await shot('coach');
   for(let i=0;i<6;i++){
     await key('e');await phase('drive');
     const pedal=i===1?'ArrowDown':'w';
     await page.keyboard.down(pedal);
     if(i===3){
       await wait(()=>v[34]>=4.35,'school speed',5000);
       await page.keyboard.up(pedal);
     }
     await wait(()=>v[33]>[10.67,8.95,10.47,15.65,10.47,10.67][i],'braking point',12000);
     await page.keyboard.up(pedal);await page.keyboard.down('Space');
     if(i===2||i===4){
       await wait(()=>v[34]===0,'stop for crossing',3500);
       await page.waitForTimeout(1850);await shot(i===2?'crossing':'signal');await page.waitForTimeout(i===2?3550:1700);
       await page.keyboard.up('Space');await page.keyboard.down('w');
     }
     await phase('passed');await page.keyboard.up('Space');await page.keyboard.up('w');
     if(v[35]!==i+1)throw Error('progress');
     await shot('pass'+i);
     await key('e');
     if(i<5)await phase('brief');
     if(mode==='lessons'&&i===0){
       await key('Escape');await state('menu');
       v=[];await page.reload();await state('menu');
       if(v[35]!==1)throw Error('first lesson not saved');
       await page.locator('#arriving').waitFor({state:'detached'});
       await click(508,495);await phase('brief');
     }
   }
   await state('licence');
   await shot('form');
   await click(829,175);
   await click(505,277);
   await page.keyboard.type('Zara Khan',{delay:55});
   await click(505,382);
   await page.keyboard.type('29022000',{delay:55});
   await click(514,572);
   await shot('issued');
   await click(779,570);
   await state('menu');
   if(mode==='lessons'){
     v=[];await page.reload();await state('menu');
     if(v[35]!==6||!v[43])throw Error('licence or female driver lost after reload');
     await page.locator('#arriving').waitFor({state:'detached'});
     await click(200,626);await state('licence');await shot('saved-card');
     await click(502,487);
     await wait(()=>v[37]>2.65&&v[38]==='answer','MAMA speaks the saved name',5000);
     const duration=v[37];
     let peak=0;
     for(let n=0;n<14;n++){
       await page.waitForTimeout(55);
       peak=Math.max(peak,await page.evaluate(()=>window.readPeak()));
     }
     if(peak<.05)throw Error('Silent licence preview');
     console.log('Licence preview seconds, peak',duration,peak);
     await click(758,484);await shot('pronunciation');
     await click(501,273);await page.keyboard.type('Ali',{delay:70});
     await click(550,425);
     await wait(()=>v[37]>2.3&&v[37]<duration-.1,'pronunciation preview',5000);
     await click(515,570);
     await key('Escape');await state('menu');
   }
 }
 if(mode==='lessons'){
   // The first menu state arrives before the Web loading overlay is gone.
   await page.locator('#arriving').waitFor({state:'detached'});
   await shot('graduated');
   await key('q');await collectKeys();await shot('after');
   await click(1133,203);await state('map');await shot('parking-map');
   await key('Escape');await key('j');await key('k');await key('r'); // R must have no effect.
   await page.waitForTimeout(4350);await shot('dumper');
   await key('p');await state('phone');await click(618,318);await state('licence');
   await key('Escape');await state('phone');await key('Escape');await state('','idle');
   await key('p');await state('phone');await click(745,152);await click(618,365);await state('fare');
   await shot('five-prices');await click(808,495);await state('fare');await shot('try-lower');
   await click(720,496);await state('','pickup');
   if(v[11]!==710)throw Error('lower offer not accepted');
   await page.keyboard.down('s');await wait(()=>v[4]<-.5,'hold S reverses',4500);
   await page.keyboard.up('s');await page.keyboard.down('w');await wait(()=>v[4]>.5,'W resumes drive',4500);
   await page.keyboard.up('w');
 }else if(mode==='thumbs'){
   await key('q');await collectKeys();await page.waitForTimeout(800);await shot('thumbs');
   const touch=await page.context().newCDPSession(page);
   const move=(type,xs)=>touch.send('Input.dispatchTouchEvent',{type,touchPoints:xs.map((x,id)=>({id,x:x*factor,y:630*factor}))});
   const yaw=v[5];
   try{
     await move('touchStart',[1190,82]);
     await wait(()=>v[4]>.8&&v[5]<yaw-.07,'accelerate and turn left',3500);
     const left=v[5];
     await move('touchMove',[1190,220]);
     await wait(()=>v[4]>1.1&&v[5]>left+.04,'steer back while still accelerating',3000);
     await move('touchMove',[1055,470]);
     await wait(()=>v[4]===0,'slide to brake',3000);
     console.log('Touch steering',yaw,left,v[5],'speed',v[4]);
   }finally{await move('touchEnd',[])}
   await page.waitForTimeout(800);
   if(v[4]!==0||v[0]!=='')throw Error('stuck input or accidental menu');
   await key('m');await state('map');await key('Escape');await state('','idle');await shot('after');
 }else if(mode==='profile'){
   const read=()=>page.evaluate(()=>{
     const {samples,links,longChecks}=window.gameStats;
     const deltas=samples.slice(1).map((t,i)=>t-samples[i]).sort((a,b)=>a-b);
     const duration=samples.at(-1)-samples[0];
     window.gameStats.samples=[];
     const calls=window.gameStats.draws;window.gameStats.draws=0;
     return {links,longChecks,drawsPerFrame:Math.round(calls/samples.length),slow:deltas.filter(x=>x>50).length,refreshes:samples.length,elapsed:Math.round(duration),
       meanHz:Math.round(10000*deltas.length/duration)/10,
       p95:Math.round(deltas[Math.floor(deltas.length*.95)]),worst:Math.round(deltas.at(-1))};
   });
   const report=async name=>console.log('BENCH',name,JSON.stringify(await read()),'pose',v.slice(2,5));
   await key('q');await collectKeys();await page.waitForTimeout(4000);
   await read();await page.waitForTimeout(6000);await report('parked');
   for(let i=0;i<7;i++){
     await key('p');await state('phone');
     if(i===0){await click(745,152);await wait(()=>v[10],'online')}
     await page.waitForTimeout(580);
     await key('Escape');await state('','idle');
   }
   await report('phone-switch');
   await key('p');await state('phone');await read();
   await page.waitForTimeout(5500);await report('phone-open');await shot('phone-open');
   await key('Escape');await state('','idle');await read();
   try{await page.keyboard.down('w');await page.waitForTimeout(8000)}
   finally{await page.keyboard.up('w')}
   await report('driving');
   if(v[2]<-111)throw Error('car did not leave the house');
   await page.keyboard.down('Space');await page.waitForTimeout(2300);await page.keyboard.up('Space');
   await read();await page.waitForTimeout(8000);await report('traffic');
   await shot('district');
   if(process.env.MTV_RUSH==='1'){
     // Use ordinary controls throughout. Run along the gali and across the
     // main road in both directions, leaving collisions and AI enabled.
     let travel=0,moving=0,changes=0,prev=v.slice(2,4),lastFrame=frames;
     let keyDown='s',lastMotion=Date.now(),lastFlip=lastMotion;
     await page.keyboard.down(keyDown);
     for(let part=0;part<4;part++){
       await read();
       const begin=Date.now();
       while(Date.now()-begin<15000){
         await page.waitForTimeout(50);
         if(lastFrame===frames)continue;
         lastFrame=frames;
         const now=Date.now(),delta=Math.hypot(prev[0]-v[2],prev[1]-v[3]);
         travel+=delta;prev=v.slice(2,4);
         if(delta>.045){lastMotion=now;moving++}
         const limit=keyDown==='s'?v[2]<-129:v[2]>-73;
         if((limit||now-lastMotion>1200)&&now-lastFlip>1800){
           await page.keyboard.up(keyDown);
           keyDown=keyDown==='s'?'w':'s';
           await page.keyboard.down(keyDown);lastFlip=now;changes++;
         }
       }
       await report('rush-'+part);
     }
     await page.keyboard.up(keyDown);
     console.log('Rush distance',travel.toFixed(1),'metres, moving telemetry',moving,'direction changes',changes);
     if(travel<150||changes<3||v[0]!=='')throw Error('rush drive interrupted');
   }
 }else if(mode==='roadside'){
   await key('q');await collectKeys();
   if(!v[29])throw Error('home signed parking not usable');
   await key('p');await state('phone');await key('Escape');await state('','idle');
   await page.keyboard.down('w');
   await wait(()=>v[4]>1,'pull away');await key('p');
   if(v[0]!==''||v[29])throw Error('phone while rolling');
   await wait(()=>v[2]>-112.4,'near chowk',8000);
   await page.keyboard.up('w');await page.keyboard.down('Space');
   await wait(()=>v[30]&&v[4]===0,'incoming at the chowk',15000);
   await page.keyboard.up('Space');
   if(Math.abs(v[2]+108)>5||v[29])throw Error('bad intersection test');
   for(const k of ['p','y'])await key(k);
   await click(1130,52);await shot('blocked');
   if(v[0]!==''||!v[30])throw Error('phone or call at junction');
   await page.keyboard.down('s');await wait(()=>v[2]<-115,'return to sign',14000);
   await page.keyboard.up('s');await page.keyboard.down('Space');
   await wait(()=>v[4]===0&&v[29]&&v[30],'ready beside sign',8000);
   await page.keyboard.up('Space');await key('y');await state('call');await shot('answered');
 }else if(mode==='chapter'||mode==='walktouch'){
   const stage=async s=>wait(()=>v[0]==='chapter'&&v[14]===s,'chapter '+s);
   const use=async()=>mobile?click(1104,646):key('e');
   if(mobile)await click(224,491);else await key('Enter');
   await stage('room');await shot('room');
   const message=async()=>mobile?click(1060,401):key('e');
   await message();await stage('mobile');await message();await stage('note');await shot('voice');
   await stage('reply');await stage('laptop');await shot('laptop');
   await use();await stage('stairs');
   const heldTouch=mobile?await page.context().newCDPSession(page):null;
   const walk=async(k,fn,x,y)=>{
     if(mobile){
       await heldTouch.send('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[{x:x*factor,y:y*factor}]})
     }else await page.keyboard.down(k);
     await wait(fn,'walk '+k,32000);
     if(mobile)await heldTouch.send('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});else await page.keyboard.up(k);
   };
   await walk('w',()=>v[21]==='Step outside',144,576);await use();await stage('yard');await shot('gate');
   if(mobile)await click(650,640);else await key('e');
   await walk('w',()=>v[17]<1.6,144,576);
   await use();await leaveBay();
   if(mobile)await click(112,422);else await key('x');
   await stage('street');
   await wait(()=>v[21]==='Get in','next to car',5000);await shot('hatch');
   await click(1140,183);
   await wait(()=>v[22],'map while on foot');
   await click(290,181);await wait(()=>v[23],'pin on foot');await shot('walking-pin');
   await click(914,453);await wait(()=>!v[22]&&v[24]&&v[23],'find parked car');
   await use();await state('','idle');
   if(v[6]||v[7]||v[10]||Math.abs(v[2]+117)>.1)throw Error('career start');
   await shot('first-drive');
   if(mobile)await click(1177,320);else await key('m');
   await state('map');await shot('home-gps');
   if(!v[23])throw Error('lost walking pin');
   await click(881,352);await wait(()=>!v[23],'clear waypoint');
   await click(604,250);await wait(()=>v[23]&&v[28]>10,'driving waypoint');
   await shot('driving-pin');
   v=[];await page.reload();await state('menu');
   if(mobile)await click(224,491);else await key('Enter');
   await state('','idle');
   if(v[6]||v[7]||Math.abs(v[2]+117)>.1)throw Error('lost home start');
   await key('Escape');await state('pause');await click(575,450);await state('menu');
   await click(513,487);await stage('room');
   if(mobile)await click(1026,49);else await key('Space');
   await state('','idle');
 }else if(mode==='market'){
   // Use the bakery opposite Campus Gate after a normal paid trip.
   await key('q');await state('','idle');
   for(let i=0;i<42&&v[0]==='';i++){await key('y');await page.waitForTimeout(240)}
   await state('call');await wait(()=>v[26]===1,'Mama asked for milk',36000);
   await key('e');await state('','idle');
   // Reload the saved request before driving so the intersection traffic starts
   // in the same phase as the standard first-fare browser test.
   v=[];await page.reload();await state('menu');await key('q');await state('','idle');
   if(v[26]!==1)throw Error('lost order');
   await key('p');await state('phone');await click(735,150);await wait(()=>v[10],'online');
   await click(626,271);await state('fare','offer');await click(536,515);await state('','pickup');
   await drive(35,6.2);await key('e');await state('','drive');
   await page.waitForTimeout(1400);await drive(-112,6.2);
   await key('e');await state('result');const earned=v[6];
   v=[];await page.reload();await state('menu');await key('q');await state('','idle');
   if(v[26]!==1||v[6]!==earned)throw Error('errand or fare lost');
   await key('x');await wait(()=>v[14]==='street','exit the hatch');
   await page.keyboard.down('d');
   try{await wait(()=>v[21]==='Ask for milk','walk to bakery',29000)}
   finally{await page.keyboard.up('d')}
   await shot('counter');
   await key('e');await wait(()=>v[25]==='quote','milk quote',8500);await shot('quote');
   await key('e');await wait(()=>v[25]==='paid','buy milk',5000);await shot('paid');
   if(v[6]!==earned-30||v[26]!==2||v[27]!==10)throw Error('wrong price or route');
   await key('e');await key('e');await shot('bag');
   v=[];await page.reload();await state('menu');await key('q');await state('','idle');
   if(v[6]!==earned-30||v[26]!==2||v[27]!==10)throw Error('lost purchase on resume');
   await shot('delivery');
 }else if(mode==='homecall'){
   // Answer after the first drive becomes available. Wait in simulation samples
   // so a slow renderer cannot race the incoming call.
   await key('Enter');await wait(()=>v[14]==='room','new chapter');
   await key('Space');await collectKeys();
   await page.waitForTimeout(6700);await shot('ring');
   for(let i=0;i<10&&v[0]==='';i++){await key('y');await page.waitForTimeout(300)}
   await state('call');await shot('salaam');
   // Check sustained output for each turn, beyond any leading click.
   const turns=['salaam','answer','fine','milk','sure'];
   const speech=turns.map(()=>({peak:0,active:0}));
   const deadline=Date.now()+40000;
   let photographed=false;
   while(v[26]!==1 && Date.now()<deadline){
     const turn=v[31];
     if(speech[turn]){
       const peak=await page.evaluate(()=>window.readPeak());
       const sample=speech[turn];
       sample.peak=Math.max(peak,sample.peak);
       if(peak>.06)sample.active++;
       if(turn===3&&!photographed){await shot('request');photographed=true}
     }
     await page.waitForTimeout(45);
   }
   turns.forEach((name,i)=>{
     console.log('Spoken turn',name,speech[i].peak,speech[i].active);
     if(speech[i].active<3||speech[i].peak>=1)throw Error('Missing or clipped speech from '+name);
   });
   if(v[26]!==1)throw Error('Call did not finish');
   await shot('order');
   await key('e');await state('','idle');
   if(v[6]||v[8]||v[10])throw Error('Family errand entered paid work');
   await shot('bakery-route');
   v=[];await page.reload();await state('menu');await key('q');await state('','idle');
   if(v[26]!==1)throw Error('Errand missing after call reload');
   await shot('resume-errand');
 }else if(mode==='services'){
   // Drive the whole trip with an empty wallet. Nothing can be purchased remotely.
   const checkSpeech=async who=>{
     let peak=0;
     for(let i=0;i<22;i++){
       peak=Math.max(peak,await page.evaluate(()=>window.readPeak()));
       await page.waitForTimeout(40);
     }
     console.log('Audio',who,peak);
     if(peak<.05)throw Error('Missing speech from '+who);
   };
   await key('q');await state('','idle');
   await key('g');await state('','idle');await inspectCar();await checkSpeech('Rashid');await shot('garage');
   await click(170,407);await checkSpeech('inspection');
   await click(244,518);await state('','idle');await shot('showroom-route');
   // Give the car on the cross street space to clear the bay.
   const depart=frames+46;
   await wait(()=>frames>=depart,'clear junction',15000);
   if(v[2]!==-5.8||v[3]!==91)throw Error('navigation changed car position');
   await page.keyboard.down('w');
   await wait(()=>v[3]<78.6,'approach first junction',10000);
   await page.keyboard.down('d');
   await wait(()=>v[5]>1.29,'turn towards Clifton Cars',5500);
   await page.keyboard.up('d');
   await wait(()=>36-v[2]<v[4]*v[4]/12.4+.16*v[4],'reach showroom bay',10000);
   await page.keyboard.up('w');await page.keyboard.down('s');
   await wait(()=>v[4]===0,'stop beside showroom',5000);await page.keyboard.up('s');
   console.log('Shop stop',v.slice(2,6),'condition',v[13]);
   if(Math.hypot(36-v[2],69-v[3])>5.5||v[13]!==100)throw Error('off route or collision');
   await shot('showroom-door');
   await key('e');await state('shop');await checkSpeech('Imran');await shot('showroom');
   await click(446,410);await checkSpeech('Hina');await shot('price');
   for(const [x,id,car] of [[313,3,'Turbo'],[478,4,'GT']]){
     await click(x,291);await wait(()=>v[36]===id,car+' on display',5000);
     await checkSpeech(car);await shot(car);
     await click(446,410);await checkSpeech(car+' price');
     await click(262,529);await checkSpeech('balance');
     if(v[6]!==0||v[7]!==0)throw Error('unexpected debit or switch');
   }
   await click(140,291);
   await click(262,529);await checkSpeech('balance');await shot('insufficient');
   if(v[0]!=='shop'||v[9]||v[6]!==0||v[7]!==0)throw Error('unexpected sale');
   await key('Escape');await state('','idle');
   await key('g');await shot('garage-route');
   if(v[0]!==''||v[2]<30)throw Error('garage opened remotely');
 }else if(mode==='traffic'){
   // Clear the bike on the straight and turn into the oncoming car at the junction.
   await key('q');await state('','idle');
   await page.keyboard.down('w');
   await wait(()=>v[3]<80.5,'approach junction',10000);
   await page.keyboard.down('d');
   await wait(()=>v[5]>.47,'turn across lane',6000);
   await page.keyboard.up('d');await page.keyboard.down('a');
   await wait(()=>v[13]<100,'traffic contact',5000);
   const hit=v.slice();
   await page.keyboard.up('a');await page.keyboard.up('w');
   await shot('traffic-impact');
   await wait(()=>v[4]===0,'post-impact rest',6000);
   const at=v.slice(2,4),distance=Math.hypot(v[2]-hit[2],v[3]-hit[3]);
   await shot('traffic-rest');
   console.log('Contact',hit.slice(2,6),'condition',hit[13],'rest',at,'displacement',distance);
   if(Math.abs(hit[4])<.1||hit[3]<64||hit[3]>71||distance<.04||v[6]!==0||v[4]!==0||v[13]!==hit[13])throw Error('traffic motion, damage or duplicate contact');
   await key('i');await state('inspect');await shot('traffic-dent');
 }else if(mode==='witness'){
   // Direct contact can have no other witness within walking range. The second
   // approach hits the kerb near a resident who can walk toward the stopped car.
   for(const turn of [65,54]){
     await key('q');await state('','idle');
     await page.keyboard.down('w');
     await wait(()=>v[3]<turn,'first street');
     await page.keyboard.down('a');
     await wait(()=>v[5]<-.15,'turn toward kerb');
     await page.keyboard.up('a');
     let impact=0,reply=0;
     await wait(()=>v[4]===0&&v[2]<-4,'stop at shoulder',8000);
     const at=v.slice(2,4);
     const start=Date.now();
     await page.keyboard.up('w');
     let first=false,last=false;
     while(Date.now()-start<6600){
       const dt=Date.now()-start;
       const peak=await page.evaluate(()=>window.readPeak());
       if(dt<1100)impact=Math.max(impact,peak);
       if(dt>1200)reply=Math.max(reply,peak);
       if(dt>400&&!first){first=true;await shot('cry-'+turn)}
       if(dt>4250&&!last){last=true;await shot('argument-'+turn)}
       await page.waitForTimeout(24);
     }
     console.log('Witness at',at,'peaks',impact,reply,'condition',v[13]);
     if(impact<.05||v[6]!==0||v[4]!==0)throw Error('missing cry or unexpected payment');
     if(turn===54&&reply<.05)throw Error('missing witness reply');
     if(turn===65){
       await key('Escape');await state('pause');await click(575,450);await state('menu');
     }
   }
 }else if(mode==='controls'){
   await click(315,564);await state('settings');await shot('settings');
   await click(551,189);await click(551,313);
   await wait(()=>v[12]===true,'touch enabled');
   await click(655,608);await state('menu');
   await key('q');await collectKeys();await shot('touch-enabled');
   await key('F8');
   await page.waitForFunction(()=>document.fullscreenElement!==null,null,{timeout:5000});
   await page.evaluate(()=>document.exitFullscreen());
   await key('Escape');await state('pause');await click(500,305);await state('settings');
   await click(550,189);await click(550,313);await click(655,608);await state('pause');
   await key('Escape');await state('','idle');
   await key('x');await wait(()=>v[21]==='Get in','by door',10000);
   await key('e');await state('','idle');
   await key('r');await page.keyboard.down('s');
   await wait(()=>v[4]<-1.2,'reverse');await page.keyboard.up('s');await page.keyboard.down('Space');
   await wait(()=>Math.abs(v[4])<0.05,'handbrake');await page.keyboard.up('Space');
   await key('v');await shot('overhead');
   await page.keyboard.down('a');await page.keyboard.down('w');
   await wait(()=>Math.abs(v[5])>0.12,'steer',5000);
   await page.keyboard.up('w');await page.keyboard.up('a');await page.keyboard.down('s');
   await wait(()=>Math.abs(v[4])<0.05,'brake');await page.keyboard.up('s');
   await page.waitForTimeout(600);
   const peak=await page.evaluate(()=>window.readPeak());
   console.log('Audio peak',peak,'heading',v[5]);
   if(peak===0)throw Error('silent engine');
   await key('Tab');await state('pause');await click(585,450);await state('menu');
   await click(130,564);await state('help');await shot('help');await key('Escape');await state('menu');
 }else if(mode==='boundary'){
   // No teleport or save injection. Drive from the garage into the north perimeter.
   await key('q');await state('','idle');
   await page.keyboard.down('w');
   await wait(()=>v[3]<-174&&v[4]===0,'north courtyard wall',65000);
   const impact=v[3];
   await shot('boundary');
   await page.waitForTimeout(850);
   if(impact < -176.30||impact > -176.14||v[3]!==impact||v[4]!==0||v[6]!==0)
     throw Error('wall penetration, creep or wallet change '+impact+' '+JSON.stringify(v));
   await page.keyboard.up('w');await key('r');await page.keyboard.down('w');
   await wait(()=>v[3]>impact+4&&v[4]<-1,'reverse away from boundary');
   await page.keyboard.up('w');await page.keyboard.down('s');
   await wait(()=>v[4]===0,'stop after reversing');await page.keyboard.up('s');
   console.log('North post stop',impact,'escape',v[3]);
   const condition=v[13];
   if(!(condition>0&&condition<80))throw Error('no meaningful damage '+condition);
   await key('i');await state('inspect');await shot('condition');
   await key('Escape');await state('','idle');
   await shot('escaped');
   // South street ends in a solid wall. Hit it backwards in the rear camera.
   await key('Escape');await state('pause');await click(575,450);await state('menu');
   await key('q');await state('','idle');await key('r');
   for(let k=0;k<3;k++)await key('c');
   await page.keyboard.down('w');
   await wait(()=>v[3]>150.8&&v[4]===0,'south end wall',65000);
   const rear=v[3];
   await shot('south-wall');
   if(rear>151.10||rear<151||v[3]!==rear||v[4]!==0)throw Error('rear wall penetration '+rear);
   await page.keyboard.up('w');await key('f');await page.keyboard.down('w');
   await wait(()=>v[3]<rear-4&&v[4]>1,'forward away from wall');
   await page.keyboard.up('w');await page.keyboard.down('s');
   await wait(()=>v[4]===0,'stop after escape');await page.keyboard.up('s');
   console.log('South wall stop',rear,'escape',v[3]);
   if(!(v[13]<condition))throw Error('rear bumper unchanged');
   const damaged=v[13];
   v=[];await page.reload();await state('menu');await key('q');await state('','idle');
   if(v[13]!==damaged||v[6]!==0)throw Error('damage save failed');
   await click(103,495);await state('inspect');await shot('saved-dents');
   await key('Escape');await state('','idle');
   await inspectCar();await shot('repair');
   await click(151,596);await wait(()=>v[13]===100,'garage repair');
   v=[];await page.reload();await state('menu');await key('q');await state('','idle');
   if(v[13]!==100||v[6]!==0)throw Error('repair save failed');
   console.log('Condition after front, rear and repair',condition,damaged,v[13]);
 }else if(mode==='family'||mode==='upgrade'){
   if(mode==='upgrade'){
     // One negotiated city job followed by a paid family. Keep the same save.
     await key('q');await state('','idle');await key('p');await state('phone');
     await click(735,150);await wait(()=>v[10],'online');
     await click(626,271);await state('fare','offer');await click(536,515);await state('','pickup');
     await drive(35,6.2);await key('e');await state('','drive');
     await page.waitForTimeout(1400);await drive(-112,6.2);
     await key('e');await state('result');await shot('first-fare');
     if(v[6]<420||v[6]>490||v[8]!==1)throw Error('first settlement');
     v=[];await page.reload();await state('menu');await key('q');await state('','idle');
     await key('p');await state('phone');await click(735,150);await wait(()=>v[10],'online');
     await click(626,459);await state('fare','offer');await click(536,515);await state('','pickup');
     if(v[11]!==650)throw Error('family counteroffer');
     // Back down the straight to the pickup so we arrive facing the venue.
     await key('r');await page.keyboard.down('w');
     await wait(()=>v[3]>33.4,'return to Chai corner',105000);
     await page.keyboard.up('w');await page.keyboard.down('s');
     await wait(()=>v[4]===0,'pickup stop');await page.keyboard.up('s');await key('f');
     // Leave time for all three passengers and crossing traffic.
     await key('e');await state('','drive');await page.waitForTimeout(5300);
   }else if(mode==='family'){
     await key('q');await state('','idle');
     await key('p');await state('phone');
     await click(735,150);await wait(()=>v[10],'online');
     await click(626,459);await state('fare','offer');await shot('family-offer');
     if(v[11]!==600)throw Error('expected family request');
     await click(540,433);await state('','pickup');
     await drive(35,6.2);await key('e');await state('','drive');
     await page.waitForTimeout(1400);
   }
   await shot('family-aboard');await drive(-151,5.72);await key('e');await state('result');await shot('family-receipt');
   const paid=v[6];
   if(mode==='upgrade'){
     if(paid<1070||paid>1210||v[8]!==2||v[9])throw Error('two receipts');
     const resume=async()=>{
       v=[];await page.reload();await state('menu');await key('q');await state('','idle');
     };
     await resume();
     if(v[6]!==paid||v[8]!==2)throw Error('reload before purchase');
     await key('b');await page.keyboard.down('w');
     // The southbound resume point is now on the left kerb. Wait until
     // the nose has cleared the corner before turning into the cross street.
     await wait(()=>v[3]>60.1,'southbound approach',50000);
     await page.keyboard.down('a');
     await wait(()=>v[5]>0&&v[5]<1.69,'turn towards showroom',6000);
     await page.keyboard.up('a');
     await wait(()=>36-v[2]<v[4]*v[4]/12.4+.08*v[4],'reach dealer',10000);
     await page.keyboard.up('w');await page.keyboard.down('s');
     await wait(()=>v[4]===0,'stop at dealer');await page.keyboard.up('s');
     console.log('Showroom arrival',v.slice(2,6));
     if(Math.hypot(36-v[2],69-v[3])>5.5)throw Error('missed shop');
     await key('b');await state('shop');await shot('funded');
     await click(262,529);await wait(()=>v[9],'purchase',4000);await shot('owned');
     if(v[6]!==paid-1050||v[7]!==0)throw Error('debit or automatic switch');
     await resume();
     if(!v[9]||v[6]!==paid-1050||v[7]!==0)throw Error('lost ownership');
     await key('g');await page.keyboard.down('w');
     // Approach from the southbound shoulder and cross toward Gul Garage.
     await wait(()=>v[3]>57,'approach the garage turn',50000);
     await page.keyboard.down('d');
     await page.waitForTimeout(230);
     await page.keyboard.up('d');
     await wait(()=>91-v[3]<v[4]*v[4]/12.4+.16*v[4],'reach garage',50000);
     await page.keyboard.up('w');await page.keyboard.down('s');
     await wait(()=>v[4]===0,'garage stop');await page.keyboard.up('s');
     console.log('Garage arrival',v.slice(2,6));
     if(Math.hypot(v[2]+3,v[3]-91)>5.5)throw Error('missed garage');
     await inspectCar();await shot('both-cars');
     await click(436,518);await wait(()=>v[7]===1,'switch to sedan',5000);
     await resume();
     if(v[7]!==1||v[6]!==paid-1050||!v[9])throw Error('active sedan not saved');
     await key('p');await state('phone');await click(735,150);await wait(()=>v[10],'online');await shot('premium');
     await click(626,459);await state('fare','offer');await shot('comfort');
     if(v[11]!==655)throw Error('missing Comfort offer');
     console.log('Upgrade receipts',paid,'remaining',v[6],'active',v[7],'Comfort',v[11]);
   }else if(mode==='family'){
     if(paid<600||paid>670||v[8]!==1)throw Error('family settlement');
     await click(590,612);await state('','idle');if(v[6]!==paid)throw Error('wrong family payout');
     await key('Escape');await state('pause');
     await click(575,450);await state('menu');
     await key('q');await state('','idle');
     if(v[6]!==paid||v[8]!==1)throw Error('replay changed payment');
   }
 }else{
   await click(529,493);await state('','idle');await shot('streets');
   await click(1130,52);await state('phone');
   await click(735,150);await wait(()=>v[10],'online');
   await shot('requests');
   await click(626,271);await state('fare','offer');await shot('negotiate');
   await click(536,515);await state('','pickup');
   if(v[11]!==420)throw Error('counteroffer');
   await shot('pickup');
   if(mobile){
     await click(1177,320);await state('map');await shot('gps');
   }else{
     await drive(35,6.2);await key('e');await state('','drive');
     await page.waitForTimeout(1400);await drive(-112,6.2);
     await key('e');await state('result');await shot('payment');
     const credits=v[6]; if(credits<420||credits>490)throw Error('payment');
     await key('e');await page.waitForTimeout(1800);if(v[6]!==credits)throw Error('duplicate');
     v=[];await page.reload();await state('menu');await key('q');await state('','idle');
     if(v[6]!==credits||v[8]!==1)throw Error('reload lost payment');
     await key('p');await state('phone');await click(530,646);await state('wallet');await shot('ledger');
     await key('Escape');await key('Escape');await key('m');await state('map');await shot('gps');
     await key('Escape');await key('c');await shot('cockpit');
   }
 }
 if(errors.length)throw Error(errors.slice(0,4));
 console.log('PASS',mode,channel,'samples',frames);
 }catch(e){
  console.error('FAIL',e.message,errors.slice(0,4));process.exitCode=1;
  if(page)await shot('failed').catch(()=>{});
 }finally{if(b)await b.close();server.close()}
});
