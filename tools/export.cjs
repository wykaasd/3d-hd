const fs=require('fs'),path=require('path'),{chromium}=require('playwright')
const root=path.resolve(__dirname,'..'),original=path.resolve(root,'../Qingxi3D')
const read=name=>fs.readFileSync(path.join(original,name),'utf8')
function save(name,data){
 const target=path.join(root,name)
 fs.mkdirSync(path.dirname(target),{recursive:true})
 fs.writeFileSync(target,data)
}
async function main(){
 const browser=await chromium.launch({channel:'chrome',headless:true})
 try{
 const page=await browser.newPage()
 page.on('pageerror',error=>console.error(error))
 await page.exposeFunction('sendImage',(name,value)=>save('art/'+name+'.png',Buffer.from(value.split(',')[1],'base64')))
 await page.exposeFunction('sendData',(name,value)=>save(name+'.json',JSON.stringify(value,(_,entry)=>typeof entry==='number'?Math.round(entry*100000)/100000:entry)))
 await page.addScriptTag({content:read('assets/three.min.js')})
 const loadSource=['kit','home','bridge','land','road','motion','hero-head','hero','folk-art','fauna','life','walk','atlas-village','atlas-world','atlas-places','atlas-hero','bag-art','inventory','map'].map(name=>read(name+'.js')).join('\n')
 .replace('meal,pack,house}', 'meal,pack,house,wheel,petals,smokeSources}')
 .replace('const motion=autumnWeather(world,wheelCenter.position);','const motion=()=>{};')
 .replace(/const pavilion=placeGroup[\s\S]*?const actors=\[\];/,'const actors=[];')
 .replace('grain.userData.noShadow=true','grain.userData.wind=true;grain.userData.noShadow=true')
 .replace('people,nearest,step,talk,reset','people,nearest,step,talk,reset,creatures')
 .replace('return {draw}\n}', 'return {draw,scene,styles,pack,steelBlade,woodenBlade}\n}')
 .replace(/const renderer=new THREE.WebGLRenderer[^\n]*\n[^\n]*\n[^\n]*/,'const renderer={render(){}};')
 .replace('const memory=\'qingxi.inventory.v1\'','return library;const memory=\'qingxi.inventory.v1\'')
 .replace("const modal=find('bag'),stage=find('stage'),model=find('model'),slots=find('slots'),tabs=find('tabs');","")
 .replace('return {draw}\n}', 'return {draw,base}\n}')
 await page.addScriptTag({content:loadSource})
 const assets={}
 for(const id of ['pack','food','flowers','maple','willow','camphor','bamboo','wood','plaster','thatch','stone','county','prefecture','kingdom','tiannan','road','valley']){
 const data=fs.readFileSync(path.join(original,'assets',id+'.webp'))
 save('art/'+id+'.webp',data)
 assets[id]='data:image/webp;base64,'+data.toString('base64')
 }
 await page.evaluate(async sources=>{
 const art={}
 for(const [id,src] of Object.entries(sources)){
 const image=new Image();image.src=src;await image.decode();art[id]=image
 }
 const send=(name,canvas)=>sendImage(name,canvas.toDataURL())
 const world=new THREE.Scene(),kit=makeTools(world,art),land=landscape(world,art,kit)
 const roads=buildRoad(world,art,kit)
 const life=villageLife(kit)
 const actors=life.creatures.map(({kind,height,speed,route,dir,name,words})=>({kind,height,speed,route,dir,name:name||'',words:words||[]}))
 for(const actor of roads.actors){
 const {kind,name,height,x:left,z:depth,pace:speed,range,words}=actor
 actors.push({kind,name,height,speed,words,dir:'right',route:speed?[[left,depth,0],[left+range,depth,.5],[left-range,depth,.5]]:[[left,depth,0]],outside:true})
 }
 const library=createInventory({},()=>{})
 const pages=makeAtlasPages(art)
 pages.push(pages.outside)
 const maps=pages.map(({title,width,height,regions})=>({title,width,height,regions:regions.map(({name,points,center,note,flag})=>({name,points,center,note,flag}))}))
 await sendData('journey',{actors,library,maps,blocks:villageObstacles,smoke:land.smokeSources.map(point=>point.toArray())})
 await send('village',paintVillageAtlas());await send('lane',roadSheet())
 await send('mini',villageChart(paint(552,330,()=>{})).base)
 for(const id of Object.keys(library))if(!['pack','food'].includes(id))await send(id,itemArt(id))
 const ignore=new Set([...life.creatures.map(actor=>actor.shadow),...roads.actors.map(actor=>actor.foot)])
 world.updateMatrixWorld(true)
 const textures=new Map(Object.entries(art).map(([id,img])=>[img,id+'.webp']))
 const groups=[],geometry={},materials={},tasks=[]
 function record(mesh,category,avatar=false){
 const shape=mesh.geometry,mat=mesh.material,attr=shape.attributes,key=String(shape.id),material=String(mat.id)
 if(!attr.position.count)return
 if(!geometry[key]){
 if(!attr.normal)shape.computeVertexNormals()
 geometry[key]={points:Array.from(attr.position.array),normals:Array.from(attr.normal.array),uv:Array.from(attr.uv?.array||[]),colors:Array.from(attr.color?.array||[]),index:Array.from(shape.index?.array||[])}
 }
 if(!materials[material]){
 const image=mat.map?.image
 if(image&&!textures.has(image)){
 const name='map_'+textures.size
 textures.set(image,name+'.png');tasks.push(send(name,image))
 }
 materials[material]={image:textures.get(image)||'',color:mat.color.getHexString(),alpha:mat.alphaTest,opacity:mat.opacity,repeat:mat.map?.repeat.toArray()||[1,1],flat:!!mat.isMeshBasicMaterial,wind:!!mat.userData.wind,avatar}
 }
 const rows=[],matrix=new THREE.Matrix4(),color=new THREE.Color()
 for(let slot=0;slot<(mesh.count||1);slot++){
 if(mesh.isInstancedMesh){mesh.getMatrixAt(slot,matrix);matrix.premultiply(mesh.matrixWorld);mesh.getColorAt(slot,color)}
 else matrix.copy(mesh.matrixWorld)
 if(category==='Mill')matrix.setPosition(new THREE.Vector3().setFromMatrixPosition(matrix).sub(new THREE.Vector3(.83,1.08,-1.68)))
 const elements=matrix.elements
 rows.push([elements[0],elements[1],elements[2],elements[4],elements[5],elements[6],elements[8],elements[9],elements[10],elements[12],elements[13],elements[14],color.getHexString()])
 }
 groups.push({key,material,rows,category,shadow:mesh.castShadow})
 }
 world.traverse(mesh=>{
 if(!mesh.isMesh||ignore.has(mesh))return
 let category='Village'
 for(let parent=mesh;parent;parent=parent.parent){
 if(parent===land.wheel)category='Mill'
 if(parent===land.house.cover)category='Roof'
 if(parent===land.house.interior)category='Home'
 }
 record(mesh,category)
 })
 await Promise.all(tasks)
 await sendData('tools/geometry',{groups,geometry,materials})
 groups.length=0
 for(const key of Object.keys(geometry))delete geometry[key]
 const avatar=makeAtlasHero(document.createElement('canvas'))
 avatar.draw(0,true,'jade','wood')
 avatar.scene.updateMatrixWorld(true)
 const parts=new Map([[avatar.pack.group,'pack'],[avatar.steelBlade,'sword'],[avatar.woodenBlade,'wood']])
 for(const [style,object] of Object.entries(avatar.styles))for(const group of object.groups)parts.set(group,style)
 avatar.scene.traverse(mesh=>{
 if(!mesh.isMesh)return
 let category='base'
 for(let parent=mesh;parent;parent=parent.parent)if(parts.has(parent))category=parts.get(parent)
 record(mesh,category,true)
 })
 await sendData('tools/avatar',{groups,geometry,materials})
 const dirs=['front','frontRight','right','backRight','back','backLeft','left','frontLeft']
 for(const outfit of ['linen','jade','ember'])for(const weapon of ['none','wood','sword'])for(const hasPack of [false,true]){
 const frame=paint(156,128,()=>{}),brush=frame.getContext('2d')
 const sheet=paint(3120,1024,context=>{
 for(const [index,pose] of dirs.entries())for(let col=0;col<20;col++){
 brush.clearRect(0,0,156,128)
 drawHero(brush,{pose,phase:col<4?0:(col-4)%8/8,stride:col<4?0:1,run:col>=12?1:0,time:col*.18,reach:0,outfit,weapon,hasPack,stage:hasPack?2:0,kick:0,brake:0,moving:col>=4,gait:col>=12?'run':col<4?'idle':'walk'},art.pack)
 context.drawImage(frame,col*156,index*128)
 }
 })
 await send([outfit,weapon,+hasPack].join('_'),sheet)
 }
 for(const kind of new Set(actors.map(actor=>actor.kind))){
 const person=actors.some(actor=>actor.kind===kind&&actor.name),width=person?64:96
 const sheet=paint(width*8,72*16,context=>{
 for(const [index,dir] of ['front','right','back','left'].entries())for(let mode=0;mode<4;mode++)for(let col=0;col<8;col++){
 const pose={dir,time:col*.15,phase:col/8,grazing:mode===2,cut:mode===2?(1-Math.cos(col*.785))*.5:0,walking:mode===1,talking:mode===3}
 const sprite=paint(width,72,brush=>(person?drawResident:drawAnimal)(brush,kind,pose))
 context.drawImage(sprite,col*width,(index*4+mode)*72)
 }
 })
 await send(kind,sheet)
 }
 },assets)
 console.log('Scene and character conversion complete')
 }finally{await browser.close()}
}
main().catch(error=>{console.error(error);process.exitCode=1})
