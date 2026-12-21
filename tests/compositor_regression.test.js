const fs = require("node:fs"), path = require("node:path"), vm = require("node:vm")
const assert = require("node:assert/strict")
const read = file => fs.readFileSync(path.join(__dirname,"..",file),"utf8")
function load(name) {
    const c = vm.createContext({})
    vm.runInContext(read("services/Hyprland/"+name+".js").replace(/^\.pragma library\s*/,""), c)
    return c
}
const W = load("WorkspaceProjection"), O = load("OutputProjection"), E = load("EventSync")
let count=0
function eq(a,b){assert.deepEqual(JSON.parse(JSON.stringify(a)),b);count++}
const A={name:"eDP-1"}, B={name:"DP-2"}, C={name:"HDMI-A-1"}
let screens=[A], monitors=[], focus=null, focused=null, active=null, workspaces=[]
let ids=[], attempted=[], activated=[], requests=[], results=[]
const assignments={"eDP-1":"a.png","DP-2":"b.png","HDMI-A-1":"c.png"}
function ws(id,name,monitor,opts={}) {
    return {id,name,monitor,active:false,urgent:false,toplevels:{values:[]},activate(){activated.push(id)},...opts}
}
function view() {
    const connected=O.connectedNames(monitors,screens)
    const screen=O.selectScreen(screens,connected,focus?.name??"")
    const target=O.monitorNameForScreen(screen,connected)
    const rows=W.project(workspaces,focused,focus,true,connected)
    ids=W.orderedIds(rows,ids)
    const m=O.activeMapping(workspaces,active,focus?.name??"",O.names(monitors))
    return {connected,screen:screen?.name??null,target,rows,
        title:target && m?.monitorName===target ? m.title : "",
        restore:O.restoreCandidates(assignments,connected,attempted,()=>true)}
}
function act(id){
    return W.activateExisting(workspaces,id,focus,r=>requests.push(r),true,view().connected)
}
function checkState(v) {
    eq(new Set(v.rows.map(r=>r.id)).size,v.rows.length)
    eq(v.rows.filter(r=>r.focused).length<=1,true)
    eq(v.restore.every(r=>v.connected.includes(r.monitor)),true)
    eq(v.rows.filter(r=>r.canActivate).every(r=>v.connected.includes(r.monitorName)&&v.connected.includes(focus?.name)),true)
    if(!v.screen)eq(v.title,"")
    if(v.target)eq(v.connected.includes(v.target),true)
}
let v=view()
eq([v.screen,v.target,v.title],["eDP-1","",""])
eq(v.restore,[]);eq(act(1),false);checkState(v)

monitors=[A];focus=A
const one=ws(1,"1",A,{active:true})
const two=ws(2,"2",A)
const special=ws(-99,"special:music",A)
const named=ws(-100,"Work",A)
active={title:"Editor",screens:[A],appId:"editor"}
const win={title:"Editor",wayland:active,monitor:A,workspace:one}
one.toplevels.values=[win]
workspaces=[special,named,two,one];focused=one
v=view();checkState(v)
eq(v.rows.map(r=>r.id),[1,2,-100,-99])
eq(v.title,"Editor");eq(v.rows.find(r=>r.id===1).occupied,true)
eq(v.rows.find(r=>r.id===2).occupied,false)
eq(W.nextId(v.rows,"eDP-1",1,1),2)
eq(act(-99),true);eq(requests, ['hl.dsp.workspace.toggle_special("music")'])
eq(v.restore,[{monitor:"eDP-1",path:"a.png"}]);attempted=["eDP-1"]
const stableIds=ids
one.urgent=true;view();assert.strictEqual(stableIds,ids);count++

screens=[A,B];monitors=[A,B]
const remote=ws(10,"10",B,{active:true})
workspaces.push(remote)
v=view();checkState(v)
eq(v.rows.filter(r=>r.active).map(r=>r.id),[1,10])
eq(v.restore,[{monitor:"DP-2",path:"b.png"}]);attempted.push("DP-2")
focus=B;focused=remote
v=view();checkState(v)
eq([v.target,v.title],["DP-2",""])
eq(act(-99),false)
eq(W.nextId(v.rows,"DP-2",10,1),null)

// Unplug while QS still reports old focus and old workspace membership.
screens=[B];focus=A;focused=one
v=view();checkState(v)
eq([v.target,v.title],["DP-2",""])
eq(v.rows.some(r=>r.canActivate),false)
eq(act(1),false);eq(act(10),false)
attempted=O.retainConnected(attempted,v.connected)
eq(attempted,["DP-2"])
let mask=0
for(const event of ["monitorremoved","monitorremovedv2","moveworkspacev2","workspacev2","activewindowv2","movewindowv2"])
    mask=E.merge(mask,E.eventMask(event))
eq(mask,E.ALL)
const api={
    refreshMonitors(){results.push("monitors");monitors=[B];focus=B;checkState(view());eq(view().title,"")},
    refreshWorkspaces(){results.push("workspaces");one.monitor=B;two.monitor=B;named.monitor=B;special.monitor=B;focused=one;checkState(view());eq(view().title,"")},
    refreshToplevels(){results.push("toplevels");win.monitor=B;active.screens=[B];checkState(view());eq(view().title,"Editor")}
}
eq(E.execute(mask,api),{submittedMask:E.ALL,errors:[]})
eq(results,["monitors","workspaces","toplevels"])
v=view();checkState(v);eq(act(10),true);eq(activated,[10])
eq(W.nextId(v.rows,"DP-2",1,1),2)
eq(v.restore,[])

// Remove workspace during a rapid transition: stale IDs must not activate.
workspaces=workspaces.filter(w=>w!==two)
v=view();eq(v.rows.some(r=>r.id===2),false);eq(act(2),false)
eq(W.nextId(v.rows,"DP-2",1,1),10)
screens=[];v=view();checkState(v)
eq(v.screen,null);eq(v.restore,[]);eq(act(1),false)
attempted=O.retainConnected(attempted,v.connected);eq(attempted,[])

// Output reappears; saved assignments are never erased, but only live targets restore.
screens=[A,C];monitors=[A,B,C];focus=C;focused=null;active=null
v=view();checkState(v)
eq([v.target,v.title],["HDMI-A-1",""])
eq(v.restore,[{monitor:"HDMI-A-1",path:"c.png"},{monitor:"eDP-1",path:"a.png"}])
eq(assignments,{"eDP-1":"a.png","DP-2":"b.png","HDMI-A-1":"c.png"})
eq(act(1),false) // moved workspace remains attached to absent B
eq(E.eventMask("activewindowv2"),0)
eq(E.eventMask("configreloaded"),E.ALL)

// Verify actual service wiring (not QML compilation).
const service=read("services/Hyprland/Workspace.qml")
eq(service.includes("outputService?.names ?? []"),true)
eq(service.includes("true, liveOutputs"),true)
eq(service.includes("usingLua, liveOutputs"),true)
eq(read("core/Shell.qml").includes("outputService: shell.monitor"),true)
eq(read("shell.qml").includes("screen: targetScreen"),true)
eq((read("shell.qml").match(/screen: root.targetScreen/g)||[]).length,4)
console.log("PASS: "+count+" integrated compositor regression assertions")
