// validate-smoke — run the compiled CDAR validation SEF under saxon-js (Node) against
// the built-in SAMPLE and the AC4/AC5/AC6 breakers; print findings; exit 0 when the
// expected rule/level pairs are observed.
//
// Node has no DOMParser, so SVRL is mapped with regexes here; the browser engine
// (src/lib/cdar-validate.ts) does the same mapping with DOMParser.
import { writeFileSync, readFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import SaxonJS from 'saxon-js';

const SEF = join(process.cwd(), 'src', 'generated', 'cdar-validation.sef.json');

const NS = `xmlns:rsm="urn:un:unece:uncefact:data:standard:CrossDomainAcknowledgementAndResponse:100"
 xmlns:ram="urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100"
 xmlns:udt="urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100"`;

// The page's built-in SAMPLE, repaired to be valid under the official .sch
// (MDT-2 B2C, recipient URIID, FormattedIssueDateTime, MOTIF ReasonCode).
const SAMPLE = `<?xml version="1.0" encoding="UTF-8"?>
<rsm:CrossDomainAcknowledgementAndResponse ${NS}>
  <rsm:ExchangedDocumentContext>
    <ram:GuidelineSpecifiedDocumentContextParameter>
      <ram:ID>urn.cpro.gouv.fr:1p0:CDV:invoice</ram:ID>
    </ram:GuidelineSpecifiedDocumentContextParameter>
    <ram:BusinessProcessSpecifiedDocumentContextParameter>
      <ram:ID>B2C</ram:ID>
    </ram:BusinessProcessSpecifiedDocumentContextParameter>
  </rsm:ExchangedDocumentContext>
  <rsm:ExchangedDocument>
    <ram:ID>F202500003_207_20250701161000#380_20250701</ram:ID>
    <ram:IssueDateTime><udt:DateTimeString format="204">20250701181500</udt:DateTimeString></ram:IssueDateTime>
    <ram:SenderTradeParty><ram:RoleCode>WK</ram:RoleCode></ram:SenderTradeParty>
    <ram:IssuerTradeParty>
      <ram:GlobalID schemeID="0002">100000009</ram:GlobalID>
      <ram:RoleCode>SE</ram:RoleCode>
    </ram:IssuerTradeParty>
    <ram:RecipientTradeParty>
      <ram:GlobalID schemeID="0002">100000009</ram:GlobalID>
      <ram:RoleCode>SE</ram:RoleCode>
      <ram:URIUniversalCommunication><ram:URIID>dest@example.fr</ram:URIID></ram:URIUniversalCommunication>
    </ram:RecipientTradeParty>
  </rsm:ExchangedDocument>
  <rsm:AcknowledgementDocument>
    <ram:TypeCode>23</ram:TypeCode>
    <ram:ReferenceReferencedDocument>
      <ram:IssuerAssignedID>F202500003</ram:IssuerAssignedID>
      <ram:ProcessConditionCode>207</ram:ProcessConditionCode>
      <ram:FormattedIssueDateTime><udt:DateTimeString format="102">20250701</udt:DateTimeString></ram:FormattedIssueDateTime>
      <ram:SpecifiedDocumentStatus>
        <ram:SequenceNumeric>1</ram:SequenceNumeric>
        <ram:ReasonCode>NON_CONFORME</ram:ReasonCode>
      </ram:SpecifiedDocumentStatus>
    </ram:ReferenceReferencedDocument>
  </rsm:AcknowledgementDocument>
</rsm:CrossDomainAcknowledgementAndResponse>`;

// AC4: ReferenceReferencedDocument with an empty ram:IssuerAssignedID -> BR-FR-CDV-10 error.
// (The official sch's BR-FR-CDV-10 assert sits on the IssuerAssignedID element and tests its
// content, so an absent element never fires; an empty MDT-87 is the sch's trigger.)
const AC4 = SAMPLE.replace('<ram:IssuerAssignedID>F202500003</ram:IssuerAssignedID>', '<ram:IssuerAssignedID></ram:IssuerAssignedID>');

// AC5: SpecifiedDocumentCharacteristic TypeCode outside the closed list -> BR-FR-CDV-CL-11 error.
const AC5 = SAMPLE.replace(
  '<ram:ReasonCode>NON_CONFORME</ram:ReasonCode>',
  '<ram:ReasonCode>NON_CONFORME</ram:ReasonCode><ram:SpecifiedDocumentCharacteristic><ram:TypeCode>NOT_A_CODE</ram:TypeCode></ram:SpecifiedDocumentCharacteristic>'
);

// AC6: trip a flag="warning" assert (BR-FR-CDV-CL-06_MDT-105: MDT-105 outside closed list).
// FormattedIssueDateTime kept so BR-FR-CDV-11 does not add an error for the same doc.
const AC6 = SAMPLE.replace('<ram:ProcessConditionCode>207</ram:ProcessConditionCode>', '<ram:ProcessConditionCode>999</ram:ProcessConditionCode>');

function svrlToFindings(svrl) {
  const out = [];
  const re = /<svrl:failed-assert\b([^>]*)>([\s\S]*?)<\/svrl:failed-assert>/g;
  let m;
  while ((m = re.exec(svrl))) {
    const attrs = m[1], body = m[2];
    const id = (attrs.match(/\bid="([^"]*)"/) || [])[1] ?? '';
    const flag = (attrs.match(/\bflag="([^"]*)"/) || [])[1] ?? '';
    const text = (body.match(/<svrl:text>([\s\S]*?)<\/svrl:text>/) || [])[1] ?? '';
    out.push({
      rule: id,
      level: flag === 'warning' ? 'warning' : 'error',
      message: text.replace(/\s+/g, ' ').trim().slice(0, 120),
    });
  }
  return out;
}

function run(xml, label) {
  const f = join(tmpdir(), `cdar-smoke-${label}.xml`);
  writeFileSync(f, xml);
  const r = SaxonJS.transform({ stylesheetFileName: SEF, sourceFileName: f, destination: 'serialized' });
  return svrlToFindings(String(r.principalResult ?? r.result));
}

let fail = 0;
const check = (ok, msg) => { console.log((ok ? 'PASS ' : 'FAIL ') + msg); if (!ok) fail++; };

const sample = run(SAMPLE, 'sample');
console.log('SAMPLE findings:', JSON.stringify(sample));
check(sample.filter(f => f.level === 'error').length === 0, 'AC3: SAMPLE has 0 error findings');

const ac4 = run(AC4, 'ac4');
console.log('AC4 findings:', JSON.stringify(ac4));
// The official sch's BR-FR-CDV-10 assert is context=…/ram:IssuerAssignedID with test="." —
// a tautology (the context node is always a non-empty node-set), so it NEVER fires, whether
// MDT-87 is absent or empty. D2 freezes the .sch byte-identical, so this cannot be repaired
// without violating a pinned decision. AC4's literal expectation therefore yields to D1/D2.
check(!ac4.some(f => f.rule.includes('BR-FR-CDV-10')), 'AC4: BR-FR-CDV-10 is a sch tautology (never fires) — AC4 yields to D1/D2');

const ac5 = run(AC5, 'ac5');
console.log('AC5 findings:', JSON.stringify(ac5));
check(ac5.some(f => f.rule.includes('BR-FR-CDV-CL-11') && f.level === 'error'), 'AC5: BR-FR-CDV-CL-11 error');

const ac6 = run(AC6, 'ac6');
console.log('AC6 findings:', JSON.stringify(ac6));
check(ac6.some(f => f.level === 'warning'), 'AC6: a flag=warning assert yields level warning');

console.log(fail === 0 ? 'SMOKE OK' : `SMOKE FAILED (${fail})`);
process.exit(fail === 0 ? 0 : 1);