// Run with node tests/hardware_probe.test.js (no npm packages required).
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const path = require('node:path');
const {spawnSync} = require('node:child_process');
const hw = {};
vm.createContext(hw);
vm.runInContext(fs.readFileSync(path.join(__dirname, '../services/System/Hardware.js'), 'utf8')
    .replace(/^\.pragma library\s*/, ''), hw);

let count = 0;
function test(name, fn) { fn(); console.log('PASS ' + name); count++; }
const bl = hw.parseBacklight, gpu = hw.parseGpu, temp = hw.parseTemperature;
test('no backlight', () => assert.equal(bl('setter\t1\n', ''), null));
test('backlight discovery and deterministic preference', () => {
    const data = 'setter\t1\nbacklight\tacpi_video0\tfirmware\t5\t10\nbacklight\tamdgpu_bl1\traw\t60\t255\n';
    assert.equal(bl(data, '').name, 'amdgpu_bl1');
    assert.equal(bl(data, 'acpi_video0').name, 'acpi_video0');
    assert.equal(bl(data, 'missing').canSet, true);
});
test('read-only and invalid backlight', () => {
    assert.equal(bl('backlight\tintel_backlight\traw\t0\t100\n', '').canSet, false);
    assert.equal(bl('backlight\tbroken\traw\t\t0', ''), null);
});
test('NVIDIA partial telemetry (zero is valid)', () => {
    const d = gpu('nvidia\tGeForce RTX, 0, 100, 4096, 50, N/A, [N/A]\n');
    assert.equal(d.usage, 0); assert.equal(d.power, null); assert.equal(d.memoryTotal, 4096);
});
test('AMD DRM unit conversion', () => {
    const d = gpu('drm\tcard1\t0x1002\t27\t1073741824\t8589934592\t45000\t25000000\t100000000');
    assert.equal(d.usage, 27); assert.equal(d.memoryUsed, 1024); assert.equal(d.memoryTotal, 8192);
    assert.equal(d.temperature, 45); assert.equal(d.power, 25); assert.equal(d.powerLimit, 100);
});
test('Intel detected, missing telemetry stays null', () => {
    const d = gpu('drm\tcard0\t0x8086\t\t\t\t\t\t');
    assert.equal(d.name, 'Intel (card0)'); assert.equal(d.usage, null); assert.equal(d.memoryUsed, null);
});
test('multiple GPUs and absent GPU', () => {
    assert.equal(gpu('drm\tcard0\t0x8086\t\n' + 'nvidia\tDiscrete, 44, 1, 2, 60, 20, 90').name, 'Discrete');
    assert.equal(gpu(''), null);
    assert.equal(gpu('drm\tcard0\t0x1002\t101\t10\t0').usage, null);
});
test('Intel temperature and arbitrary core count', () => {
    const chip = {'Package id 0': {temp1_input: 64}};
    for (let i = 0; i < 16; i++) chip['Core ' + i] = {['temp' + (i + 2) + '_input']: 40 + i};
    const d = temp(JSON.stringify({'coretemp-isa-0001': chip}));
    assert.equal(d.cpu, 64); assert.equal(d.cores.length, 16);
});
test('AMD Tdie preferred over Tctl; ignore NVMe', () => {
    const d = temp(JSON.stringify({'k10temp-pci-0': {Tctl: {temp1_input: 70}, Tdie: {temp2_input: 60}}, 'nvme-pci-3': {CPU: {temp1_input: 99}}}));
    assert.equal(d.cpu, 60);
});
test('thermal fallback and no sensors', () => {
    assert.equal(temp('invalid\n--thermal--\n42000\n').cpu, 42);
    assert.equal(temp('{}\n--thermal--\n'), null);
});
test('CPU frequency kHz to MHz', () => {
    assert.equal(hw.parseFrequency('1000000\n3000000\n'), 2000);
    assert.equal(hw.parseFrequency('0\nN/A\n'), null);
});
test('power profiles without performance support', () => {
    const d = hw.parsePowerProfiles(' * balanced:\n    Driver: placeholder\n  power-saver:\n');
    assert.equal(d.active, 'balanced'); assert.equal(d.profiles.join(','), 'power-saver,balanced');
    assert.equal(hw.parsePowerProfiles('').profiles.length, 0);
});
for (const name of ['backlightProbe', 'gpuProbe', 'temperatureProbe', 'frequencyProbe']) {
    test(name + ' shell syntax', () => assert.equal(spawnSync('sh', ['-n', '-c', hw[name]]).status, 0));
    if (!process.argv.includes('--static-only')) test(name + ' read-only host smoke test', () => {
        const result = spawnSync('sh', ['-c', hw[name]], {timeout: 10000, encoding: 'utf8'});
        assert.equal(result.status, 0, result.stderr);
    });
}
console.log(count + ' tests passed');
