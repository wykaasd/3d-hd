// Run with Node.js and @napi-rs/canvas 1.2 (npm install --no-save @napi-rs/canvas).
// The ground shader samples the red channel at 12 px/m. The atlas and map pin use 6 px/m.
const { createCanvas, loadImage } = require('@napi-rs/canvas')
const fs = require('node:fs')
const path = require('node:path')
const root = path.resolve(__dirname, '..')
const art = name => path.join(root, 'art', name)
const city = JSON.parse(fs.readFileSync(path.join(root, 'layout.json'), 'utf8'))
const { sin, cos, PI, min, max, floor, hypot, abs, round } = Math
const scale = 12, width = 2400, height = 1800, left = 75, top = -74
const canvas = createCanvas(width, height), c = canvas.getContext('2d')
c.scale(scale, scale)
c.translate(-left, -top)
c.lineJoin = c.lineCap = 'round'
let seed = 4151
const rand = () => (seed = seed * 16807 % 2147483647) / 2147483647
const range = (a,b) => a + (b-a)*rand()
const choose = list => list[floor(rand()*list.length)]
const clamp = t => min(1,max(0,t))
const lerp = (a,b,t) => a+(b-a)*t
const smooth = t => t*t*(3-2*t)
const samples = (n,f) => Array.from({length:n+1},(_,i)=>f(i/n,i))
const noiseTable = Float32Array.from({length:65536},rand)
const value = (a,b) => noiseTable[(a&255) + ((b&255)<<8)]
function noise(x,z) {
  const a=floor(x), b=floor(z), t=smooth(x-a)
  return lerp(lerp(value(a,b),value(a+1,b),t),lerp(value(a,b+1),value(a+1,b+1),t),smooth(z-b))
}
function dot(x,z,r,ink,h=r) {
  c.beginPath()
  c.ellipse(x,z,r,h,0,0,2*PI)
  c.fillStyle=ink
  c.fill()
}
function pathLine(points) {
  c.beginPath()
  for (const p of points) c.lineTo(...p)
}
function stroke(ink,size) {
  c.strokeStyle=ink
  c.lineWidth=size
  c.stroke()
}
function line(points,ink,size) {
  pathLine(points)
  stroke(ink,size)
}
function shape(points,ink,edge,size=.14) {
  pathLine(points)
  c.closePath()
  c.fillStyle=ink
  c.fill()
  if (edge) stroke(edge,size)
}
function box(x,z,w,h,ink) {
  c.fillStyle=ink
  c.fillRect(x,z,w,h)
}
function local(x,z,angle,paint) {
  c.save()
  c.translate(x,z)
  c.rotate(angle)
  paint()
  c.restore()
}
function haze(x,z,r,h,ink) {
  local(x,z,0,()=>{
    c.scale(r,h)
    const grad=c.createRadialGradient(0,0,0,0,0,1)
    grad.addColorStop(0,ink)
    grad.addColorStop(1,ink.slice(0,7)+'00')
    dot(0,0,1,grad)
  })
}

// A cubic Bézier with the same endpoint tangents as each uniform Catmull–Rom segment.
// Clamping the two outer control points also handles simple two-point streets.
function street([w,...p],extra,ink) {
  c.beginPath()
  c.moveTo(p[0],p[1])
  for (let i=0;i+3<p.length;i+=2) {
    const a=max(i-2,0), d=min(i+4,p.length-2)
    c.bezierCurveTo(p[i]+(p[i+2]-p[a])/6, p[i+1]+(p[i+3]-p[a+1])/6,
      p[i+2]-(p[d]-p[i])/6, p[i+3]-(p[d+1]-p[i+1])/6, p[i+2],p[i+3])
  }
  stroke(ink,w+extra)
}
function paving() {
  box(left,top,200,150,'#000')
  // A compact apron and a doorstep facing out onto the street for each shop.
  for (const [x,z,turn,kind] of city.houses) local(x,z,-turn*PI/2,()=>{
    const w=city.widths[kind]
    box(-w/2-.35,-2.95,w+.7,6.25,'#a7a7a7')
    box(-w/2,2.2,w,1.57,'#c6c6c6')
    box(-1.39,3.65,2.78,1.11,'#b8b8b8')
  })
  c.save()
  c.globalCompositeOperation='lighten'
  for (const [extra,ink] of [[1.65,'#333'],[.91,'#676767'],[.43,'#b4b4b4'],[0,'#fff']]) {
    street([4.24,75,3,98,3],extra,ink)
    for (const road of city.roads) street(road,extra,ink)
    for (const [x,z,rx,rz] of city.plazas) dot(x,z,rx+extra/2,ink,rz+extra/2)
  }
  c.restore()
  return c.getImageData(0,0,width,height).data
}
function at(knots,q,i=1) {
  if (q<=knots[0][0]) return knots[0][i]
  for (let j=1;j<knots.length;j++) {
    const a=knots[j-1], b=knots[j]
    if (q<=b[0]) return lerp(a[i],b[i],smooth((q-a[0])/(b[0]-a[0])))
  }
  return knots.at(-1)[i]
}
const river = x => at(city.river,x)
const half = x => at(city.river,x,2)
const west = z => at(city.westRiver,z)
const breadth = z => at(city.westRiver,z,2)
const shore = x => at(city.shore,x)
function bank(x,z) {
  const wx=west(z), dx=abs(x-wx)-breadth(z)
  return x<=wx ? dx : min(abs(z-river(x))-half(x),dx,shore(x)-z)
}

