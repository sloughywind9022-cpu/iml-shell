const assert=require("node:assert/strict"),fs=require("node:fs"),vm=require("node:vm"),path=require("node:path");
const c=vm.createContext({});
vm.runInContext(fs.readFileSync(path.join(__dirname,"../config/PollPolicy.js"),"utf8").replace(/^\.pragma library\s*/,""),c);
let n=0; function eq(a,b){assert.equal(a,b);n++;}
for(const [kind,fast,slow] of [["cpu",1000,10000],["memory",1000,10000],["gpu",2000,0],["temperature",2000,30000],["storage",10000,60000],["uptime",1000,15000],["network",1000,5000]]) {
 eq(c.interval(kind,true),fast);eq(c.interval(kind,false),slow);eq(slow===0||slow>=fast,true);
}
for(const opened of [true,false]) for(const compact of [true,false]) for(const show of [true,false])
 eq(c.resources(opened,compact,show),opened&&(!compact||show));
for(const foreground of [true,false])for(const busy of [true,false])eq(c.shouldRefresh(foreground,busy),foreground&&!busy);
eq(c.interval("invalid",true),0);
console.log("PASS:",n,"polling policy assertions");
