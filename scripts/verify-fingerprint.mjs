// Node 22.15+ with --experimental-strip-types. No CLI requests or network.
// Args: path to pinned modeltrace-guard, path to pinned dubias.
import { readFileSync } from 'node:fs';
import { registerHooks } from 'node:module';
import { createHash } from 'node:crypto';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';

const [mt,du] = process.argv.slice(2).map(p => resolve(p));
const json = p => JSON.parse(readFileSync(p));
const meta = json('vendor/Dubias/provenance.json');
for (const [name, expected] of Object.entries({...meta.inputs,...meta.bundled})) {
  const file = name.replace(/^modeltrace-guard\//,mt+'/').replace(/^dubias\//,du+'/');
  assert.equal(createHash('sha256').update(readFileSync(file)).digest('hex'),expected,name);
}
// Upstream uses extensionless TypeScript imports in the web build.
const url = p => pathToFileURL(p).href;
registerHooks({resolve(specifier,context,next) {
  if (context.parentURL?.startsWith(url(du+'/shared/')) && /^\.\/[\w-]+$/.test(specifier))
    return next(specifier+'.ts',context);
  return next(specifier,context);
}});
const {analyzeGlobalOutputs} = await import(url(mt+'/scripts/fingerprint-core.mjs'));
const {validateNumbers,classifySample} = await import(url(mt+'/scripts/state.mjs'));
const {analyzeSharedOutputs} = await import(url(du+'/shared/shared-detector.ts'));
const {decodeDetector} = await import(url(du+'/shared/detector-codec.ts'));
const bank = json(mt+'/assets/unified_bank.json');
const fullBank = json(du+'/data/unified_bank.json');
const detector = decodeDetector(readFileSync(du+'/data/shared_detector.bin'));
const cases = json('tests/fingerprint.json');
const reference = id => {
  const r = detector.rerank[detector.model_ids.indexOf(id)];
  return r.slice(2,2+r[1]);
};
const fixtures = ['gpt-6.3-astra','gpt-5.6-terra','gpt-6.3-astra','gpt-6.2-astra','gpt-6.3-astra'];
for (const [i, id] of fixtures.entries()) {
  const seq = reference(id);
  const sample = i < 2 ? seq.slice(10) : i < 4 ? seq.reverse() : seq;
  assert.deepEqual(JSON.parse(cases[i].text),sample);
}
for (const c of cases) {
  const {text,count,model} = c;
  const actual = JSON.parse(execFileSync(process.execPath,['windows/score.mjs'],{
    input:JSON.stringify({text,count,model}), encoding:'utf8'
  }));
  let values;
  try { values = validateNumbers(text,count); }
  catch (err) {
    assert.equal(err.code,'MODELTRACE_PROBE_OUTPUT');
    assert.deepEqual(actual,{error:'retry'});
    assert.equal(c.label,'retry');
    continue;
  }
  const input = [{text:JSON.stringify(values),expected_count:count}];
  const guard = classifySample(analyzeGlobalOutputs(input,bank),model);
  const result = analyzeSharedOutputs(input,fullBank,detector,{allowPartial:true});
  assert.equal(actual.model,guard.prediction);
  assert.equal(actual.outcome,guard.outcome);
  assert.equal(actual.weight,guard.closedSetWeight);
  assert.equal(actual.dubias,result.prediction || null);
  assert.equal(actual.decision,result.decision);
  assert.equal(result.probability,null);
  assert.equal(actual.replay,!!result.replay?.references.some(r=>!r.edits));
  assert.equal(actual.label,c.label);
  assert.deepEqual(actual,c.result);
}
console.log('Verified',cases.length,'offline cases against both upstream sources. No accuracy estimate.');

// Verify the desktop action against the unbundled three-response ranker,
// including the upstream WebAssembly shortlist pass and calibration.
const triples = json('tests/triples.json');
for (const {input, result} of triples) {
  const actual = JSON.parse(execFileSync(process.execPath,['windows/score.mjs'],{
    input:JSON.stringify(input), encoding:'utf8'
  }));
  const outputs = input.samples.map(({count,text}) => ({
    text:JSON.stringify(validateNumbers(text,count)),expected_count:count
  }));
  const duResult = analyzeSharedOutputs(outputs,fullBank,detector);
  const mtResult = analyzeGlobalOutputs(outputs,bank);
  if (duResult.decision === 'not_model') assert.equal(actual.error,'fpShape');
  else if (duResult.probability === null) {
    assert.equal(duResult.evidence.method,'exact-replay');
    assert.equal(actual.error,'fpReplay');
  } else {
    assert.equal(actual.model,duResult.prediction);
    assert.equal(actual.weight,duResult.probability);
    assert.equal(actual.trace,mtResult.prediction);
    const target = actual.model === input.model ? 'compatible' : 'difference_signal';
    const checks = outputs.map(row=>classifySample(analyzeGlobalOutputs([row],bank),input.model));
    assert.equal(actual.support,checks.filter(g=>g.prediction===actual.model && g.outcome===target).length);
  }
  assert.deepEqual(actual,result);
}
console.log('Verified',triples.length,'complete triples against both upstream sources.');