// Paint continuous washes first, so intersecting streets and merging waterways
// have one shared edge. The shoreline is independent of the paving texture.
function landscape(mask) {
  const base=c.createImageData(width,height), data=base.data
  const xs=samples(width,i=>left+i*200)
  const channel=xs.map(river), span=xs.map(half), beach=xs.map(shore)
  for (let j=0;j<height;j++) {
    const z=top+j/scale, wx=west(z), wz=breadth(z)
    for (let i=0;i<width;i++) {
      const x=xs[i], p=(j*width+i)*4
      const grain=rand()-.5, fleck=noise(x*3,z*3)-.5
      const mottling=noise(x*.39,z*.39)-.5, wash=noise(x*.128,z*.128)-.5
      const dx=abs(x-wx)-wz
      const dist=x<=wx ? dx : min(abs(z-channel[i])-span[i],dx,beach[i]-z)
      const d=dist+.15*fleck+.16*mottling+.07*grain
      let r,g,b
      if (d<0) {
        const ripple=noise(x*.73,z*5+sin(x*1.5))-.5
        const shallow=clamp(1+d/3.6), shade=clamp(1+d/.9)
        const reflection=clamp(1+(dist+ripple*.29)/3)*(x<wx+wz?12:z<channel[i]||z>beach[i]?42:5)
        let light=ripple*33+grain*20+fleck*10+wash*37+mottling*23+shallow*34-shade*68-reflection
        if (d>-.18 || abs(d+.57+.2*mottling)<.055 || abs(d+1.08-.26*wash)<.042) light+=62
        r=58+light+shallow*19
        g=121+light
        b=121+light-shallow*8
      } else {
        const slope=clamp((-z-22)/31)+clamp((x-258)/13)+clamp((wx+7-x)/10)
        const grass=grain*25+wash*72+fleck*37+mottling*50-slope*24
        r=146+grass
        g=150+grass*.83
        b=89+grass*.58
        const cover=clamp(mask[p]/255+(.18*fleck+.22*mottling)*min(1,mask[p]*.02))
        if (cover>.01) {
          const row=z*1.39+.14*mottling+.07*fleck
          const col=x*.72+value(floor(row),4)*2+.17*mottling+.05*fleck
          const joint=min(abs(row-round(row)),abs(col-round(col))*1.8)
          const tone=grain*19+fleck*10+wash*21+mottling*28+value(floor(col),floor(row))*18
            -(joint<.068?38:joint<.14?-9:0)-40*(1-cover)
          r=lerp(r,224+tone,cover)
          g=lerp(g,198+tone,cover)
          b=lerp(b,154+tone,cover)
        }
        if (d<.88) {
          const stone=grain*41+fleck*44+wash*19+mottling*29+(d<.49?-52:d<.62?-88:16)
          r=208+stone
          g=183+stone
          b=141+stone
        }
      }
      data[p]=r; data[p+1]=g; data[p+2]=b; data[p+3]=255
    }
  }
  c.putImageData(base,0,0)
}

