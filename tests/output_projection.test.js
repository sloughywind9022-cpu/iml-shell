const fs=require("node:fs"), vm=require("node:vm"), path=require("node:path")
const assert=require("node:assert/strict")
const read=p=>fs.readFileSync(path.join(__dirname,"..",p),"utf8")
const ctx=vm.createContext({})
vm.runInContext(read("services/Hyprland/OutputProjection.js").replace(/^\.pragma library\s*/,""),ctx)
const P=ctx
let total=0
function eq(a,b){assert.deepEqual(JSON.parse(JSON.stringify(a)),b);total++}
const A={name:"eDP-1"}, B={name:"DP-2"}, C={name:"HDMI-A-1"}
eq(P.names([A,B,A,null,{name:""}]),["DP-2","eDP-1"])
eq(P.connectedNames([A,B,C],[A,C]),["HDMI-A-1","eDP-1"])
eq(P.selectScreen([A,B],["eDP-1","DP-2"],"eDP-1").name,"eDP-1")
eq(P.selectScreen([A,B],["eDP-1","DP-2"],"DP-2").name,"DP-2")
eq(P.selectScreen([A,B],["DP-2"],"eDP-1").name,"DP-2")
eq(P.selectScreen([B,A],["eDP-1","DP-2"],"gone").name,"DP-2")
eq(P.selectScreen([A],[],"gone").name,"eDP-1")
eq(P.selectScreen([],["DP-2"],"DP-2"),null)
eq(P.monitorNameForScreen(A,["DP-2"]),"")
eq(P.monitorNameForScreen(B,["DP-2"]),"DP-2")
const active={title:"Editor",appId:"editor",screens:[A]}
const window={title:"Editor",address:"0xabc",wayland:active,monitor:A,workspace:{id:1},urgent:true}
const workspace={id:1,monitor:A,toplevels:{values:[window]}}
let mapped=P.activeMapping([workspace],active,"eDP-1",["eDP-1","DP-2"])
eq([mapped.title,mapped.workspaceId,mapped.monitorName,mapped.appId,mapped.urgent],["Editor",1,"eDP-1","editor",true])
eq(P.activeMapping([workspace],active,"DP-2",["eDP-1","DP-2"]),null)
eq(P.activeMapping([workspace],null,"eDP-1",["eDP-1"]),null)
eq(P.activeMapping([workspace],active,"eDP-1",["DP-2"]),null)
window.monitor=B
eq(P.activeMapping([workspace],active,"eDP-1",["eDP-1","DP-2"]),null)
window.monitor=A; window.workspace={id:2}
eq(P.activeMapping([workspace],active,"eDP-1",["eDP-1","DP-2"]),null)
workspace.id=2; workspace.monitor=B; window.monitor=B
mapped=P.activeMapping([workspace],active,"DP-2",["eDP-1","DP-2"])
eq([mapped.monitorName,mapped.workspaceId],["DP-2",2])
window.monitor=null
eq(P.activeMapping([workspace],active,"DP-2",["eDP-1","DP-2"]),null)
workspace.monitor=null
eq(P.activeMapping([workspace],active,"eDP-1",["eDP-1"]),null)
eq(P.activeMapping([],active,"eDP-1",["eDP-1"]).workspaceId,null)
eq(P.activeMapping([],active,"DP-2",["DP-2"]),null)
eq(P.activeMapping([],active,"",["eDP-1"]),null)
const saved={"eDP-1":"a.png","DP-2":"b.png","HDMI-A-1":"missing.png"}
const has=p=>p!=="missing.png"
eq(P.restoreCandidates(saved,["eDP-1"],[],has),[{monitor:"eDP-1",path:"a.png"}])
eq(P.restoreCandidates(saved,["eDP-1","DP-2"],["eDP-1"],has),[{monitor:"DP-2",path:"b.png"}])
eq(P.restoreCandidates(saved,["HDMI-A-1"],[],has),[])
eq(P.restoreCandidates(saved,[],[],has),[])
eq(P.retainConnected(["eDP-1","DP-2"],["eDP-1"]),["eDP-1"])
eq(P.retainConnected(["eDP-1","DP-2"],[]),[])
eq(saved["DP-2"],"b.png")
// Exercise actual manager queue methods with a stub apply process; no runtime.
const later=[], requested=[]
const m=vm.createContext({Output:P,ready:true,restoring:false,restoreStarted:false,restoreQueue:[],
    attemptedOutputs:[],connectedOutputs:[], state:{loaded:true,monitorWallpapers:saved},
    library:{scanning:false,contains:has},config:{persistenceEnabled:true},
    apply:{applying:false,request(path,name,restore){requested.push([path,name,restore]);this.applying=true;return true}},
    Qt:{callLater(fn){later.push(fn)}},console:{warn(){}}})
m.service=m
vm.runInContext("function tryRestore"+read("services/Wallpaper/WallpaperManager.qml")
    .split("function tryRestore")[1].split("// Apply one wallpaper")[0],m)
m.tryRestore();eq(requested,[])
m.connectedOutputs=["eDP-1","DP-2"];m.tryRestore()
eq(requested,[["b.png","DP-2",true]])
m.connectedOutputs=["DP-2"];m.attemptedOutputs=P.retainConnected(m.attemptedOutputs,m.connectedOutputs)
m.apply.applying=false;m.restoreNext();eq(m.restoring,false)
eq(requested,[["b.png","DP-2",true]])
for(const f of later.splice(0))f()
m.connectedOutputs=["DP-2","eDP-1"];m.tryRestore()
eq(requested,[["b.png","DP-2",true],["a.png","eDP-1",true]])
eq(saved["eDP-1"],"a.png")
m.apply.applying=false;m.restoreNext()
for(const f of later.splice(0))f()
m.tryRestore();eq(requested.length,2)
const shell=read("shell.qml")
eq((shell.match(/screen: root.targetScreen/g)||[]).length,4)
eq(read("services/Notifications/NotificationCenter.qml").includes("Quickshell.screens[0]"),false)
for(const f of ["services/Wallpaper/WallpaperRandom.qml","services/Wallpaper/WallpaperService.qml","surfaces/Wallpaper/WallpaperSelector.qml"])
    eq(read(f).includes("eDP-1"),false)
console.log("PASS: "+total+" output/window/restore assertions (fixtures and mocked queue)")
