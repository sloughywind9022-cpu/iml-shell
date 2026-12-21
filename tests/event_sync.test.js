const fs=require("node:fs"), vm=require("node:vm"), path=require("node:path")
const assert=require("node:assert/strict")
const read=p=>fs.readFileSync(path.join(__dirname,"..",p),"utf8")
const sync=vm.createContext({})
vm.runInContext(read("services/Hyprland/EventSync.js").replace(/^\.pragma library\s*/,""),sync)
let count=0
function eq(a,b){assert.deepEqual(JSON.parse(JSON.stringify(a)),b);count++}
const {MONITORS:M,WORKSPACES:W,WINDOWS:T,ALL:A}=sync
for(const name of ["monitoradded","monitoraddedv2","monitorremoved","monitorremovedv2","configreloaded","moveworkspace","moveworkspacev2","activespecial","activespecialv2"])
    eq(sync.eventMask(name),A)
for(const name of ["createworkspace","createworkspacev2","destroyworkspace","destroyworkspacev2","renameworkspace"])
    eq(sync.eventMask(name),M|W)
for(const name of ["movewindow","movewindowv2"])eq(sync.eventMask(name),W|T)
for(const name of ["activewindow","activewindowv2","windowtitle","windowtitlev2","workspace","workspacev2","focusedmon","focusedmonv2","openwindow","closewindow","urgent","fullscreen","unknown",null,undefined])
    eq(sync.eventMask(name),0)
eq(sync.merge(M,W),M|W);eq(sync.merge(A,A),A);eq(sync.merge(0,T),T)
for(const bad of [-1,8,1.5,NaN,"7",null])eq(sync.merge(W,bad),W)
let calls=[]
const api={refreshMonitors(){calls.push("m")},refreshWorkspaces(){calls.push("w")},refreshToplevels(){calls.push("t")}}
eq(sync.execute(A,api),{submittedMask:A,errors:[]});eq(calls,["m","w","t"])
calls=[]
eq(sync.execute(M|T,api),{submittedMask:M|T,errors:[]});eq(calls,["m","t"])
calls=[]
eq(sync.execute(A,{...api,refreshMonitors(){throw Error("unavailable")}}),{submittedMask:W|T,errors:["monitors"]})
eq(calls,["w","t"])
eq(sync.execute(0,api),{submittedMask:0,errors:[]})
// Exercise actual coordinator methods in a mock JS context (not QML runtime).
let starts=0
const timer={running:false,start(){starts++;this.running=true}}
const c=vm.createContext({Sync:sync,QsHyprland:{Hyprland:api},canRequest:true,pendingMask:0,
    lastSubmittedMask:0,lastBatchAt:0,batches:0,lastError:"",syncTimer:timer,available:true})
const qml=read("services/Hyprland/Hyprland.qml")
vm.runInContext("function requestSync"+qml.split("function requestSync")[1].split("function dispatch(request)")[0],c)
calls=[]
eq(c.requestSync(W),true)
for(let i=0;i<500;i++)c.requestSync(i%2?M:T)
eq(starts,1);eq(c.pendingMask,A);eq(c.batches,0);eq(calls,[])
timer.running=false;c.flush()
eq(c.pendingMask,0);eq(c.batches,1);eq(c.lastSubmittedMask,A);eq(calls,["m","w","t"])
eq(JSON.parse(c.syncStatus()).pendingMask,0)
eq(c.resync(),true);eq(starts,2)
c.canRequest=false
eq(c.requestSync(W),false)
timer.running=false;c.flush()
eq(c.pendingMask,0);eq(c.batches,1)
c.canRequest=true
eq(c.refreshWindows(),true);eq(starts,3)
timer.running=false;c.flush()
eq(c.lastSubmittedMask,T);eq(c.batches,2)
eq(calls,["m","w","t","t"])
eq(c.requestSync(8),false)
// An event arriving during a batch must survive for the next batch.
c.QsHyprland.Hyprland={...api,refreshMonitors(){calls.push("m");c.requestSync(W)}}
eq(c.refreshMonitors(),true)
timer.running=false;c.flush()
eq(c.pendingMask,W);eq(timer.running,true);eq(c.lastSubmittedMask,M)
timer.running=false;c.flush()
eq(c.pendingMask,0);eq(c.lastSubmittedMask,W)
c.QsHyprland.Hyprland={...api,refreshWorkspaces(){throw Error("mock failure")}}
eq(c.resync(),true);timer.running=false;c.flush()
eq(c.lastSubmittedMask,M|T);eq(c.lastError,"workspaces")
eq(qml.includes("interval: 250"),true);eq(qml.includes("repeat: false"),true)
eq(qml.includes("syncTimer.restart()"),false)
eq(qml.includes("event?.name"),true)
eq(qml.includes("event.data"),false)
// No second refresh path or process. Preserve audio scroll behavior as requested.
for(const f of ["Monitor","Workspace","Window"]){
    const s=read("services/Hyprland/"+f+".qml")
    eq(/QsHyprland\.Hyprland\.refresh/.test(s),false)
    eq(s.includes("syncService?."),true)
}
eq(read("surfaces/ControlCenter/controls/AudioControl.qml").includes("WheelHandler"),true)
console.log("PASS: "+count+" event sync assertions (mock timer, mocked API, no compositor)")
