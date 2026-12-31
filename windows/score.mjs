// JSON numbers on stdin, never prompts, chat transcripts or API credentials.
import { readFileSync } from "node:fs";
import { analyzeGlobalOutputs } from "../vendor/ModelTrace/fingerprint-core.mjs";
const bank = JSON.parse(readFileSync(new URL("../vendor/ModelTrace/unified_bank.json", import.meta.url)));
const samples = JSON.parse(readFileSync(0, "utf8"));
if (!Array.isArray(samples) || ![1,2,3].includes(samples.length) ||
    !samples.every(a => Array.isArray(a) && a.length >= 80 && a.length <= 420 &&
        a.every(n => Number.isInteger(n) && n >= 1 && n <= 355))) throw Error("Invalid sample");
const result = analyzeGlobalOutputs(samples.map(a => ({text: JSON.stringify(a)})), bank);
console.log(JSON.stringify({
  accepted: result.accepted_model,
  ranking: result.results.slice(0,3).map(({model,in_library_probability}) => [model,in_library_probability])
}));
