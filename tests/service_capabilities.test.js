const fs = require("node:fs"), vm = require("node:vm"), assert = require("node:assert/strict");
const path = require("node:path");
const root = path.resolve(__dirname, "..");
const context = vm.createContext({});
const read = p => fs.readFileSync(path.join(root,p),"utf8");
vm.runInContext(read("services/System/Availability.js").replace(/^\.pragma library\s*/,""),context);
let count = 0;
function equal(actual, expected) {
    assert.deepEqual(JSON.parse(JSON.stringify(actual)), expected);
    count++;
}
const sample = context.counterSample;
equal(sample(-1,0,"1234",1000),{previous:1234,timestamp:1000,speed:0,available:false});
equal(sample(1234,1000,"1001234",2000),{previous:1001234,timestamp:2000,speed:1,available:true});
equal(sample(1234,1000,"1234",2000).available,true);
equal(sample(1234,1000,"1234",2000).speed,0);
equal(sample(1234,1000,"12",2000).available,false);
equal(sample(1234,1000,"1234",1000).available,false);
for (const bad of ["", "-10", "NaN", "1x", "9007199254740992", "0.1"])
    equal(sample(1,1000,bad,2000),{previous:-1,timestamp:0,speed:0,available:false});
equal(context.notificationOwner("u 123\n",123),"iml");
equal(context.notificationOwner("u 321",123),"external");
for (const bad of ["", "u 0", "u xyz", "123", "u 1 extra"])
    equal(context.notificationOwner(bad,123),"unknown");
equal(context.notificationOwner("u 123",0),"unknown");
equal(context.preferredWifi([]),null);
equal(context.preferredWifi([{name:"wlan0"},{name:"wlan1",networks:{values:[{connected:true}]}}]).name,"wlan1");
equal(context.preferredWired([{name:"eth0",connected:false},{name:"eth1",connected:true}]).name,"eth1");
equal(context.uniqueNetworks([{name:"__proto__",signalStrength:.9},{name:"__proto__",connected:true,signalStrength:.4},
    {name:"constructor",signalStrength:.8},null,{name:"",signalStrength:1}]).map(n=>n.name),["__proto__","constructor"]);
equal(context.uniqueNetworks([{name:"a",signalStrength:1},{name:"a",connected:true,signalStrength:.2}])[0].connected,true);
const memory = read("services/System/Memory.qml").split("function parseMemory")[1].split("readMemory: Process")[0];
const m = vm.createContext({service:{}});
vm.runInContext("function parseMemory"+memory,m);
m.parseMemory("MemTotal: 1048576 kB\nMemAvailable: 524288 kB");
equal(m.service.available,true);
equal(m.service.usage,50);
for (const bad of ["","MemTotal: 0 kB\nMemAvailable: 0 kB","MemTotal: 100 kB","MemTotal: 100 kB\nMemAvailable: 101 kB"]) {
    m.parseMemory(bad); equal(m.service.available,false);
}
console.log("PASS: "+count+" service capability assertions (mock data only)");