// Dry-brush facets on the crags, rounded scree and small tufts along the stream.
function rock(x,z,r,h) {
  const ridge=range(-.5,.4)
  const p=(u,v)=>[x+u*r,z-v*h]
  const a=p(-1,0), b=p(-.77,range(.29,.61)), d=p(ridge-.22,.9), e=p(ridge,1)
  const f=p(.54,.8), g=p(range(.63,1),.49), k=p(1,.035), foot=p(.12,-.13)
  const fold=p(ridge*.45,.52), ledge=p(-.57,.04)
  dot(x+r*.28,z,r*1.13,'#31271a55',r*.27)
  shape([a,b,d,e,f,g,k,foot],choose(['#8e8870','#928371','#888473']),'#494838',.19)
  shape([a,b,d,e,fold,ledge],'#c5b08c')
  shape([g,k,foot,f],'#57544a')
  shape([f,fold,ledge,foot,p(.26,.18)],'#675d54')
  shape([a,b,d,fold,ledge],'#f6dfb846')
  line([b,d,e,f],'#f1dbb0',.15)
  line([a,ledge,fold,e],'#4b4035a3',.13)
  for (let i=0;i<r*4;i++) {
    const u=range(-.7,.64), t=range(.04,.54)
    line([p(u,t),p(lerp(u,ridge,.22),t+range(.08,.26))],u<ridge?'#5c493854':'#e7d5ae5e',range(.03,.17))
  }
}
function herbs(x,z,r) {
  dot(x,z,r,'#443d2460',r*.47)
  for (let i=0;i<9;i++) {
    const a=rand()*PI, w=range(.4,1.24)*r
    const ink=choose(['#3d553a','#646f37','#9b9b46','#ccaf54','#4d643f'])
    shape([[x-.16*r,z],[x+cos(a)*w,z-sin(a)*w],[x+.22*r,z+.15*r]],ink)
  }
  if (rand()<.32) dot(x+r*.16,z-r*.62,.15,choose(['#f5d084','#df672c','#fff4cc']))
}
function details(mask) {
  const road=(x,z)=> mask[4*(floor((x-left)*scale)+width*floor((z-top)*scale))] || 0
  for (let i=0;i<52000;i++) {
    const x=range(75,275), z=range(-74,76)
    const d=bank(x,z)
    if (d<-.4) {
      const w=range(.09,1.42), t=range(-.09,.09)
      line([[x-w/2,z],[x,z+t],[x+w/2,z]],choose(['#f3ffdf58','#dff7e454','#0f3e4961','#ffeebb7b']),range(.04,.14))
      if (rand()<.045) dot(x,z,.17,'#f6c262',.074)
    } else if (d<.66 && rand()<.39 && !road(x,z)) {
      rock(x,z,range(.4,1.14),range(.23,.68))
    } else if (!road(x,z) && d>.69) {
      if (rand()<.14) herbs(x,z,range(.26,.94))
      else dot(x,z,range(.12,.4),choose(['#fff6b934','#6033133a','#293b233a']),range(.04,.19))
    } else if (rand()<.14) {
      dot(x,z,range(.09,.31),choose(['#96634164','#e79535ae','#ffecb1']),range(.05,.16))
    }
  }
  const outcrop=[]
  for (let i=0;i<5600;i++) {
    const x=range(73,278), z=range(-77,75)
    if (x>west(z) && x<265 && z> -53 && !(z< -28 && noise(x*.067,z*.074)>.63)) continue
    const r=range(1.35,5.71)
    if (abs(z-3)<8 || bank(x,z)<r*.72 || road(x,z)) continue
    if (samples(8,t=>road(x+cos(t*PI*2)*r,z-r*.45+sin(t*PI*2)*r*.69)).some(Boolean)) continue
    if (city.houses.some(h=>hypot(h[0]-x,h[1]-z)<r+4.5)) continue
    if (noise(x*.084,z*.084)<.5 && x>west(z) && x<270 && z>-68) continue
    outcrop.push([x,z,r,r*range(.65,1.8)])
  }
  for (const [x,z,r,h] of outcrop.sort((a,b)=>a[1]-b[1])) {
    rock(x,z,r,h)
    if (rand()<.7) herbs(x,z-h*.86,r*.39)
  }
  // The two stone flights on the road to the mountain pass.
  for (const [x,z,u,v] of [[186.8,-26.6,183.5,-34.2],[182.4,-35.2,177.95,-43.2]]) {
    local(x,z,Math.atan2(v-z,u-x),()=>{
      const length=hypot(u-x,v-z)
      box(0,-1.85,length,3.7,'#dbbe93')
      for (let t=0;t<length;t+=.55) {
        line([[t,-1.79],[t,1.79]],'#745443ba',.17)
        line([[t+.18,-1.79],[t+.18,1.79]],'#ffedc4',.14)
      }
      for (const s of [-1.82,1.82]) line([[0,s],[length,s]],'#6e5f4eb8',.21)
    })
  }
}
function quays() {
  // Coursed river stone, interrupted at the bridge abutments.
  for (const side of [-1,1]) {
    const edge=x=>river(x)+side*half(x)
    for (let x=107;x<265;x+=1.39) {
      if (city.bridges.some(b=>abs(b-x-.695)<3.3) || noise(x*.12,side)<.25) continue
      const z=edge(x)
      if (x-west(z)<breadth(z)+1) continue
      const at=(u,h)=>[x+u,edge(x+u)+h*side]
      shape([at(0,-.26),at(1.39,-.26),at(1.39,.57),at(0,.57)],choose(['#968774','#a18d71','#b4a18b']),ink,.1)
      line([at(0,.39),at(1.39,.39)],'#ead6aa',.24)
      line([at(0,-.45),at(1.39,-.45)],'#103d43a6',.29)
      if (side<0) {
        line([at(0,.91),at(1.39,.91)],'#72412c',.21)
        dot(...at(0,.81),.28,'#513c30')
        dot(...at(0,.94),.195,'#e7cc9d')
      }
    }
  }
  for (let i=0;i<300;i++) {
    const z=range(-73,76), s=rand()>.5?1:-1
    const x=west(z)+s*(breadth(z)-range(.4,1.9))
    const r=range(.68,1.35)
    if (abs(z-3)<4 || (s>0 && min(abs(z-river(x))-half(x),shore(x)-z)<2)) continue
    if (s<0 || rand()<.2) rock(x,z,r,r*range(.49,.91))
    line([[x+.2*s,z+.11],[x-r*.49*s,z+.19],[x-r*s,z+.13]],'#deefdcad',.16)
  }
}
function lamp(x,z,r=.32) {
  line([[x,z-r*1.7],[x,z+r*1.8]],'#4d2f1e',.12)
  dot(x,z,r*1.18,'#7d2815',r*1.4)
  dot(x,z,r,'#e65022',r*1.21)
  dot(x-r*.26,z-r*.22,r*.52,'#ffc75c',r*.83)
}
function bridge(x,z,length,angle) {
  local(x,z,angle,()=>{
    c.scale(1,x===182?1.1:x===94?1:.91)
    const r=length/2+.57
    const bow=t=>-1.23*(1-t*t/r/r)*cos(angle)
    const p=(t,s)=>[t,s+bow(t)]
    const arc=s=>samples(24,t=>p(lerp(-r,r,t),s))
    c.lineCap='butt'
    line(arc(.22),'#16373a60',6.38)
    line(arc(.36),'#16373a80',5.42)
    c.lineCap='round'
    const shade=c.createLinearGradient(-r,0,r,0)
    shade.addColorStop(0,'#ac8d6c')
    shade.addColorStop(.45,'#ffebc2')
    shade.addColorStop(1,'#b59877')
    shape([...arc(-2.48),...arc(2.48).reverse()],shade,'#645143',.36)
    const n=round(r*3.1)
    for (let i=0;i<n;i++) {
      const t=lerp(-r,r,i/n)
      line([p(t,-2.31),p(t,2.31)],'#8e735b',.16)
      line([p(t+.16,-2.3),p(t+.16,2.3)],'#f7e3b9',.15)
      line([p(t,i%2?1:-1),p(t+r*2/n,i%2?1:-1)],'#7454358c',.12)
    }
    for (const s of [-2.4,2.4]) {
      line(arc(s),'#66533f',.74)
      line(arc(s-.15),'#d3c0a0',.31)
      for (let i=0;i<=8;i++) {
        const [u,v]=p(lerp(-r,r,i/8),s)
        dot(u,v,.44,'#564538')
        dot(u-.06,v-.12,.3,'#fff2d0')
        if (i%8===0) lamp(u,v-.14,.35)
      }
    }
  })
  if (x===235) local(x,z,0,()=>{
    for (const s of [-1,1]) {
      line([[s*2.05,-5.1],[s*2.05,5.1]],'#913219',.52)
      for (const v of [-4.8,4.8]) lamp(s*2.44,v,.34)
    }
    roof(projection(1),10.35,6.04,.7,0,.87)
  })
}
function boat(x,z,angle) {
  local(x,z,angle,()=>{
    for (const s of [-1,1]) {
      for (let i=0;i<4;i++) {
        const v=s*range(1.21,1.64)
        line([[3.26,0],[1.61,v],[-2.8,v*1.1],[-range(3.9,5.8),v*1.4]],'#f1f9e787',.1)
      }
    }
    dot(.28,.31,3.42,'#213e3ba6',1.1)
    shape([[-3.59,0],[-2.54,-.94],[1.81,-.94],[3.61,0],[2.09,.91],[-2.55,.89]],'#482f22','#e9b973',.16)
    line([[-3.73,1.7],[-1.52,.26]],'#ebcf9a',.16)
    box(-1.88,-.82,3.1,1.61,'#cf9b57')
    for (let u=-1.88;u<1.43;u+=.55) {
      line([[u,-.92],[u,.9]],'#583624',.15)
      line([[u+.13,-.78],[u+.13,.36]],'#ffeac4',.12)
    }
    lamp(1.47,.22,.24)
  })
}
function jetty(x,z) {
  local(x,z,0,()=>{
    box(-2.36,-2.6,4.96,5.52,'#4e382b')
    for (let j=-5;j<5;j++) {
      box(-2.37,j*.5,4.72,.42,j%2?'#a36b44':'#b37c49')
      box(-2.37,j*.5,4.72,.07,'#e9b274')
    }
    for (const u of [-2.25,2.25]) for (const v of [-2,0,2]) {
      dot(u,v,.27,'#482f22')
      dot(u,v-.08,.16,'#ffe3a4')
    }
  })
}

