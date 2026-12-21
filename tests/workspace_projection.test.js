const fs = require("node:fs"), vm = require("node:vm"), path = require("node:path")
const assert = require("node:assert/strict")
const context = vm.createContext({})
vm.runInContext(fs.readFileSync(path.join(__dirname, "../services/Hyprland/WorkspaceProjection.js"), "utf8")
    .replace(/^\.pragma library\s*/, ""), context)
const {project, nextId, activateExisting, orderedIds} = context
let total = 0
function eq(actual, expected) {
    assert.deepEqual(JSON.parse(JSON.stringify(actual)), expected); total++
}
const monA = {name:"eDP-1"}, monB = {name:"DP-2"}
let activated = []
function ws(id, name, monitor, options={}) {
    return {id, name, monitor, active:false, urgent:false, toplevels:{values:[]},
        activate:()=>activated.push(id), ...options}
}
const first = ws(1,"1",monA,{active:true,toplevels:{values:[{}]}})
const second = ws(2,"2",monA)
const tenth = ws(10,"10",monB,{active:true,urgent:true})
const named = ws(-1337,"Work files",monA,{toplevels:{values:[{},null,{}]}})
const sentinelNamed = ws(-1,"Other",monB)
const special = ws(-99,"special:music",monA)
const specialDefault = ws(-98,"special",monB)
const detached = ws(3,"3",null,{toplevels:null})
const inputs = [named, tenth, special, second, first, null, sentinelNamed, detached, specialDefault, first]
let p = project(inputs,first,monA)
eq(p.map(r=>r.id),[1,2,3,10,-1,-1337,-98,-99])
eq(p.map(r=>r.kind),["numeric","numeric","numeric","numeric","named","named","special","special"])
eq(p.filter(r=>r.focused).map(r=>r.id),[1])
eq(p.filter(r=>r.active).map(r=>r.id),[1,10])
eq(p.find(r=>r.id===10).urgent,true)
eq(p.find(r=>r.id===10).onFocusedMonitor,false)
eq(p.find(r=>r.id===2).occupied,false)
eq(p.find(r=>r.id===1).windowCount,1)
eq(p.find(r=>r.id===-1337).windowCount,2)
eq(p.find(r=>r.id===3).occupied,null)
eq(p.find(r=>r.id===3).canActivate,false)
eq(p.find(r=>r.id===-99).label,"S:music")
eq(p.find(r=>r.id===-98).label,"S")
eq(p.find(r=>r.id===-99).canActivate,false)
eq(project(inputs,null,null).filter(r=>r.focused).length,0)
eq(project(inputs,sentinelNamed,monB).filter(r=>r.focused).map(r=>r.id),[-1])
eq(project(null,null,null),[])
eq(project([ws(0,"invalid",monA),ws(NaN,"invalid",monA)],null,monA),[])
eq(nextId(p,"eDP-1",1,1),2)
eq(nextId(p,"eDP-1",1,-1),-1337)
eq(nextId(p,"eDP-1",-1337,1),1)
eq(nextId(p,"DP-2",10,1),-1)
eq(nextId(p,"DP-2",1,1),null)
eq(nextId(p,"eDP-1",-99,1),null)
eq(nextId(p,"eDP-1",1,0),null)
eq(nextId(project([first],first,monA),"eDP-1",1,1),null)
eq(activateExisting(inputs,1,monA),true)
eq(activateExisting(inputs,-1337,monA),true)
eq(activateExisting(inputs,-99,monA),false)
eq(activateExisting(inputs,3,monA),false)
eq(activateExisting(inputs,9,monA),false)
eq(activateExisting(inputs,1,null),false)
eq(activated,[1,-1337])
const ids = orderedIds(p,[])
eq(Array.from(ids),Array.from(p,r=>r.id))
first.urgent=true; first.toplevels.values=[]
p=project(inputs,first,monA)
eq(p.find(r=>r.id===1).occupied,false)
eq(p.find(r=>r.id===1).urgent,true)
assert.strictEqual(orderedIds(p,ids),ids); total++
const removed = project(inputs.filter(w=>w!==second),first,monA)
eq(removed.some(r=>r.id===2),false)
assert.notStrictEqual(orderedIds(removed,ids),ids); total++
eq(nextId(removed,"eDP-1",1,1),-1337)
named.monitor=monB
p=project(inputs,first,monA)
eq(p.find(r=>r.id===-1337).monitorName,"DP-2")
eq(p.find(r=>r.id===-1337).onFocusedMonitor,false)
let requests=[]
eq(project(inputs,first,monA,true).find(r=>r.id===-99).canActivate,true)
eq(activateExisting(inputs,-99,monA,request=>requests.push(request),true),true)
eq(activateExisting(inputs,-99,monA,request=>requests.push(request),false),true)
eq(activateExisting(inputs,-99,monB,request=>requests.push(request),true),false)
eq(activateExisting(inputs,-98,monB,request=>requests.push(request),true),false)
eq(context.specialDispatch('special:foo");bad()',true),null)
eq(requests,['hl.dsp.workspace.toggle_special("music")','togglespecialworkspace music'])
console.log("PASS: "+total+" workspace projection assertions (fixture only)")
