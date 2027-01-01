# One click, three samples, one verdict

Each click starts three independent Codex CLI requests with distinct requested lengths. Both scorers receive the same three validated answers in order with their requested lengths. No chat, API key or sample is sent to either project. Each CLI invocation ignores the user configuration. Custom routing, conversation context and the server behind a previous answer may differ.

## What runs

| Component | Input and result |
| --- | --- |
| [ModelTrace Guard](https://github.com/xqy2006/ModelTrace/tree/9dfc8ae9e6a162b5a7f27e088bf7db7e2ecca6ab/codex-plugin/modeltrace-guard/scripts) | The task and final output instructions follow the UI language (English, Chinese or Japanese). The requested length is 292–332. Guard validates the literal integers, including its count tolerance and optional JSON fence. Its original 23-model bank and scorer receive the requested count. The first-check classifier compares the top pick with the requested model using the top row's `probability`. |
| [Dubias](https://github.com/Ikaleio/dubias/blob/a83878c97a1f4a99168e02ad1b4f760ea99dde1e/shared/shared-detector.ts) | The upstream 90-model detector runs `analyzeSharedOutputs` on all three sequences, including the sequence gate, replay checks, WebAssembly reranking and calibration. Its top candidate and relative library weight are the only ones shown. |
| [Pulse display rules](../shared/single.js) | ModelTrace scores the complete batch and Guard checks each sample. If both rankers agree and ModelTrace accepts the candidate or at least two individual Guard checks support it, Pulse reports a match or possible mismatch. Otherwise the candidate is marked tentative or disputed. Invalid, atypical or exactly repeated samples yield no attribution. |

Guard calls a matching top pick compatible at a weight of at least 0.50. A difference signal requires a different top pick with weight at least 0.80, the requested model at most 0.15 and a gap of at least 0.65. The weight does not measure the chance of model substitution. Fingerprints never change the answer-quality light.

Pulse uses the pinned scoring engines locally. Sampling uses independent prompts derived from Guard, without forking a live task or reusing chat history. The website may use different prompts or reference data. No automatic retries run.

## Reproduce the comparison

Use Node.js 22.21.1 and check out [ModelTrace](https://github.com/xqy2006/ModelTrace/tree/9dfc8ae9e6a162b5a7f27e088bf7db7e2ecca6ab) and [Dubias](https://github.com/Ikaleio/dubias/tree/a83878c97a1f4a99168e02ad1b4f760ea99dde1e) at those exact commits next to this repository. Run from the Pulse repository root.

```sh
node --experimental-strip-types scripts/verify-fingerprint.mjs ../ModelTrace/codex-plugin/modeltrace-guard ../dubias
python3 -m unittest discover -s tests
# macOS with Swift
sh mac/test.sh --core
```

The [seven full checks](../tests/triples.json) exercise all four display outcomes, exact reference and cross-answer repeats, and atypical sequences. They use transformed Dubias reference rows and synthetic numbers. The [14 individual cases](../tests/fingerprint.json) exercise agreement, disagreement, weak evidence, conflicting rankings, exact replay, atypical numbers, a fenced array, both count boundaries and malformed replies. The first five use trimmed, reversed or unchanged Dubias reference rows (MIT, copyright 2026 xqy2006). The others use synthetic inputs. These fixtures test implementation parity only. They cannot estimate real-world accuracy.

The verifier checks file hashes and runs the pinned upstream source against the Windows scoring entry point with the full Dubias bank. Mac tests use the same expected outputs through JavaScriptCore. A model name, decision or displayed status change fails the tests. Cross-runtime floating-point comparisons allow rounding differences below 1e-9.

To regenerate the bundled code with esbuild 0.27.7 on PATH, run `node scripts/vendor-fingerprint.mjs ../ModelTrace/codex-plugin/modeltrace-guard ../dubias`. The bundle contains the upstream detector, its binary parameters and the bank fields used by its scoring path. Run the comparison again after regeneration.

## How often does one label get mistaken for another?

The [89-candidate Dubias report](https://github.com/Ikaleio/dubias/blob/fec1f13a4a747eddbe6b787dd07d4d70a6eb5c08/holdout/report/latest.md) contains two complete groups labeled GPT-6.2 Sol and two labeled GPT-6.3 Astra. No group ranked the other label first. All four groups carried an insufficient-evidence flag. These four results cannot estimate the error rate for a Codex subscription, a particular reasoning effort, or Pulse's bundled 90-candidate detector.

Run `python3 scripts/check-holdout.py` to download the pinned public report, verify its checksum and count both directions. For offline use, pass the [downloaded JSON](https://raw.githubusercontent.com/Ikaleio/dubias/fec1f13a4a747eddbe6b787dd07d4d70a6eb5c08/holdout/report/latest.json) as a file argument. This reads published rankings without running a model. First-pass and complete evaluations share inputs, so count each group once.