// Plan coordinates rotate exactly as in Godot. Elevation alone projects upwards on paper.
function projection(turn) {
  const a=turn*PI/2
  return (u,v,y=0)=>[u*cos(a)+v*sin(a),v*cos(a)-u*sin(a)-y]
}
const ink='#352b26', brass='#e6b468'
const tile=[
  ['#353e43','#727d7d','#a5a597'],['#393339','#7a6b63','#b09575'],
  ['#26383d','#587577','#a0afa2'],['#383535','#656461','#a69b86']
]
function roof(p,w,d,y,kind,rise=1.25) {
  const [dark,mid,light]=tile[kind]
  const half=w/2
  const at=(u,t)=>p(u*half,d*t/2,y+rise*(1-abs(t))**1.36+(.22+.42*abs(t))*u**4)
  for (const s of [-1,1].sort((a,b)=>at(0,a)[1]-at(0,b)[1])) {
    const edge=samples(30,t=>at(2*t-1,s))
    const ridge=samples(24,t=>at(1-2*t,0))
    shape([...edge,...ridge],dark,ink,.29)
    const n=round(w*2.95)
    for (let j=0;j<=n;j++) {
      const u=j*2/n-1
      line(samples(6,t=>at(u,s*t)),rand()<.18?light:mid,range(.09,.17))
      dot(...at(u,s),.13,ink)
    }
    for (const t of [.25,.5,.75]) line(samples(12,u=>at(2*u-1,s*t)),'#0a1a2357',.08)
    line(edge,'#242123',.33)
    line(edge.map(([x,z])=>[x,z+.14]),'#ad6e47',.12)
    for (const u of [-1,1]) {
      const hip=samples(10,t=>at(u,s*t))
      line(hip,ink,.31)
      line(hip,light,.14)
      const [x,z]=at(u,s)
      line([[x,z],[x+.19*u,z-.43]],ink,.17)
      dot(x+.19*u,z-.45,.105,brass)
    }
  }
  const crest=samples(24,t=>at(2*t-1,0))
  line(crest,ink,.54)
  line(crest.map(([x,z])=>[x,z-.11]),light,.23)
  for (const u of [-1,1]) {
    const [x,z]=at(u,0)
    line([[x,z],[x,z-.42]],ink,.31)
    dot(x,z-.46,.15,'#edca88')
  }
}
function house(turn,kind,index) {
  const p=projection(turn), w=city.widths[kind]/2, d=2.71
  const floors=kind===1||kind===2?2:1, y=2.08*floors
  const wood=['#794331','#a43924','#315854','#754932'][kind]
  const quad=(a,b,lo,hi)=>[p(...a,lo),p(...b,lo),p(...b,hi),p(...a,hi)]
  const shadow=[p(-w,-d),p(w,-d),p(w,d),p(-w,d)].map(([u,v])=>[u+1.1,v+.6])
  haze(1.28,1,w*1.77,d*1.88,'#4b2e16b7')
  shape(shadow,'#40301a7c','#392d203d',.9)
  const side=p(w,0)[1]>0?w:-w, front=p(0,d)[1]>=0?d:-d
  shape(quad([side,-d],[side,d],0,y),'#ecdbb8',ink,.2)
  shape([p(side,-d,y),p(side,0,y+1.5),p(side,d,y)],'#eddaae',ink)
  for (const z of [-d+.6,d-.6]) line([p(side,z),p(side,z,y)],wood,.2)
  shape(quad([side,-.52],[side,.52],y-.97,y-.32),'#4a3931',ink)
  for (let j=-2;j<=2;j++) {
    line([p(side,j*.16,y-.96),p(side,j*.16,y-.33)],brass,.06)
  }
  line([p(side,-d,.24),p(side,d,.24)],'#6b5c4f',.37)
  line([p(side,-d,y-.22),p(side,d,y-.22)],'#694b38',.14)
  shape(quad([-w,front],[w,front],0,y),front>0?wood:'#dfcfaa',ink,.25)
  for (let level=0;level<floors;level++) {
    const h=level*2.08
    for (let i=0;i<5;i++) {
      const a=lerp(-w,w,i/5), b=lerp(-w,w,(i+1)/5)
      const door=level===0 && i===2 && front>0
      if (front>0 || i%2) {
        shape(quad([a+.09,front],[b-.09,front],door?.12:h+.41,h+1.76),door?ink:choose(['#c88745','#edb566','#f6cf80','#986038']),ink,.16)
        for (let j=1;j<4;j++) {
          const u=lerp(a,b,j/4)
          line([p(u,front,h+.41),p(u,front,h+1.76)],ink,.09)
        }
        line([p(a,front,h+1.02),p(b,front,h+1.02)],ink,.1)
      }
      line([p(a,front,0),p(a,front,y)],wood,.18)
    }
    line([p(-w,front,h+.15),p(w,front,h+.15)],ink,.24)
    if (level) line([p(-w,front,h+.25),p(w,front,h+.25)],brass,.12)
  }
  if (front>0) {
    for (let j=0;j<3;j++) line([p(-1.24,d+.26*j),p(1.24,d+.26*j)],j%2?'#b6a283':'#dfccaa',.26)
    for (const s of [-1,1]) lamp(...p(s*(w-.37),d+.23,1.04),.34)
    if (floors===2) {
      line([p(-w,d,2.06),p(w,d,2.06)],ink,.44)
      line([p(-w,d,1.98),p(w,d,1.98)],brass,.13)
    }
    shape(quad([-.99,d],[.99,d],1.44,1.98),ink,brass,.1)
    if (index<10 || (index>=42 && index<50)) {
      const u=index%2?-w*.52:w*.52
      const shade=['#c9542a','#bd8736','#347582','#b55235'][index%4]
      const aw=(x,t)=>p(u+x,d+t*1.4,1.67-t*.39)
      shape([aw(-1.53,0),aw(1.53,0),aw(1.53,1),aw(-1.53,1)],shade,ink,.18)
      for (let j=-3;j<=3;j++) line([aw(j*.48,0),aw(j*.48,1)],'#f6d081',.1)
      line([aw(-1.53,1),aw(1.53,1)],'#ffdd99',.13)
    }
  }
  roof(p,2*w+.77,6.28,y+.26,kind)
  for (const s of [-1,1]) {
    const [x,z]=p(s*w,front*.94)
    if (rand()<.79) herbs(x,z,range(.62,1.12))
    if (rand()<.52) herbs(x+range(-.47,.47),z+.52,.61)
  }
}
function gate(turn) {
  const p=projection(turn)
  for (const s of [-1,1]) {
    for (const t of [2.15,4.19]) {
      const a=p(s*t,0)
      dot(...a,.56,'#523c2f')
      dot(...a,.41,'#ecdeb9')
      line([a,p(s*t,0,2.35)],'#a02e19',.41)
    }
    roof((x,z,h)=>p(x+3.43*s,z,h),2.92,2.02,2.1,1,.69)
    lamp(...p(1.56*s,.6,1.39))
  }
  line([p(-2.48,0,2.65),p(2.48,0,2.65)],'#8d2614',1.21)
  line([p(-1.4,.04,2.57),p(1.4,.04,2.57)],brass,.95)
  line([p(-1.36,.05,2.57),p(1.36,.05,2.57)],ink,.7)
  roof(p,6.48,2.73,3.67,2,1.13)
}
function stall(turn,kind) {
  const p=projection(turn), tone=['#467f76','#b24528','#416691','#c08a46'][kind]
  dot(.14,.15,1.93,'#57351b75',1.11)
  line([p(-1.55,.36),p(1.55,.36)],'#613c2b',1.24)
  for (let i=0;i<12;i++) dot(...p(range(-1.34,1.34),range(.23,.74)),.18,choose(['#d75021','#ecac3e','#88a347']))
  shape([p(-1.74,-1,1),p(1.74,-1,1),p(1.74,.94,.76),p(-1.74,.94,.76)],tone,ink,.18)
  for (let i=-2;i<=2;i++) line([p(i*.78,-1,1),p(i*.78,.94,.76)],'#ffe2a2',.16)
  line([p(-1.74,.94,.76),p(1.74,.94,.76)],'#ffcb73',.15)
}
function parasol() {
  const rim=t=>[1.34*cos(t*2*PI),.99*sin(t*2*PI)-.74]
  const colour=choose([['#d36d34','#efaa49'],['#c33c21','#ed6233'],['#b97943','#f6c483']])
  dot(.31,.13,1.39,'#57351b65',.95)
  for (let j=0;j<12;j++) {
    shape([rim(j/12),rim((j+1)/12),[0,-1.02]],colour[j%2],'#7d4621',.065)
  }
  line(samples(12,rim),'#ffe4ad',.11)
  dot(0,-1.02,.17,ink)
}
function courtyard(points) {
  line(points,'#4434298a',1.21)
  line(points.map(([x,z])=>[x,z-.32]),'#f6e7c9',.88)
  line(points.map(([x,z])=>[x,z-.86]),ink,.81)
  line(points.map(([x,z])=>[x,z-.91]),'#53555a',.51)
  for (let i=1;i<points.length;i++) {
    const [x,z]=points[i-1], [u,v]=points[i]
    const len=hypot(u-x,v-z)
    local(x,z-.94,Math.atan2(v-z,u-x),()=>{
      for (let t=0;t<len;t+=.34) line([[t,-.21],[t,.22]],'#c1b090',.095)
      for (let t=0;t<len;t+=3) box(t-.13,-.36,.26,.74,'#27262a')
    })
  }
}
function festival(turn) {
  const p=projection(turn)
  const cord=t=>p(t*4.6,0,1.08+.73*t*t)
  line(samples(16,t=>cord(t*2-1)),'#6d442b',.14)
  for (let j=-3;j<=3;j++) {
    const [x,z]=cord(j*.25)
    lamp(x,z+.41,j%2?.28:.33)
  }
}

