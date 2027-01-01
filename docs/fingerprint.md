# One request, two fingerprint checks

Pulse asks the signed-in Codex CLI for one sequence of integers. Both scorers see the same validated answer, the same order and the same requested length. No chat, API key or sample is sent to either project. This is a separate CLI invocation with user configuration ignored. Custom routing, conversation context and the server behind a previous answer may differ.

## What runs

| Component | Input and result |
| --- | --- |
| [ModelTrace Guard](https://github.com/xqy2006/ModelTrace/tree/9dfc8ae9e6a162b5a7f27e088bf7db7e2ecca6ab/codex-plugin/modeltrace-guard/scripts) | The task and final output instructions follow the UI language (English, Chinese or Japanese). The requested length is 292–332. Guard validates the literal integers, including its count tolerance and optional JSON fence. Its original 23-model bank and scorer receive the requested count. The first-check classifier compares the top pick with the requested model using the top row's `probability`. |
| [Dubias](https://github.com/Ikaleio/dubias/blob/a83878c97a1f4a99168e02ad1b4f760ea99dde1e/shared/shared-detector.ts) | The upstream 90-model detector runs `analyzeSharedOutputs` with `allowPartial: true`. It applies its own count cutoff, sequence checks and replay detection. A single sample can give a partial ranking or no ranking. It has no calibrated percentage. |
| [Pulse display rules](../shared/single.js) | Exact reference replays, atypical sequences and conflicting top picks suppress the model and percentage. With matching top picks, an inconclusive Guard result shows a tentative candidate without a percentage. Only a compatible or difference signal shows Guard's weight. No averaging. |

Guard calls a matching top pick compatible at a weight of at least 0.50. A difference signal requires a different top pick with weight at least 0.80, the requested model at most 0.15 and a gap of at least 0.65. The weight does not measure the chance of model substitution. Fingerprints never change the answer-quality light.

Pulse does not fork a live task, repeat Guard checkpoints, or perform the three-challenge Dubias web flow. The optional three-request Mac check is a separate ModelTrace batch. The web service can change independently of the pinned code.

## Reproduce the comparison

Use Node.js 22.21.1 and check out [ModelTrace](https://github.com/xqy2006/ModelTrace/tree/9dfc8ae9e6a162b5a7f27e088bf7db7e2ecca6ab) and [Dubias](https://github.com/Ikaleio/dubias/tree/a83878c97a1f4a99168e02ad1b4f760ea99dde1e) at those exact commits next to this repository. Run from the Pulse repository root.

```sh
node --experimental-strip-types scripts/verify-fingerprint.mjs ../ModelTrace/codex-plugin/modeltrace-guard ../dubias
python3 -m unittest discover -s tests
# macOS with Swift
sh mac/test.sh --core
```

The [14 cases](../tests/fingerprint.json) exercise agreement, disagreement, weak evidence, conflicting rankings, exact replay, atypical numbers, a fenced array, both count boundaries and malformed replies. The first five use trimmed, reversed or unchanged Dubias reference rows (MIT, copyright 2026 xqy2006). The others use synthetic inputs. These fixtures test implementation parity only. They cannot estimate real-world accuracy.

The verifier checks file hashes and runs the pinned upstream source against the Windows scoring entry point with the full Dubias bank. Mac tests use the same expected outputs through JavaScriptCore. A model name, decision or displayed status change fails the tests. Cross-runtime floating-point comparisons allow rounding differences below 1e-9.

To regenerate the bundled code with esbuild 0.27.7 on PATH, run `node scripts/vendor-fingerprint.mjs ../ModelTrace/codex-plugin/modeltrace-guard ../dubias`. The bundle contains the upstream detector, its binary parameters and the bank fields used by its scoring path. Run the comparison again after regeneration.
