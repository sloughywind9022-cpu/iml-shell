const assert=require("node:assert/strict");
const fs=require("node:fs"),vm=require("node:vm"),path=require("node:path");
const c=vm.createContext({});
vm.runInContext(fs.readFileSync(path.join(__dirname,"../config/LayoutPolicy.js"),"utf8").replace(/^\.pragma library\s*/,""),c);
let count=0;
const ok=(test)=>{assert.ok(test);count++};
for(const w of [0,320,480,640,768,800,804,900,1024,1280,1366,1920,2560,3840]) {
  for(const h of [0,240,360,480,600,720,768,1080,1440,2160]) {
    const d=c.dashboard(w,h), cc=c.control(w,h,64), wp=c.wallpaper(w,h);
    ok(d.width>=0&&d.width<=w&&d.height>=0&&d.height<=h);
    ok(d.offset>=0&&d.height/2+d.offset<=h/2);
    ok(d.width<=1260&&d.height<=780);
    ok(cc.panelWidth>=0&&cc.panelHeight>=0&&cc.panelWidth<=w&&cc.panelHeight<=Math.max(0,h-64));
    ok(cc.panelWidth+(cc.side?cc.popupWidth+10:0)<=w);
    ok(cc.popupTop<=cc.panelHeight);
    ok(wp.width>=0&&wp.width<=w&&wp.windowHeight<=h);
    ok(wp.height+wp.top===wp.windowHeight);
  }
}
let d=c.dashboard(1920,1080);ok(d.width===1260&&d.height===780&&!d.compact);
ok(c.dashboard(800,600).compact);
ok(c.control(1920,1080,64).side);
ok(!c.control(768,720,64).side);
ok(!c.control(1920,320,64).side);
ok(c.control(800,600,64).panelHeight===524);
ok(c.wallpaper(1920,1080).width===760);
for(let w=0;w<1600;w++) {
  let a=c.columns(w,136,4),b=c.columns(w,180,3);
  ok(a>=1&&a<=4&&b>=1&&b<=3);
}
console.log("PASS:",count,"responsive layout assertions (pure JS fixtures)");