function octagon(r,depth,z) {
  return samples(8,t=>[r*cos(PI*(2*t+1/8)),z+depth*sin(PI*(2*t+1/8))])
}
function pagoda(tiers) {
  const base=tiers===1?4.3:7.31
  haze(1,2,base*1.35,base,'#34250dd8')
  for (let k=0;k<4;k++) shape(octagon(base-k*.34,base*.71-k*.25,-k*.11),k%2?'#d1c2a1':'#f9e3b9','#74604f',.18)
  for (let k=0;k<5;k++) line([[-1.81,base*.62+k*.39],[1.81,base*.62+k*.39]],k%2?'#937657':'#f7deaa',.39)
  for (let tier=0;tier<tiers;tier++) {
    const r=tiers===1?3.21:5.16-tier*.413
    const y=base*.43-tier*2.95, cap=tier===tiers-1, h=cap?3.65:1.92
    const facade=u=>y-.68*u*u
    const railing=samples(28,t=>[(2*t-1)*r,facade(2*t-1)])
    shape([...railing,[r,y-3.87],[-r,y-3.87]],'#80351e',ink,.26)
    const count=round(r*3.2)
    for (let j=0;j<=count;j++) {
      const u=j*2/count-1, x=u*r, z=facade(u)
      if (tier===0 && (abs(u)<.21 || tiers===1)) line([[x,z-.13],[x,z-2.7]],ink,.71)
      else line([[x,z-.41],[x,z-2.6]],j%3?'#ffbf5b':'#e98733',.27)
      if (j%3===0) line([[x,z],[x,z-2.48]],'#b93613',.22)
    }
    line(railing,ink,.42)
    line(railing.map(([x,z])=>[x,z-.11]),'#efb366',.13)
    line(railing.map(([x,z])=>[x,z-.62]),ink,.14)
    const curve=(u,t)=>[u*(r+1.59)*(1-(cap?.965:.38)*t),
      y-1.87-1.76*abs(u)**3*(1-t)-h*t**1.59]
    const eaves=samples(42,t=>curve(t*2-1,0))
    const spine=samples(30,t=>curve(1-t*2,1))
    shape([...eaves,...spine],'#263439',ink,.51)
    for (let j=-21;j<=21;j++) {
      const u=j/21
      line(samples(10,t=>curve(u,t)),j%7===0?'#e5b971':choose(['#596260','#939280','#435861']),j%7===0?.16:.095)
    }
    line(eaves,ink,.4)
    line(eaves.map(([x,z])=>[x,z+.16]),'#ecac49',.13)
    for (const s of [-1,1]) {
      const [x,z]=curve(s,0)
      line([[x,z+.44],[x,z-.45]],brass,.12)
      dot(x,z+.59,.2,brass)
      lamp(s*(r-.22),y-1,.22)
    }
    if (cap) {
      const summit=y-1.87-h
      line([[0,summit],[0,summit-3]],ink,.43)
      for (let i=0;i<6;i++) {
        dot(0,summit-i*.4,.86-.115*i,ink,.33)
        dot(0,summit-i*.4-.1,.79-.105*i,'#efae42',.21)
      }
      dot(0,summit-2.93,.47,'#826122')
      dot(-.09,summit-3,.36,'#ffe797')
    }
  }
}
function well() {
  dot(.33,.35,1.63,'#5e4428ba',1.34)
  shape(octagon(1.5,1.34,0),'#c4ad83',ink)
  shape(octagon(1.5,1.31,-.36),'#f9e4be','#7a684d')
  shape(octagon(1.03,.92,-.36),'#304b4a',ink)
  line([[-.71,-.22],[0,-.13],[.54,-.19]],'#65a494',.17)
}

