// CDAR validator — the official FNFE BR-FR-CDV schematron, compiled to a SEF and run
// client-side by Saxon-JS, plus the preserved XSD structural pass (root sequence /
// cardinality) that the .sch does not cover. Replaces the hand-written TS port.
//
// The SEF (src/generated/cdar-validation-sef.ts) and the Saxon-JS browser build
// (public/saxonjs/SaxonJS2.js) are both bundled; nothing is fetched at runtime.

import { CDAR_VALIDATION_SEF } from '@/generated/cdar-validation-sef';

// Load the Saxon-JS browser build once, client-side only (SSR/prerender skips: no document).
// validateCdar reads globalThis.SaxonJS and reports an error finding if it is not yet loaded.
if (typeof document !== 'undefined' && !document.getElementById('saxonjs-browser')) {
  const s = document.createElement('script');
  s.id = 'saxonjs-browser';
  s.src = '/saxonjs/SaxonJS2.js';
  document.head.appendChild(s);
}

export interface Finding { rule: string; level: 'error' | 'warning'; message: string }

const RSM = 'urn:un:unece:uncefact:data:standard:CrossDomainAcknowledgementAndResponse:100';
const SVRL = 'http://purl.oclc.org/dsdl/svrl';

// Structural pass derived from CrossDomainAcknowledgementAndResponse_100pD22B.xsd:
// sequence = ExchangedDocumentContext (0..1), ExchangedDocument (1), AcknowledgementDocument (1..n).
function structuralFindings(root: Element): Finding[] {
  const out: Finding[] = [];
  const err = (rule: string, message: string) => out.push({ rule, level: 'error', message });
  const rootKids = Array.from(root.children).filter(e => e.namespaceURI === RSM || e.prefix === 'rsm');
  const names = rootKids.map(e => e.localName);
  const allowed = ['ExchangedDocumentContext', 'ExchangedDocument', 'AcknowledgementDocument'];
  for (const n of names) if (!allowed.includes(n)) err('XSD-structure', `Elément racine inattendu : ${n}.`);
  const seen: string[] = [];
  let prevIdx = -1;
  for (const n of names) {
    const idx = allowed.indexOf(n);
    if (idx < prevIdx) err('XSD-structure', `Ordre XSD violé : ${n} après ${seen[seen.length - 1]}.`);
    prevIdx = Math.max(prevIdx, idx);
    seen.push(n);
  }
  if (!names.includes('ExchangedDocument')) err('XSD-structure', 'rsm:ExchangedDocument manquant (cardinalité 1).');
  if (!names.includes('AcknowledgementDocument')) err('XSD-structure', 'rsm:AcknowledgementDocument manquant (cardinalité 1..n).');
  if (names.filter(n => n === 'ExchangedDocument').length > 1) err('XSD-structure', 'rsm:ExchangedDocument en double (cardinalité 1).');
  if (names.filter(n => n === 'ExchangedDocumentContext').length > 1) err('XSD-structure', 'rsm:ExchangedDocumentContext en double (cardinalité 0..1).');
  return out;
}

// SVRL -> Finding. rule = svrl:failed-assert/@id (the .sch assert id, e.g. BR-FR-CDV-10_MDT-87);
// level = 'warning' when @flag="warning", else 'error' (the .sch uses flag="fatal" for errors).
function svrlToFindings(svrl: string): Finding[] {
  const doc = new DOMParser().parseFromString(svrl, 'application/xml');
  const out: Finding[] = [];
  const asserts = doc.getElementsByTagNameNS(SVRL, 'failed-assert');
  for (let i = 0; i < asserts.length; i++) {
    const a = asserts[i];
    const flag = a.getAttribute('flag');
    const textEl = a.getElementsByTagNameNS(SVRL, 'text')[0];
    out.push({
      rule: a.getAttribute('id') ?? '',
      level: flag === 'warning' ? 'warning' : 'error',
      message: (textEl?.textContent ?? '').replace(/\s+/g, ' ').trim(),
    });
  }
  return out;
}

export function validateCdar(xml: string): Finding[] {
  const out: Finding[] = [];
  const err = (rule: string, message: string) => out.push({ rule, level: 'error', message });

  const doc = new DOMParser().parseFromString(xml, 'application/xml');
  if (doc.querySelector('parsererror')) {
    const pe = doc.querySelector('parsererror');
    err('XML', 'Le document n’est pas du XML bien formé : ' + (pe?.textContent ?? '').trim().slice(0, 200));
    return out;
  }
  const root = doc.documentElement;
  if (root.localName !== 'CrossDomainAcknowledgementAndResponse') {
    err('XML', `Racine attendue rsm:CrossDomainAcknowledgementAndResponse, trouvée ${root.localName}.`);
    return out;
  }

  out.push(...structuralFindings(root));

  // Run the compiled official schematron (SEF) under Saxon-JS.
  const SaxonJS = (globalThis as { SaxonJS?: { transform: (o: unknown) => { principalResult?: string; result?: string } } }).SaxonJS;
  if (!SaxonJS) {
    err('saxon-js', 'Moteur Saxon-JS non chargé (public/saxonjs/SaxonJS2.js manquant).');
    return out;
  }
  try {
    const r = SaxonJS.transform({
      stylesheetText: CDAR_VALIDATION_SEF,
      sourceText: xml,
      destination: 'serialized',
      // The compiled stylesheet normalizes missing base URIs to '' (compile step 2b),
      // so no doc-base-uri option is needed for sourceText.
    });
    out.push(...svrlToFindings(String(r.principalResult ?? r.result ?? '')));
  } catch (e) {
    err('saxon-js', 'Échec de la transformation Saxon-JS : ' + (e instanceof Error ? e.message : String(e)));
  }
  return out;
}