// Regenerate with node tools/materials.cjs and @napi-rs/canvas (same as chart.cjs).
// Three material channels per texture. All fields are periodic, suitable for mipmaps.
const {createCanvas} = require('@napi-rs/canvas')
const {writeFileSync} = require('node:fs')
const {join} = require('node:path')
const {floor, sin, cos, abs, min, max, PI, sqrt} = Math
const fract = x => x - floor(x)
const clamp = v => max(0,min(1,v))
const mix = (a,b,t) => a+(b-a)*t
const smooth = x => x*x*(3-2*x)
const rand = (x,y) => {
  let h = Math.imul(x,73931)^Math.imul(y,104729)^214849
  h = Math.imul(h^(h>>>16),0x45d9f3b)
  h = Math.imul(h^(h>>>16),0x45d9f3b)
  return ((h^(h>>>16))>>>0)/4294967296
}
function noise(u,v,n,m=n){
  const x=fract(u)*n, y=fract(v)*m, a=floor(x), b=floor(y)
  const c=(a+1)%n, d=(b+1)%m, t=smooth(x-a)
  return mix(mix(rand(a,b),rand(c,b),t),mix(rand(a,d),rand(c,d),t),smooth(y-b))-.5
}
function write(name,side,paint){
  const canvas=createCanvas(side,side), ctx=canvas.getContext('2d')
  const img=ctx.createImageData(side,side)
  for(let j=0,p=0;j<side;j++) for(let i=0;i<side;i++){
    const channels=paint((i+.5)/side,(j+.5)/side)
    for (const q of channels) img.data[p++]=q*255
    img.data[p++]=255
  }
  ctx.putImageData(img,0,0)
  writeFileSync(join(__dirname,'../art/'+name+'.png'),canvas.toBuffer('image/png'))
}
// R is along-grain cedar, G is mottled lime and clay, B is vertical rain staining.
write('qinghe_fibres',512,(u,v)=>{
  const mass=noise(u,v,3), grain=noise(u,v,168)
  const w=u+.023*noise(u,v,8,4)+.003*noise(u,v,23,9)+.008*sin(2*PI*v)
  const pores=noise(w,v,194,9)*.4+noise(w,v,49,5)*.49
  const pitch=2*PI*(52*w+2.35*noise(w,v,12,3)+.16*pores)
  const timber=.56+.14*sin(pitch)+.06*sin(pitch*2)+pores+.12*grain-.2*max(0,noise(w,v,131,22))
  let wall=.5+.36*mass+.44*noise(u,v,8)+.25*noise(u,v,21)+.18*noise(u,v,42)+.17*noise(u,v,86)+.15*grain
  wall-=.10*smooth(clamp((wall-.52)*28))
  const streaks=.54+.5*noise(w+.01,v,41,5)+.26*noise(u,v,91,7)+.33*noise(u,v,14,4)+.09*grain
  return [timber,wall,streaks]
})
// One repeat covers eight channels of overlapping pan tiles, twelve courses uphill.
// R is height, G is baked contact shade, B is fired-clay variation.
write('qinghe_tiles',512,(u,v)=>{
  const x=u*8,y=v*12, grit=noise(u,v,160)
  const col=floor(x), cx=fract(x)-.5
  const row=y+rand(col,9)*.17+.21*cx*cx+.022*noise(u,v,32,28)
  const t=fract(row), r=floor(row)%12, lip=1-smooth(clamp(t/.17))
  const valley=1-4*cx*cx, joint=1-smooth(clamp((.5-abs(cx))/.088))
  const edge=1-smooth(clamp(min(t,1-t)/.075))
  const bevel=1-smooth(clamp(abs(t-.111)/.067))
  const shade=.73-.36*edge-.23*joint+.11*bevel-.12*t+.09*valley
  const patina=.48+.40*(rand(col+12,r+19)-.5)+.25*noise(u,v,9)+.18*noise(u,v,28)+.15*grit
  const height=.64-.38*valley+.2*(1-t)-.14*lip-.08*edge+.026*grit
  return [height,shade,patina]
})
// Reclaimed flagstones. Rounded arrises, pits and hairline cracks go into the
// height and contact fields so the narrow joints prefilter at long distance.
write('qinghe_stone',1024,(u,v)=>{
  const chips=noise(u,v,144), grit=noise(u,v,440)
  const x=u*8+.11*noise(u,v,13)+.036*chips+.013*grit
  const y=v*16+.065*noise(u,v,12)+.028*chips+.019*grit
  const row=floor(y), x1=x+rand(row,63)*2
  const col=floor(x1)%8, xx=fract(x1), yy=fract(y)
  const dx=min(xx,1-xx)*1.8, dy=min(yy,1-yy)
  const d=min(dx,dy)-.31*max(0,.105-dx-dy)-.012*abs(chips)
  const ledge=smooth(clamp((d-.004)/.065))
  const chip=smooth(clamp(8*(noise(u,v,54)-.25)))
  const cut=smooth(clamp(1-abs(xx-.3+.16*yy+.09*noise(u,v,32)+.018*chips)*140))
  const fissure=cut*max(0,1-yy*1.65)*clamp(rand(col,row)*6-4)
  const contour=noise(u,v,17)*.45+noise(u,v,49)*.42+chips*.26+grit*.17
  const shade=.40+.37*ledge+.062*contour+.13*(1-smooth(clamp(abs(yy-.077)/.04)))-.23*fissure
  const height=.21+ledge*.42+.11*contour-.08*chip-.16*fissure
  const tone=.54+contour*.46+.34*(rand(col+8,row)-.5)+.18*noise(u,v,6)-.09*chip
  return [height,shade,tone]
})
