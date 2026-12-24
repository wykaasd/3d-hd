const fs = require('node:fs')
const {chromium} = require('playwright')
const city = JSON.parse(fs.readFileSync('layout.json','utf8'))
async function generate(){
 const browser=await chromium.launch({channel:'chrome'})
 try{
  const page=await browser.newPage()
  const images=await page.evaluate(city=>{
   const canvas=document.createElement('canvas')
   canvas.width=2400
   canvas.height=1800
   const brush=canvas.getContext('2d')
   const save=()=>canvas.toDataURL().split(',')[1]
   brush.scale(12,12)
   brush.translate(-75,74)
   brush.lineJoin=brush.lineCap='round'
   function rect(left,depth,width,height,tint){
    brush.fillStyle=tint
    brush.fillRect(left,depth,width,height)
   }
   function circle(left,depth,radius,tint){
    brush.beginPath()
    brush.arc(left,depth,radius,0,Math.PI*2)
    brush.fillStyle=tint
    brush.fill()
   }
   function street(points,extra,tint){
    brush.strokeStyle=tint
    brush.lineWidth=points[0]+extra
    brush.beginPath()
    for(let index=1;index<points.length;index+=2)brush.lineTo(points[index],points[index+1])
    brush.stroke()
   }
   rect(75,-74,200,150,'black')
   for(const [value,extra] of [['#645746',2.4],['#c7996d',.85],['#ffffff',0]]){
    for(const route of city.roads)street(route,extra,value)
    circle(182,2,14.6+extra,value)
    circle(182,-10,11.72+extra,value)
   }
   for(const [left,depth,orientation] of city.houses){
    rect(left-(orientation%2?4.5:5.5),depth-(orientation%2?5.5:4.5),orientation%2?9:11,orientation%2?11:9,'#cccccc')
   }
   rect(99,39,168,14,'#ffedd5')
   rect(99,68,168,5,'white')
   const mask=save()
   let seed=4151
   function random(){seed=seed*16807%2147483647;return seed/2147483647}
   rect(75,-74,200,150,'#b2ad77')
   for(let index=0;index<1200;index++)circle(75+random()*200,-74+random()*150,random()*6,'#687a3d12')
   for(const [tint,width] of [['#8b744b',.8],['#e6c995',.46],['#f3dfb6',-.28]])for(const route of city.roads)street(route,width,tint)
   circle(182,1,15,'#edd7a5')
   circle(182,-10,12,'#edd7a5')
   rect(89,-74,10,150,'#639588')
   rect(99,41,176,10,'#639588')
   rect(99,72,176,4,'#639588')
   rect(76,.7,27,4.6,'#eddaab')
   for(const left of city.bridges){
    rect(left-2.7,40,5.4,12,'#886749')
    rect(left-2.3,40,4.6,12,'#ccab7d')
    for(let index=0;index<12;index++)rect(left-2.2,40+index,4.4,.1,'#835f46')
   }
   function roof(left,depth,width,height,tint,angle){
    brush.save();brush.translate(left,depth);brush.rotate(angle*Math.PI/2)
    rect(-width/2+.42,-height/2+.57,width,height,'#40302166')
    rect(-width/2,-height/2,width,height,tint)
    rect(-width/2,0,width,height*.5,'#23160655')
    for(let column=0;column<width;column+=.43)rect(column-width/2,-height/2,.087,height,'#f2dc9a66')
    rect(-width/2-.25,-.17,width+.5,.34,'#daa663');brush.restore()
   }
   for(const [left,depth,orientation,type] of city.houses)roof(left,depth,city.widths[type],6,['#486156','#874733','#415461','#705d43'][type],orientation)
   for(const [left,depth,orientation] of city.gates)roof(left,depth,9,3,'#814738',orientation)
   for(const [left,depth,orientation] of city.stalls)roof(left,depth,3.3,1.65,'#ad6135',orientation)
   for(const [left,depth,type] of city.trees){
    for(let index=0;index<12;index++)circle(left+random()*3-1.5,depth+random()*3-1.5,.5+random(),type?['#617745','#819050'][index%2]:['#aa502a','#bc742a'][index%2])
   }
   for(let tier=0;tier<7;tier++)roof(182,-9-tier*1.48,14-tier*1.14,2.55,'#345956',0)
   for(let index=0;index<50000;index++)rect(75+random()*200,-74+random()*150,.13,.08,'#40342728')
   const thumb=document.createElement('canvas')
   thumb.width=1200;thumb.height=900;thumb.getContext('2d').drawImage(canvas,0,0,1200,900)
   return [mask,thumb.toDataURL().split(',')[1]]
  },city)
  for(const [index,name] of ['ways','qinghe'].entries())fs.writeFileSync('art/'+name+'.png',Buffer.from(images[index],'base64'))
 }finally{await browser.close()}
}
generate()
