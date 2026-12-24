const fs=require("fs"),path=require("path"),{chromium}=require("playwright")
async function build(){
 const browser=await chromium.launch({channel:'chrome'})
 try{
 const page=await browser.newPage()
 await page.route('http://localhost/',route=>route.fulfill({contentType:'text/html',body:'<html></html>'}))
 await page.goto('http://localhost/')
 const original=fs.readFileSync(path.resolve(__dirname,'../../Qingxi3D/sound.js'),'utf8').replace("buffer.stop(start + duration + .02);","").replace("buffer.start(start, random(0, 2.6));","buffer.start(start, random(0, 2.6)); if(!loop)buffer.stop(start+duration+.02);")
 fs.mkdirSync('audio',{recursive:true})
 for(const [key,duration] of Object.entries({village:42,walk:.4,chime:2,bowl:1.5,paper:.6,tap:.32,wake:1,finish:4.5})){
 const frames=Math.round(duration*24000)
 const source=original.replace('new Engine()','new OfflineAudioContext(2,'+frames+',24000)').replace("context.state !== 'running' || paused","false || paused").replace('const now = context.currentTime, ahead','const now = cursor, ahead').replace('function schedule()', 'let cursor=0;function schedule()').replace(/beatAt = context.currentTime[\s\S]*?setInterval\(schedule,147\);/,key==='village'?'beatAt=.12;birdAt=1;waterAt=.15;breeze(.01,570,.86,.048,0,0,-.45,true);breeze(.01,2250,1.26,.024,0,0,-.13,true);breeze(.01,240,.58,.031,0,0,.53,true);for(cursor=0;cursor<40;cursor+=.147)schedule();':'').replace('output.gain.value = 0;', 'output.gain.value = 1;').replace('return { unlock, play,','return { render:()=>context.startRendering(), unlock, play,')
 const encoded=await page.evaluate(async ([source,key])=>{
 const sound=Function(source.replace('if (!Engine) return;', '').replace('} catch {','} catch (error) {throw error;')+'\nreturn VillageAudio')()
 sound.unlock();sound.play(key)
 const audio=await sound.render(),data=new Int16Array(audio.length*2)
 for(let side=0;side<2;side++){
 const lane=audio.getChannelData(side)
 for(let index=0;index<lane.length;index++)data[2*index+side]=32767*Math.min(1,Math.max(-1,lane[index]*2))*Math.min(1,(lane.length-index)/(key==='village'?47000:500),index/250)
 }
 const bytes=new Uint8Array(data.buffer)
 let value=''
 for(let offset=0;offset<bytes.length;offset+=20000)value+=String.fromCharCode(...bytes.subarray(offset,offset+20000))
 return btoa(value)
 },[source,key])
 const body=Buffer.from(encoded,'base64'),head=Buffer.alloc(44)
 head.write("RIFF");head.writeUInt32LE(36+body.length,4);head.write("WAVEfmt ",8);head.writeUInt32LE(16,16);head.writeUInt16LE(1,20);head.writeUInt16LE(2,22);head.writeUInt32LE(24000,24);head.writeUInt32LE(96000,28);head.writeUInt16LE(4,32);head.writeUInt16LE(16,34);head.write("data",36);head.writeUInt32LE(body.length,40)
 if(!body.some(value=>value))throw Error('silent '+key)
 fs.writeFileSync('audio/'+key+'.wav',Buffer.concat([head,body]));console.log(key,frames)
 }
 }finally{await browser.close()}
}
build()
