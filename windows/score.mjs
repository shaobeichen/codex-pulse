// Only the independent numeric answer and challenge metadata enter the scorer.
import { readFileSync } from "node:fs";
import { analyzeGlobalOutputs } from "../vendor/ModelTrace/fingerprint-core.mjs";
import "../vendor/ModelTrace/guard.js";
import "../vendor/Dubias/detector.js";
import "../shared/single.js";
const resource = path => readFileSync(new URL("../"+path, import.meta.url));
const bank = JSON.parse(resource("vendor/ModelTrace/unified_bank.json"));
const input = JSON.parse(readFileSync(0, "utf8"));
if (Array.isArray(input)) {
  if (![1,2,3].includes(input.length) || !input.every(a => Array.isArray(a) &&
      a.length >= 80 && a.length <= 420 && a.every(n => Number.isInteger(n) && n >= 1 && n <= 355)))
    throw Error("Invalid sample");
  const result = analyzeGlobalOutputs(input.map(a => ({text: JSON.stringify(a)})), bank);
  if (result.used_outputs !== input.length) throw Error("Incomplete sample");
  console.log(JSON.stringify({
    accepted: result.accepted_model,
    ranking: result.results.slice(0,1).map(({model,in_library_probability}) => [model,in_library_probability])
  }));
} else {
  const check = input.samples ? checkTriple : checkFingerprint;
  console.log(JSON.stringify(check(input, analyzeGlobalOutputs, bank,
    resource("vendor/Dubias/shared_detector.bin"))));
}
