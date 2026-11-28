const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');

function clockRam(memory, oldOutput, [address, write, data]) {
  if (write) {
    memory[address] = data;
    return oldOutput;
  }
  return memory[address];
}

function ramSchedule() {
  const addresses = Array.from({length:16}, (_, i) => i);
  const reads = addresses.map(i => [i,0,0]);
  return [
    ...addresses.map(i => [i,1,17+11*i]),
    ...reads,
    ...addresses.flatMap(i => [[i,1,255-i],...reads])
  ];
}

function reference() {
  const memory=Array(16).fill(null); let output=null; return ramSchedule().map(row=>[...row, output=clockRam(memory,output,row)]);
}

const rows=reference();
assert.equal(rows.length,304); assert.equal(rows[15][3],null); assert.equal(rows[16][3],17); assert.equal(rows.at(-1)[3],240);
const useReference=process.argv.includes('--reference');
const values=useReference?rows:JSON.parse(fs.readFileSync(path.join(__dirname,'vectors.json'),'utf8'));
assert.deepEqual(values,rows,'RTL samples diverged from the reference');
const template=fs.readFileSync(path.join(__dirname,'lab.html'),'utf8');
assert.equal(template.split('__LAB_DATA__').length,2);
const html=template.replace('__LAB_DATA__',()=>JSON.stringify({source:useReference?'reference':'rtl',values}));
const output=useReference?path.join(__dirname,'preview.html'):path.join(__dirname,'dist','index.html');
fs.mkdirSync(path.dirname(output),{recursive:true});
fs.writeFileSync(output,html);
console.log('Validated '+values.length+' '+(useReference?'reference':'RTL')+' records');
