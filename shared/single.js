// Both desktops call this entry point with the same raw, independent reply.
// Never average the two rankings. Dubias provides no single-sample probability.
globalThis.checkFingerprint = function (input, analyzeGlobalOutputs, bank, detectorBytes) {
  const {text, count, model} = input;
  if (!Number.isInteger(count) || count < 292 || count > 332 ||
      !bank.models.some(m => m.id === model)) throw Error("Invalid challenge");
  let numbers;
  try {
    numbers = Guard.validateNumbers(text, count);
  } catch (err) {
    if (err.code === 'MODELTRACE_PROBE_OUTPUT') return {error:'retry'};
    throw err;
  }
  const outputs = [{text:JSON.stringify(numbers), expected_count:count}];
  const mt = analyzeGlobalOutputs(outputs, bank);
  const guard = Guard.classifySample(mt, model);
  const detector = Dubias.decodeDetector(detectorBytes);
  const du = Dubias.analyzeSharedOutputs(outputs, Dubias.bank, detector, {allowPartial:true});
  if (mt.used_outputs !== 1 || du.used_outputs !== 1 || du.probability != null ||
      !['partial','not_model'].includes(du.decision) ||
      !Number.isFinite(guard.closedSetWeight) || guard.closedSetWeight < 0 || guard.closedSetWeight > 1)
    throw Error('Unexpected fingerprint response');

  const replay = !!du.replay?.references.some(ref => ref.edits === 0);
  let label = 'singleWeak';
  if (replay) label = 'fpReplay';
  else if (du.decision === 'not_model') label = 'fpShape';
  else if (du.prediction !== guard.prediction) label = 'fpSplit';
  else if (guard.outcome === 'compatible') label = 'fpMatch';
  else if (guard.outcome === 'difference_signal') label = 'fpDiff';
  return {label, model:guard.prediction, weight:guard.closedSetWeight,
          outcome:guard.outcome, dubias:du.prediction || null, decision:du.decision, replay};
};

// The desktop action collects one complete Dubias triple. The individual
// Guard checks use the same validated answers, never additional requests.
globalThis.checkTriple = function ({samples, model}, analyzeGlobalOutputs, bank, detectorBytes) {
  if (!bank.models.some(entry => entry.id === model) || !Array.isArray(samples) ||
      samples.length !== 3 || new Set(samples.map(s => s.count)).size !== 3 ||
      samples.some(s => !Number.isInteger(s.count) || s.count < 292 || s.count > 332))
    throw Error("Invalid challenge set");
  let outputs;
  try {
    outputs = samples.map(({text,count}) => ({
      text: JSON.stringify(Guard.validateNumbers(text, count)), expected_count:count
    }));
  } catch (error) {
    if (error.code === 'MODELTRACE_PROBE_OUTPUT') return {error:'retry'};
    throw error;
  }
  const detector = Dubias.decodeDetector(detectorBytes);
  const du = Dubias.analyzeSharedOutputs(outputs, Dubias.bank, detector);
  if (du.used_outputs !== 3) return {error:'retry'};
  if (du.decision === 'not_model') return {error:'fpShape'};
  if (du.replay?.references.some(r => r.edits === 0) || du.replay?.pairs.some(r => r.edits === 0))
    return {error:'fpReplay'};
  if (!du.prediction || du.probability_status !== 'reference_calibrated' ||
      !Number.isFinite(du.probability) || du.probability < 0 || du.probability > 1)
    throw Error("Uncalibrated fingerprint");
  const mt = analyzeGlobalOutputs(outputs,bank);
  if (mt.used_outputs !== 3) throw Error("Incomplete fingerprint");
  const guards = outputs.map(row => Guard.classifySample(analyzeGlobalOutputs([row],bank),model));
  const match = du.prediction === model;
  const evidence = match ? 'compatible' : 'difference_signal';
  const support = guards.filter(g => g.prediction === du.prediction && g.outcome === evidence).length;
  // Only corroborated results get match/mismatch wording. Never combine percentages.
  const sameTop = mt.prediction === du.prediction;
  const confirmed = sameTop && (mt.accepted_model === du.prediction || support >= 2);
  return {model:du.prediction, weight:du.probability, label:confirmed ? (match?'consistent':'mismatch') :
          (sameTop?'likely':'mixed'), trace:mt.prediction, support};
};