// Reuse the four local canopy paintings in the town. Recolour a copy of the
// maple to gold for the ginkgo by the old well.
async function leaves() {
  const trees=await Promise.all(['maple','camphor','willow','bamboo'].map(name=>loadImage(art(name+'.webp'))))
  return [...trees,trees[0]].map((source,k)=>{
    const image=createCanvas(128,128), b=image.getContext('2d')
    b.imageSmoothingQuality='high'
    b.drawImage(source,0,0,128,128)
    const rgba=b.getImageData(0,0,128,128), data=rgba.data
    for (let i=0;i<data.length;i+=4) {
      const r=data[i], g=data[i+1], blue=data[i+2]
      if (k===4 && r>g*1.48) {
        data[i]=r*1.18
        data[i+1]=r*.81+g*.24
        data[i+2]=blue*.74+g*.09
      } else {
        data[i]=r*.78+g*.18+12
        data[i+1]=g*.82+r*.06+9
        data[i+2]=blue*.75+g*.037+r*.038+7
      }
    }
    b.putImageData(rgba,0,0)
    return image
  })
}
function structures(sprites,mask) {
  const queue=[]
  function place(x,z,paint,...args) {
    queue.push({x,z,draw:()=>local(x,z,0,()=>paint(...args))})
  }
  function tree(x,z,kind,h) {
    const w=kind===4?8.93:h*range(.68,.94)
    haze(x+h*.18,z+.04,w*.76,h*.37,'#201a12c6')
    place(x,z,()=>{
      herbs(0,.12,w*.19)
      c.scale(rand()>.5?1:-1,1)
      c.drawImage(sprites[kind],-w/2,-h*.81,w,h*.84)
    })
  }
  for (const wall of city.walls) courtyard(wall)
  for (let i=0;i<3400;i++) {
    const x=range(73,278), z=range(-76,78)
    const margin=x<west(z) || x>265 || z< -67 || (x>243 && z< -57)
    const h=range(2.1,margin?8.6:4.7)
    if (!margin && noise(x*.075,z*.075)<(z> -23?.62:.46)) continue
    if (abs(z-3)<6 || bank(x,z)<h*.18 || hypot(x-182,z+10)<14 || hypot(x-182,z+32)<4.8) continue
    if (x>168 && x<196 && z>48) continue
    if (mask[4*(floor((x-left)*scale)+width*floor((z-top)*scale))]>0) continue
    if (city.houses.some(p=>hypot(x-p[0],z-p[1])<h*.35+4.31)) continue
    tree(x,z,choose([0,1,1,1,1,3]),h)
  }
  for (const [x,z,k,h] of city.trees) tree(x,z,k,h)
  tree(173,3,4,9.8)
  city.houses.forEach(([x,z,turn,kind],j)=>place(x,z,house,turn,kind,j))
  for (const [x,z,turn] of city.gates) place(x,z,gate,turn)
  city.stalls.forEach(([x,z,turn],j)=>place(x,z,stall,turn,j%4))
  place(...city.tower,pagoda,7)
  place(157,-46,pagoda,1)
  place(187,6,well)
  for (const [x,z] of [[118.83,-.04],[126.86,1.1],[142.69,9.27],[171,25],[191.2,24],
    [188.52,30],[175,27],[130,60],[221.84,5],[189.4,57],[172,55]]) place(x,z,parasol)
  for (const [x,z,turn] of [[119.6,3.5,.88],[153,1.9,1.18],[222,1.5,1],[184,17,.14],
    [182,38,0],[182,65,0]]) place(x,z,festival,turn)
  for (const entry of queue.sort((a,b)=>a.z-b.z)) entry.draw()
}
function paper() {
  for (let i=0;i<136;i++) {
    const x=range(71,279), z=range(-80,76)
    if (x>91 && x<267 && z> -66) continue
    haze(x,z,range(8,19),range(3,12),'#fff1d261')
  }
  const sheet=createCanvas(width/2,height/2), b=sheet.getContext('2d')
  b.imageSmoothingQuality='high'
  b.drawImage(canvas,0,0,width/2,height/2)
  const pixels=b.getImageData(0,0,sheet.width,sheet.height), data=pixels.data
  for (let z=0;z<sheet.height;z++) for (let x=0;x<sheet.width;x++) {
    const i=(x+z*sheet.width)*4
    const edge=min(x,z,sheet.width-x,sheet.height-z)
    const pigment=(rand()-.5)*16+(noise(x*.1,z*.11)-.5)*8+noise(x*.017,z*.015)*7
    const tint=clamp(1-edge/34+noise(x*.09,z*.07)*.36)**2
    for (let band=0;band<3;band++) {
      const ink=(data[i+band]-118)*1.08+116+pigment
      data[i+band]=lerp(ink,[224,198,145][band]+pigment,tint*.78)
    }
  }
  b.putImageData(pixels,0,0)
  return sheet
}
async function generate() {
  const sprites=await leaves()
  const mask=paving()
  const ways=canvas.toBuffer('image/png')
  landscape(mask)
  details(mask)
  quays()
  bridge(94,3,10,0)
  for (const x of city.bridges) bridge(x,river(x),2*half(x),PI/2)
  for (const x of [172,182,192]) jetty(x,shore(x))
  for (const [x,z,turn] of city.boats) boat(x,z,-turn*PI/2)
  structures(sprites,mask)
  const sheet=paper()
  fs.writeFileSync(art('ways.png'),ways)
  fs.writeFileSync(art('qinghe.png'),sheet.toBuffer('image/png'))
}
generate()
