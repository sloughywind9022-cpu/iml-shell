const assert = require("node:assert/strict");
const fs = require("node:fs"), vm = require("node:vm"), path = require("node:path");
const c = vm.createContext({});
vm.runInContext(fs.readFileSync(path.join(__dirname, "../config/InteractionPolicy.js"), "utf8").replace(/^\.pragma library\s*/, ""), c);
let n = 0;
function eq(a,b) { assert.equal(a,b); n++; }
for (let count=0; count<=100; count++) {
    for (let cols=1; cols<=4; cols++) {
        for (let index=-1; index<=count; index++) {
            for (const dir of ["up","down","left","right","home","end"]) {
                const next=c.move(index,count,cols,dir);
                eq(count===0 ? next===-1 : c.validIndex(next,count),true);
            }
        }
    }
}
eq(c.move(1,10,4,"down"),5);
eq(c.move(7,10,4,"down"),9);
eq(c.move(9,10,4,"down"),9);
eq(c.move(3,10,4,"up"),3);
eq(c.move(-1,5,4,"end"),4);
eq(c.validIndex(1.5,5),false);
eq(c.validIndex(-1,5),false);
for (const action of ["logout","suspend","reboot","poweroff","invalid",""]) {
    for (const opened of [true,false]) for (const busy of [true,false]) {
        for (const pending of ["","reboot","poweroff"]) {
            eq(c.canRequest(action,opened,busy,pending),opened&&!busy&&pending===""&&["logout","suspend","reboot","poweroff"].includes(action));
        }
        eq(c.canConfirm(action,opened,busy),opened&&!busy&&["reboot","poweroff"].includes(action));
    }
}
for (const pinned of [true,false]) for (const island of [true,false]) for (const popup of [true,false])
    eq(c.shouldClose(pinned,island,popup),!pinned&&!island&&!popup);
// Fake transport only: confirm consumes pending before dispatch, never executes real commands.
let pending="", calls=[], opened=true, busy=false;
function request(a) { if(c.canRequest(a,opened,busy,pending)) { if(c.destructive(a)) pending=a; else calls.push(a); } }
function confirm() { const a=pending; pending=""; if(c.canConfirm(a,opened,busy)) calls.push(a); }
request("reboot"); request("poweroff"); eq(pending,"reboot"); eq(calls.length,0);
confirm(); confirm(); eq(calls.join(","),"reboot");
request("poweroff"); opened=false; confirm(); eq(calls.length,1); eq(pending,"");
opened=true; request("poweroff"); busy=true; confirm(); eq(calls.length,1);
busy=false; request("logout"); eq(calls.join(","),"reboot,logout");
console.log("PASS:",n,"interaction policy assertions; fake action transport only");
