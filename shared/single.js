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
