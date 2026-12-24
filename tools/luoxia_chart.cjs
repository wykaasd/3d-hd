// Run with Node and Playwright, just like chart.cjs. No external artwork or fonts.
const fs = require('node:fs')
const path = require('node:path')
const { chromium } = require('playwright-core')
const root = path.resolve(__dirname, '..')

async function generate() {
  const layout = JSON.parse(fs.readFileSync(path.join(root, 'luoxia.json'), 'utf8'))
  const browser = await chromium.launch({ channel: 'chrome' })
  try {
    const page = await browser.newPage()
    const png = await page.evaluate(paint, layout)
    fs.writeFileSync(path.join(root, 'art/luoxia.png'), Buffer.from(png.split(',')[1], 'base64'))
  } finally {
    await browser.close()
  }
}

function paint({ routes, plazas, pools }) {
  // Same world-to-paper transform as luoxia/atlas.gd.
  const left = 88, top = -218, scale = 8, size = 1280
  const canvas = document.createElement('canvas')
  canvas.width = canvas.height = size
  const c = canvas.getContext('2d')
  const { sin, cos, PI, min, max, sqrt, hypot, abs } = Math
  let seed = 1309
  const rand = () => (seed = seed * 16807 % 2147483647) / 2147483647
  const clamp = value => min(1, max(0, value))
  function smooth(a, b, value) {
    const f = clamp((value - a)/(b - a))
    return f * f * (3 - 2*f)
  }
  function dot(x, z, r, ink, h = r) {
    c.beginPath()
    c.ellipse(x, z, r, h, 0, 0, PI*2)
    c.fillStyle = ink
    c.fill()
  }
  function trace(points, width, ink) {
    c.beginPath()
    for (const [x,z] of points) c.lineTo(x,z)
    if (width) {
      c.lineWidth = width
      c.strokeStyle = ink
      c.stroke()
    } else {
      c.fillStyle = ink
      c.fill()
    }
  }

  // The hillshade uses the same rolling ridge and two ravines as land.gd.
  function elevation(x, z) {
    const n = -z, rise = smooth(80,201,n)
    const folds = sin(x*.154+n*.048)*cos(n*.143)+.48*cos(x*.32-n*.26)+.18*sin(n*.65+x*.46)
    let h = 35.8*rise+(.75+rise*4.6)*folds
    h += smooth(117,165,n)*min(5.3,max(-6.8,(170-x)*.15))
    h += 7*smooth(122,148,n)*smooth(202,221,x)
    h -= (1-smooth(3,19,hypot(x-152,z+181)))*16
    h -= (1-smooth(4,14,hypot(x-207,z+170)))*9
    h += 8*smooth(183,205,n)*(sin(x*.19)+1)
    return 7.19 + h*smooth(74,83,n)
  }
  const heights = new Float32Array(size*size)
  const paper = c.createImageData(size,size)
  for (let i=0; i<heights.length; i++) {
    heights[i] = elevation(left+i%size/scale, top+Math.floor(i/size)/scale)
  }
  for (let i=0; i<heights.length; i++) {
    const h = heights[i], autumn = smooth(9,43,h)
    const dx = h-(heights[i-1]||h), dz = h-(heights[i-size]||h)
    const light = (dx+dz)*138/sqrt(1+50*(dx*dx+dz*dz))
    const contour = 1-clamp(abs((h/3)-Math.round(h/3))*3/(.006+hypot(dx,dz)*1.4))
    const shade = Math.round(light-contour*29+(rand()-.5)*6)
    paper.data[4*i] = 169+24*autumn+shade
    paper.data[4*i+1] = 174-34*autumn+shade
    paper.data[4*i+2] = 111-12*autumn+shade
    paper.data[4*i+3] = 255
  }
  c.putImageData(paper,0,0)
  c.scale(scale,scale)
  c.translate(-left,-top)
  c.lineJoin = c.lineCap = 'round'
  for (let i=0; i<1400; i++) {
    dot(left+rand()*160,top+rand()*160,.5+rand()*5,i%2?'#3658440b':'#fee3a511')
  }

  // Amber in the lower forest, vermilion on the high ridges, evergreen pines throughout.
  const colors = [
    ['#384f3c','#536c43','#78934f'], ['#5e6c36','#92943e','#bfaf54'],
    ['#9a5e25','#cf892e','#f0b945'], ['#953b24','#cf5923','#f0842f'],
    ['#732e25','#b5321c','#e65024'], ['#632727','#992022','#d1371f']
  ]
  function grove(x,z,r) {
    const hue = clamp((elevation(x,z)-7.19)/35.8 + (rand()-.5)*.3)
    const tint = colors[rand()<.14 ? 0 : 1+Math.round(4*hue)]
    dot(x+.48,z+.59,r*1.12,'#352b1d50',r*.95)
    for (let i=0; i<13; i++) {
      const a = i*2.4, t = r*(i<7?.7:.45)
      dot(x+t*sin(a)-i*.025,z+t*cos(a)-i*.04,r*(.35+rand()*.31),tint[i<7?0:i<11?1:2])
    }
  }
  for (let z=top; z< -73; z+=2.35) {
    for (let x=left; x<left+160; x+=2.35) {
      if (rand()>.42+.17*sin(x*.25-z*.2)+.2*cos(z*.39)) continue
      if (abs(x-139)<6 && abs(z+193)<4) continue
      if (pools.some(([u,v,w,h])=>hypot((u-x)/w,(v-z)/h)<1)) continue
      grove(x+rand()*2,z+rand()*2,.7+rand()*1.45)
    }
  }
  for (const [x,z,w,h] of pools) {
    const gradient = c.createLinearGradient(x,z-h,x,z+h)
    gradient.addColorStop(0,'#305852')
    gradient.addColorStop(1,'#7ab1a0')
    for (const [extra,tint] of [[.63,'#565133'],[.42,'#dec791'],[0,gradient]]) {
      const outline = []
      for (let i=0; i<140; i++) {
        const a = i*PI/70, r = 1+.035*cos(9*a)+.017*sin(15*a)
        outline.push([x+(w+extra)*r*cos(a),z+(h+extra)*r*sin(a)])
      }
      trace(outline,0,tint)
    }
    for (let i=0; i<65; i++) {
      const u=rand()*1.6-.8, v=rand()*1.7-.85
      if (u*u+v*v>.75) continue
      trace([[x+u*w-1,z+v*h],[x+u*w+rand()*1.2,z+v*h]],.15,'#f6edce66')
    }
  }
  for (let i=0; i<18; i++) {
    const x=131.9+rand()*4.2
    trace([[x,-141],[x+.3,-138+rand()]],.25,'#caece2bf')
    dot(x+.3,-137.4+rand()*.48,rand()*.53,'#e6f8e5b0')
  }

  for (const [extra,ink] of [[1.04,'#533c2fbf'],[.53,'#bc8954'],[0,'#f7e6bd']]) {
    for (const route of routes) {
      const tint = !extra && route.kind==='dirt' ? '#eabb7d' : ink
      trace(route.points,route.width+extra,tint)
    }
    for (const [x,z,r] of plazas) dot(x,z,r+extra*.5,ink)
  }
  // Transverse treads and double rails on raised segments.
  function deck([x,z],[u,v],width,kind) {
    const len=hypot(u-x,v-z), r=width*.5, wood=kind==='wood'
    c.save()
    c.translate(x,z)
    c.rotate(Math.atan2(v-z,u-x))
    c.lineCap='butt'
    if (wood) trace([[0,0],[len,0]],width,'#cd9062')
    for (let i=.22; i<len; i+=wood?.7:.88) {
      trace([[i,-r],[i,r]],.12,wood?'#7d4c36':'#aa896a')
    }
    if (kind!=='steps') {
      for (const side of [-r,r]) {
        trace([[0,side],[len,side]],.46,wood?'#663a2a':'#7d7463')
        for (let i=0; i<=len; i+=2) {
          dot(i,side,.39,'#4c3529')
          dot(i,side,.24,'#f7daa0')
        }
      }
    }
    c.restore()
  }
  for (const {kind,points,width} of routes) {
    if (!['wood','arch','steps'].includes(kind)) continue
    for (let i=1; i<points.length; i++) deck(points[i-1],points[i],width,kind)
  }
  deck([210,-160],[210,-165],2.9,'wood')
  deck([210,-174],[210,-179],2.9,'wood')

  // Glazed tile roofs, the old temple wall and the road back into town.
  function roof(x,z,w,h) {
    c.save()
    c.translate(x,z)
    c.fillStyle='#512822'
    c.fillRect(-w*.43,-h*.25,w*.86,h)
    c.fillStyle='#e39344'
    for (let i=-2; i<=2; i++) c.fillRect(w*(i*.16-.045),h*.35,w*.09,h*.32)
    trace([[-w*.5,h*.25],[-w*.36,-h*.54],[w*.36,-h*.54],[w*.5,h*.25],[0,h*.46]],0,'#294647')
    for (let i=-10; i<=10; i++) {
      trace([[w*.035*i,-h*.54],[w*.049*i,h*(.46-.021*abs(i))]],.11,'#9eb3a1')
    }
    trace([[-w*.51,h*.25],[0,h*.46],[w*.51,h*.25]],.24,'#deb777')
    trace([[-w*.4,-h*.58],[w*.4,-h*.58]],.22,'#f9d591')
    c.restore()
  }
  roof(139,-192,12,4.2)
  roof(139,-195,9,3)
  c.fillStyle='#cdae79'
  c.fillRect(152,-163,24,18)
  trace([[162,-145],[152,-145],[152,-163],[176,-163],[176,-145],[166,-145]],.8,'#78392b')
  roof(164,-161,14,4)
  for (const x of [154,174]) {
    c.save()
    c.translate(x,-154)
    c.rotate(PI/2)
    roof(0,0,11,3.8)
    c.restore()
  }
  roof(164,-145,8,2.65)
  roof(148,-99,7,3.8)
  trace([[190,-92],[190,-109]],1.5,'#9b331e')
  trace([[189.6,-92],[189.6,-109]],.62,'#38484a')
  for (let i=0;i<4;i++) roof(190,-101-i*1.23,4.7-i*.73,1.4)
  trace([[left,-70],[left+160,-70]],1.35,'#51594c')
  trace([[left,-70],[left+160,-70]],.65,'#927955')
  trace([[182,-70],[182,-58]],6,'#f1dbb0')
  roof(182,-67,10,3)

  // Mist dies away before the trails. Leave the playable paths unobscured.
  for (let i=0; i<95; i++) {
    const x=left+rand()*160, z=top+rand()*152
    if (x>106 && x<228 && z> -205) continue
    const r=rand()*18+6
    const fog=c.createRadialGradient(x,z,0,x,z,r)
    fog.addColorStop(0,'#f7efd1a8')
    fog.addColorStop(1,'#fff4d500')
    dot(x,z,r,fog)
  }
  for (let i=0; i<54000; i++) {
    c.fillStyle=i%2?'#46391e25':'#fffad336'
    c.fillRect(left+rand()*160,top+rand()*160,.12,.18)
  }
  // Compass rose.
  c.translate(233,-202)
  dot(0,0,7.2,'#3d3023b5')
  dot(0,0,7,'#f5e7c6ef')
  for (let i=0;i<4;i++) {
    trace([[0,-5.8],[-1.15,0],[1.15,0]],0,i===0?'#ae311b':'#4d6255')
    c.rotate(PI*.5)
  }
  dot(0,0,1,'#5e3928')
  return canvas.toDataURL()
}

generate()
