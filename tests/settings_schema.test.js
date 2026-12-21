// Parser and service logic fixtures, no QML runtime or actual settings writes.
const assert = require('node:assert/strict')
const fs = require('node:fs')
const path = require('node:path')
const vm = require('node:vm')
const root = path.resolve(__dirname, '..')
const schema = {}
vm.createContext(schema)
vm.runInContext(fs.readFileSync(path.join(root, 'config/SettingsSchema.js'), 'utf8').replace(/^\.pragma library\s*/, ''), schema)
let count = 0
function test(name, fn) { fn(); console.log('PASS ' + name); count++ }
const json = x => JSON.stringify(x)
test('fresh defaults match example', () => assert.equal(json(schema.defaults()), json(JSON.parse(fs.readFileSync(path.join(root,'config/settings.example.json'),'utf8')))))
test('partial v1 merges missing values', () => {
    const p = schema.parse('{"schemaVersion":1,"controls":{"volumeStep":12}}')
    assert.equal(p.ok, true); assert.equal(p.value.controls.volumeStep,12); assert.equal(p.value.controls.brightnessStep,5)
})
test('legacy flat v0 migrates without mutation', () => {
    const p = schema.parse('{"volumeStep":10,"hoverCloseDelayMs":500}')
    assert.equal(p.ok,true); assert.equal(p.migrated,true); assert.equal(p.value.schemaVersion,1); assert.equal(p.value.behavior.hoverCloseDelayMs,500)
})
for (const [name, value] of [
    ['corrupt JSON','{"schemaVersion":'], ['future version','{"schemaVersion":2}'],
    ['invalid type','{"schemaVersion":1,"controls":{"volumeStep":"5"}}'],
    ['out of range','{"schemaVersion":1,"controls":{"brightnessStep":100}}'],
    ['negative delay','{"schemaVersion":1,"behavior":{"hoverCloseDelayMs":-1}}'],
    ['unknown key','{"schemaVersion":1,"controls":{"shadow":true}}'],
    ['nonobject','null'], ['prototype key','{"schemaVersion":1,"__proto__":{}}']
]) test(name, () => assert.equal(schema.parse(value).ok,false))
test('bounds and immutable update', () => {
    const old = schema.defaults()
    for (const [key,value] of [['controls.volumeStep','1'],['controls.brightnessStep','25'],['behavior.hoverCloseDelayMs','0'],['behavior.hoverCloseDelayMs','2000']])
        assert.equal(schema.update(old,key,value).ok,true)
    assert.equal(old.controls.volumeStep,5)
    assert.equal(schema.update(old,'controls.volumeStep','0').ok,false)
    assert.equal(schema.update(old,'__proto__.bad','1').ok,false)
})
test('settings service preserves last valid sample and gates writes', () => {
    const s = fs.readFileSync(path.join(root,'config/Settings.qml'),'utf8')
    const body = s.slice(s.indexOf('function ingest'),s.indexOf('    Component.onCompleted:'))
    const writes=[]
    const ctx={Schema:schema, values:schema.defaults(), ready:false, writable:false, saving:false,
        status:'loading', lastError:'', settingsPath:'/fixture', pendingValues:null,
        settingsFile:{setText:x=>writes.push(x),reload:()=>{}},console:{warn:()=>{}}}
    vm.createContext(ctx); vm.runInContext(body,ctx)
    assert.equal(ctx.setValue('controls.volumeStep','10'),'read-only')
    ctx.ingest('{"schemaVersion":1,"controls":{"volumeStep":8}}')
    assert.equal(ctx.values.controls.volumeStep,8)
    ctx.ingest('{oops')
    assert.equal(ctx.status,'invalid'); assert.equal(ctx.values.controls.volumeStep,8)
    assert.equal(ctx.setValue('controls.volumeStep','10'),'read-only')
    assert.equal(writes.length,0)
    ctx.ingest('{"schemaVersion":1}')
    assert.equal(ctx.setValue('controls.volumeStep','10'),'accepted')
    assert.equal(ctx.values.controls.volumeStep,5)
    assert.equal(JSON.parse(writes[0]).controls.volumeStep,10)
    assert.equal(ctx.setValue('controls.volumeStep','15'),'busy')
})
console.log(count+' tests passed')
