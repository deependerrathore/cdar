// validate-engine.test — QA locking suite for the official BR-FR-CDV schematron engine.
// Run: node test/validate-engine.test.mjs   (from repo root; needs saxon-js in node_modules)
//
// ORACLE: schematron/BR-FR-CDV-Schematron-CDAR.sch (byte-identical FNFE file, sha256
// 3530c14f…090c). Every expectation below is derived from the .sch text, NOT from the
// app's SVRL mapping. Where the .sch itself cannot fire an assert (tautology asserts
// test="." on their own context node, or context-element absence making the rule
// invisible), the lock pins the engine's SILENCE so any future compensating layer is a
// deliberate change, and the filed findings (QA task t_88ae9123) track the upstream defect.
//
// The XSD structural pass and malformed-XML handling live in src/lib/cdar-validate.ts
// (browser DOMParser); those are attacked at the page level — see the QA report.

import { readFileSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import SaxonJS from 'saxon-js';

const SEF = join(process.cwd(), 'src', 'generated', 'cdar-validation.sef.json');

const NS = `xmlns:rsm="urn:un:unece:uncefact:data:standard:CrossDomainAcknowledgementAndResponse:100"
 xmlns:ram="urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100"
 xmlns:udt="urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100"`;

const BASE = `<?xml version="1.0" encoding="UTF-8"?>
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

const sub = (s, a, b) => { if (!s.includes(a)) throw new Error('test anchor missing: ' + a); return s.replace(a, b); };
const del = (s, a) => sub(s, a, '');

const BASE305 = BASE
  .replace('<ram:TypeCode>23</ram:TypeCode>', '<ram:TypeCode>305</ram:TypeCode>')
  .replace('<ram:RoleCode>SE</ram:RoleCode>\n    </ram:IssuerTradeParty>', '<ram:RoleCode>WK</ram:RoleCode>\n    </ram:IssuerTradeParty>')
  .replace('<ram:ProcessConditionCode>207</ram:ProcessConditionCode>', '<ram:ProcessConditionCode>200</ram:ProcessConditionCode>')
  .replace('<ram:ReasonCode>NON_CONFORME</ram:ReasonCode>', '<ram:ReasonCode>NON_TRANSMISE</ram:ReasonCode>');

const ACK2 = `  <rsm:AcknowledgementDocument>
    <ram:TypeCode>99</ram:TypeCode>
    <ram:ReferenceReferencedDocument>
      <ram:IssuerAssignedID>F202500004</ram:IssuerAssignedID>
      <ram:ProcessConditionCode>207</ram:ProcessConditionCode>
      <ram:FormattedIssueDateTime><udt:DateTimeString format="102">20250701</udt:DateTimeString></ram:FormattedIssueDateTime>
      <ram:SpecifiedDocumentStatus>
        <ram:SequenceNumeric>1</ram:SequenceNumeric>
        <ram:ReasonCode>NON_CONFORME</ram:ReasonCode>
      </ram:SpecifiedDocumentStatus>
    </ram:ReferenceReferencedDocument>
  </rsm:AcknowledgementDocument>
`;

// expectations: [rule, level] multisets derived from the .sch
const cases = [
  ['P00_sample_clean', BASE, []],

  // BR-FR-04 context=…/ram:TypeCode; 16-code closed list; flag=fatal -> error.
  ['P25_mdt91_501_in_list', sub(BASE,
    '<ram:IssuerAssignedID>F202500003</ram:IssuerAssignedID>',
    '<ram:TypeCode>501</ram:TypeCode>\n      <ram:IssuerAssignedID>F202500003</ram:IssuerAssignedID>'), []],
  ['P26_mdt91_outside', sub(BASE,
    '<ram:IssuerAssignedID>F202500003</ram:IssuerAssignedID>',
    '<ram:TypeCode>XYZ</ram:TypeCode>\n      <ram:IssuerAssignedID>F202500003</ram:IssuerAssignedID>'),
    [['BR-FR-04_MDT-91', 'error']]],

  // BR-FR-CDV-02: MDT-3 must be CDV:invoice (or einvoicingF2 only for PPF).
  ['P02_mdt3_bad', sub(BASE, '<ram:ID>urn.cpro.gouv.fr:1p0:CDV:invoice</ram:ID>', '<ram:ID>urn.cpro.gouv.fr:1p0:CDV:invoiceX</ram:ID>'),
    [['BR-FR-CDV-02_MDT-3', 'error']]],
  ['P03_mdt3_f2_nonppf', sub(BASE, '<ram:ID>urn.cpro.gouv.fr:1p0:CDV:invoice</ram:ID>', '<ram:ID>urn.cpro.gouv.fr:1p0:CDV:einvoicingF2</ram:ID>'),
    [['BR-FR-CDV-02_MDT-3', 'error']]],
  // PPF branch: F2 + 0238/0000/DFH recipient satisfies CDV-02; MDT-2 'B2C' satisfies
  // CL-01's PPF arm (test is string-length <= 3 — .sch text says "inférieur à 3"; the
  // test governs). Locks both branches firing/not firing.
  ['P34_ppf_branch', BASE
    .replace('<ram:ID>urn.cpro.gouv.fr:1p0:CDV:invoice</ram:ID>', '<ram:ID>urn.cpro.gouv.fr:1p0:CDV:einvoicingF2</ram:ID>')
    .replace(/<ram:RecipientTradeParty>[\s\S]*?<\/ram:RecipientTradeParty>/,
      `<ram:RecipientTradeParty>
      <ram:GlobalID schemeID="0238">0000</ram:GlobalID>
      <ram:RoleCode>DFH</ram:RoleCode>
    </ram:RecipientTradeParty>`)
    .replace('<ram:SenderTradeParty><ram:RoleCode>WK</ram:RoleCode></ram:SenderTradeParty>',
      '<ram:SenderTradeParty><ram:RoleCode>SE</ram:RoleCode></ram:SenderTradeParty>'), []],

  // BR-FR-CDV-CL-01: MDT-2 closed list (non-PPF); absence also fires (test is ebv(false)).
  ['P04_mdt2_bad', sub(BASE, '<ram:ID>B2C</ram:ID>', '<ram:ID>FOO</ram:ID>'),
    [['BR-FR-CDV-CL-01_MDT-2', 'error']]],
  ['P05_mdt2_absent', del(BASE, `    <ram:BusinessProcessSpecifiedDocumentContextParameter>
      <ram:ID>B2C</ram:ID>
    </ram:BusinessProcessSpecifiedDocumentContextParameter>
`), [['BR-FR-CDV-CL-01_MDT-2', 'error']]],

  // BR-FR-CDV-09: MDT-77 in {23,305}; fires per AcknowledgementDocument, never double-counts.
  ['P06_mdt77_bad', sub(BASE, '<ram:TypeCode>23</ram:TypeCode>', '<ram:TypeCode>99</ram:TypeCode>'),
    [['BR-FR-CDV-09_MDT-77', 'error']]],
  // UPSTREAM DEFECT (filed): context is the TypeCode element itself -> absence invisible.
  ['P07_mdt77_absent_sch_cannot_fire', del(BASE, '    <ram:TypeCode>23</ram:TypeCode>\n'), []],
  ['P27_two_acks_one_broken', sub(BASE, '</rsm:CrossDomainAcknowledgementAndResponse>', ACK2 + '</rsm:CrossDomainAcknowledgementAndResponse>'),
    [['BR-FR-CDV-09_MDT-77', 'error']]],
  ['P39_two_acks_both_broken', sub(BASE.replace('<ram:TypeCode>23</ram:TypeCode>', '<ram:TypeCode>98</ram:TypeCode>'),
    '</rsm:CrossDomainAcknowledgementAndResponse>', ACK2 + '</rsm:CrossDomainAcknowledgementAndResponse>'),
    [['BR-FR-CDV-09_MDT-77', 'error'], ['BR-FR-CDV-09_MDT-77', 'error']]],

  // BR-FR-CDV-12 + CL-06 (warning): MDT-105 presence + closed list.
  ['P08_mdt105_absent', del(BASE, '      <ram:ProcessConditionCode>207</ram:ProcessConditionCode>\n'),
    [['BR-FR-CDV-12_MDT-105', 'error'],
     // CL-09 status-armed guards all ebv(false) when MDT-105 absent -> cascade (filed, upstream).
     ['BR-FR-CDV-CL-09_MDT-113_200', 'error'], ['BR-FR-CDV-CL-09_MDT-113_206', 'error'],
     ['BR-FR-CDV-CL-09_MDT-113_208', 'error'], ['BR-FR-CDV-CL-09_MDT-113_213', 'error'],
     ['BR-FR-CDV-CL-09_MDT-113_221', 'error'], ['BR-FR-CDV-CL-09_MDT-113_501', 'error']]],
  ['P09_mdt105_outside_WARNING', sub(BASE, '<ram:ProcessConditionCode>207</ram:ProcessConditionCode>', '<ram:ProcessConditionCode>999</ram:ProcessConditionCode>'),
    [['BR-FR-CDV-CL-06_MDT-105', 'warning']]],
  ['P10_mdt115_outside_WARNING', sub(BASE, '<ram:SequenceNumeric>1</ram:SequenceNumeric>',
    '<ram:SequenceNumeric>1</ram:SequenceNumeric>\n        <ram:ProcessConditionCode>998</ram:ProcessConditionCode>'),
    [['BR-FR-CDV-CL-06_MDT-115', 'warning']]],

  // BR-FR-CDV-13 fatal + MDT-129-2 WARNING (flag="warning" family #3).
  ['P11_mdt129_absent', sub(BASE, '<ram:SpecifiedDocumentStatus>',
    '<ram:IssuerTradeParty><ram:RoleCode>SE</ram:RoleCode></ram:IssuerTradeParty>\n      <ram:SpecifiedDocumentStatus>'),
    [['BR-FR-CDV-13_MDT-129', 'error'], ['BR-FR-CDV-13_MDT-129-2', 'warning']]],
  ['P12_mdt129_nosiren_WARNING', sub(BASE, '<ram:SpecifiedDocumentStatus>',
    '<ram:IssuerTradeParty><ram:GlobalID schemeID="0009">FR1234</ram:GlobalID><ram:RoleCode>SE</ram:RoleCode></ram:IssuerTradeParty>\n      <ram:SpecifiedDocumentStatus>'),
    [['BR-FR-CDV-13_MDT-129-2', 'warning']]],
  // UPSTREAM DEFECT (filed): ref IssuerTradeParty absent -> context invisible -> silence.
  ['P00b_ref_issuer_absent_sch_cannot_fire', BASE, []], // BASE already lacks it: P00 covers.

  // BR-FR-CDV-11 + 501 exception.
  ['P13_mdg35_absent', del(BASE, '      <ram:FormattedIssueDateTime><udt:DateTimeString format="102">20250701</udt:DateTimeString></ram:FormattedIssueDateTime>\n'),
    [['BR-FR-CDV-11_MDG-35', 'error']]],
  ['P14_501_no_date_ok', BASE
    .replace('<ram:ProcessConditionCode>207</ram:ProcessConditionCode>', '<ram:ProcessConditionCode>501</ram:ProcessConditionCode>')
    .replace('<ram:ReasonCode>NON_CONFORME</ram:ReasonCode>', '<ram:ReasonCode>IRR_SYNTAX</ram:ReasonCode>')
    .replace('<ram:FormattedIssueDateTime><udt:DateTimeString format="102">20250701</udt:DateTimeString></ram:FormattedIssueDateTime>\n', ''), []],

  // BR-FR-CDV-15: motif required for 206/207/208/210/213/501.
  ['P15_motif_absent', del(BASE, `      <ram:SpecifiedDocumentStatus>
        <ram:SequenceNumeric>1</ram:SequenceNumeric>
        <ram:ReasonCode>NON_CONFORME</ram:ReasonCode>
      </ram:SpecifiedDocumentStatus>
`), [['BR-FR-CDV-15_MDT-113', 'error']]],

  // BR-FR-CDV-16: SequenceNumeric inside every SpecifiedDocumentStatus.
  ['P16_mdt124_absent', del(BASE, '        <ram:SequenceNumeric>1</ram:SequenceNumeric>\n'),
    [['BR-FR-CDV-16_MDT-124-2', 'error']]],

  // CL-10 / CL-11 closed lists.
  ['P17_mdt121_bad', sub(BASE, '<ram:ReasonCode>NON_CONFORME</ram:ReasonCode>',
    '<ram:ReasonCode>NON_CONFORME</ram:ReasonCode>\n        <ram:RequestedActionCode>XXX</ram:RequestedActionCode>'),
    [['BR-FR-CDV-CL-10_MDT-121', 'error']]],
  ['P24_mdt207_bad', sub(BASE, '<ram:ReasonCode>NON_CONFORME</ram:ReasonCode>',
    '<ram:ReasonCode>NON_CONFORME</ram:ReasonCode>\n        <ram:SpecifiedDocumentCharacteristic><ram:TypeCode>ZZZ</ram:TypeCode></ram:SpecifiedDocumentCharacteristic>'),
    [['BR-FR-CDV-CL-11_MDT-207', 'error']]],

  // CL-09: global list + per-status lists.
  ['P18_reason_notglobal', sub(BASE, '<ram:ReasonCode>NON_CONFORME</ram:ReasonCode>', '<ram:ReasonCode>NOT_A_MOTIF</ram:ReasonCode>'),
    [['BR-FR-CDV-CL-09_MDT-113', 'error'], ['BR-FR-CDV-CL-09_MDT-113_207', 'error']]],
  ['P19_200_wrong_reason', BASE
    .replace('<ram:ProcessConditionCode>207</ram:ProcessConditionCode>', '<ram:ProcessConditionCode>200</ram:ProcessConditionCode>')
    .replace('<ram:ReasonCode>NON_CONFORME</ram:ReasonCode>', '<ram:ReasonCode>DOUBLON</ram:ReasonCode>'),
    [['BR-FR-CDV-CL-09_MDT-113_200', 'error']]],
  ['P20_213_wrong_reason', BASE
    .replace('<ram:ProcessConditionCode>207</ram:ProcessConditionCode>', '<ram:ProcessConditionCode>213</ram:ProcessConditionCode>')
    .replace('<ram:ReasonCode>NON_CONFORME</ram:ReasonCode>', '<ram:ReasonCode>NON_TRANSMISE</ram:ReasonCode>'),
    [['BR-FR-CDV-CL-09_MDT-113_213', 'error']]],
  ['P21_221_right_reason', BASE
    .replace('<ram:ProcessConditionCode>207</ram:ProcessConditionCode>', '<ram:ProcessConditionCode>221</ram:ProcessConditionCode>')
    .replace('<ram:ReasonCode>NON_CONFORME</ram:ReasonCode>', '<ram:ReasonCode>ROUTAGE_ERR</ram:ReasonCode>'), []],
  // CODE_ROUTAGE_ERR (spelled per the .sch) is globally valid but not on the 221 per-status list.
  ['P37_221_routing_spelling', BASE
    .replace('<ram:ProcessConditionCode>207</ram:ProcessConditionCode>', '<ram:ProcessConditionCode>221</ram:ProcessConditionCode>')
    .replace('<ram:ReasonCode>NON_CONFORME</ram:ReasonCode>', '<ram:ReasonCode>CODE_ROUTAGE_ERR</ram:ReasonCode>'),
    [['BR-FR-CDV-CL-09_MDT-113_221', 'error']]],

  // BR-FR-CDV-14: status 212 needs >=1 MEN block with MDT-215 + MDT-224.
  ['P22_212_no_men', BASE
    .replace('<ram:ProcessConditionCode>207</ram:ProcessConditionCode>', '<ram:ProcessConditionCode>212</ram:ProcessConditionCode>')
    .replace('<ram:ReasonCode>NON_CONFORME</ram:ReasonCode>', '<ram:ReasonCode>AUTRE</ram:ReasonCode>'),
    [['BR-FR-CDV-14_MDT-207', 'error']]],
  ['P23_212_men_incomplete', BASE
    .replace('<ram:ProcessConditionCode>207</ram:ProcessConditionCode>', '<ram:ProcessConditionCode>212</ram:ProcessConditionCode>')
    .replace('<ram:ReasonCode>NON_CONFORME</ram:ReasonCode>',
      `<ram:ReasonCode>AUTRE</ram:ReasonCode>
        <ram:SpecifiedDocumentCharacteristic><ram:TypeCode>MEN</ram:TypeCode></ram:SpecifiedDocumentCharacteristic>`),
    [['BR-FR-CDV-14_MDT-207', 'error']]],
  // LOCK: .sch has NO BR-FR-CDV-20 — a complete MEN block (amount+percent) but no currency
  // (MDT-216) and no collection date (MDT-219) passes the official file. The deleted TS port
  // errored here (commit 9586591). Filed as a coverage regression vs the old port.
  ['P23b_212_men_nocurrency_sch_silent', BASE
    .replace('<ram:ProcessConditionCode>207</ram:ProcessConditionCode>', '<ram:ProcessConditionCode>212</ram:ProcessConditionCode>')
    .replace('<ram:ReasonCode>NON_CONFORME</ram:ReasonCode>',
      `<ram:ReasonCode>AUTRE</ram:ReasonCode>
        <ram:SpecifiedDocumentCharacteristic><ram:TypeCode>MEN</ram:TypeCode><ram:ValueAmount>100.00</ram:ValueAmount><ram:ValuePercent>20.00</ram:ValuePercent></ram:SpecifiedDocumentCharacteristic>`), []],

  // CL-05: phase-armed MDT-88 lists.
  ['P29_mdt88_bad23', sub(BASE, '<ram:IssuerAssignedID>F202500003</ram:IssuerAssignedID>',
    '<ram:IssuerAssignedID>F202500003</ram:IssuerAssignedID>\n      <ram:StatusCode>99</ram:StatusCode>'),
    [['BR-FR-CDV-CL-05_MDT-88_23', 'error']]],
  ['P31_mdt88_bad305', sub(BASE305, '<ram:IssuerAssignedID>F202500003</ram:IssuerAssignedID>',
    '<ram:IssuerAssignedID>F202500003</ram:IssuerAssignedID>\n      <ram:StatusCode>99</ram:StatusCode>'),
    [['BR-FR-CDV-CL-05_MDT-88_305', 'error']]],

  // CL-02/CL-03: sender/issuer role arms by phase.
  ['P30_305_valid', BASE305, []],
  ['P32_305_issuer_role', sub(BASE305, '<ram:RoleCode>WK</ram:RoleCode>\n    </ram:IssuerTradeParty>',
    '<ram:RoleCode>SE</ram:RoleCode>\n    </ram:IssuerTradeParty>'),
    [['BR-FR-CDV-CL-03_MDT-40_305', 'error']]],
  ['P33_305_sender_role', sub(BASE305, '<ram:SenderTradeParty><ram:RoleCode>WK</ram:RoleCode></ram:SenderTradeParty>',
    '<ram:SenderTradeParty><ram:RoleCode>SE</ram:RoleCode></ram:SenderTradeParty>'),
    [['BR-FR-CDV-CL-02_MDT-21_305', 'error']]],
  // BR-FR-CDV-07_MDT-38_yes fires for 23 without GlobalID; the _no arm is a double tautology
  // (count(<boolean> ) ge 0 is always true in XPath 2+) -> 305+GlobalID never fires (filed).
  ['P36_23_no_globalid', del(BASE, '<ram:GlobalID schemeID="0002">100000009</ram:GlobalID>\n      '),
    [['BR-FR-CDV-07_MDT-38_yes', 'error']]],
  ['P38_305_globalid_sch_cannot_fire', BASE305.replace('<ram:IssuerTradeParty>',
    '<ram:IssuerTradeParty><ram:GlobalID schemeID="0002">100000009</ram:GlobalID>'), []],

  // UPSTREAM DEFECT (filed): P40 — BR-FR-CDV-11's 501 exception uses an ABSOLUTE path (/rsm:.../ReferenceReferencedDocument/
  // ram:ProcessConditionCode = '501'), so ANY 501 anywhere suppresses the missing-date assert for
  // EVERY ReferenceReferencedDocument in the document. Two-ack CDAR with ack#1=501 (valid) and
  // ack#2=207 missing FormattedIssueDateTime yields ZERO findings — false negative on MDG-35
  // (mandatory rule), provable from the .sch text. Filed as BLOCKER (upstream .sch defect, D2 pin).
  ['P40_501_cross_doc_leak_filed', (() => {
    const ack1 = `  <rsm:AcknowledgementDocument>
    <ram:TypeCode>23</ram:TypeCode>
    <ram:ReferenceReferencedDocument>
      <ram:IssuerAssignedID>F202500003</ram:IssuerAssignedID>
      <ram:ProcessConditionCode>501</ram:ProcessConditionCode>
      <ram:SpecifiedDocumentStatus>
        <ram:SequenceNumeric>1</ram:SequenceNumeric>
        <ram:ReasonCode>IRR_SYNTAX</ram:ReasonCode>
      </ram:SpecifiedDocumentStatus>
    </ram:ReferenceReferencedDocument>
  </rsm:AcknowledgementDocument>
`;
    const ack2 = `  <rsm:AcknowledgementDocument>
    <ram:TypeCode>23</ram:TypeCode>
    <ram:ReferenceReferencedDocument>
      <ram:IssuerAssignedID>F202500004</ram:IssuerAssignedID>
      <ram:ProcessConditionCode>207</ram:ProcessConditionCode>
      <ram:SpecifiedDocumentStatus>
        <ram:SequenceNumeric>1</ram:SequenceNumeric>
        <ram:ReasonCode>NON_CONFORME</ram:ReasonCode>
      </ram:SpecifiedDocumentStatus>
    </ram:ReferenceReferencedDocument>
  </rsm:AcknowledgementDocument>
`;
    const i = BASE.indexOf('  <rsm:AcknowledgementDocument>');
    const j = BASE.indexOf('</rsm:AcknowledgementDocument>') + '</rsm:AcknowledgementDocument>'.length;
    return BASE.slice(0, i) + ack1 + ack2 + BASE.slice(j);
  })(), []],

  // UPSTREAM DEFECTS (filed): context-element absences the .sch cannot see.
  ['P28_ref_absent_sch_cannot_fire', del(BASE, `    <ram:ReferenceReferencedDocument>
      <ram:IssuerAssignedID>F202500003</ram:IssuerAssignedID>
      <ram:ProcessConditionCode>207</ram:ProcessConditionCode>
      <ram:FormattedIssueDateTime><udt:DateTimeString format="102">20250701</udt:DateTimeString></ram:FormattedIssueDateTime>
      <ram:SpecifiedDocumentStatus>
        <ram:SequenceNumeric>1</ram:SequenceNumeric>
        <ram:ReasonCode>NON_CONFORME</ram:ReasonCode>
      </ram:SpecifiedDocumentStatus>
    </ram:ReferenceReferencedDocument>
`), []],
  // BR-FR-CDV-03 test="ram:ID" is existence-only: empty content passes (filed).
  ['P35_mdt4_empty_sch_silent', sub(BASE, '<ram:ID>F202500003_207_20250701161000#380_20250701</ram:ID>', '<ram:ID></ram:ID>'), []],
];

function svrlToFindings(svrl) {
  const out = [];
  const re = /<svrl:failed-assert\b([^>]*)>([\s\S]*?)<\/svrl:failed-assert>/g;
  let m;
  while ((m = re.exec(svrl))) {
    const id = (m[1].match(/\bid="([^"]*)"/) || [])[1] ?? '';
    const flag = (m[1].match(/\bflag="([^"]*)"/) || [])[1] ?? '';
    out.push([id, flag === 'warning' ? 'warning' : 'error']);
  }
  return out;
}

let fail = 0, pass = 0;
for (const [name, xml, want] of cases) {
  const f = join(tmpdir(), `cdar-qalock-${name}.xml`);
  writeFileSync(f, xml);
  let got;
  try {
    const r = SaxonJS.transform({ stylesheetFileName: SEF, sourceFileName: f, destination: 'serialized' });
    got = svrlToFindings(String(r.principalResult ?? r.result));
  } catch (e) {
    got = [['TRANSFORM-ERROR:' + (e?.message ?? e), 'error']];
  }
  const sortMs = (a) => a.map(([r, l]) => `${r}@${l}`).sort();
  const g = sortMs(got), w = sortMs(want);
  if (JSON.stringify(g) === JSON.stringify(w)) { pass++; console.log(`PASS ${name}`); }
  else {
    fail++;
    console.log(`FAIL ${name}\n  want: ${JSON.stringify(w)}\n  got:  ${JSON.stringify(g)}`);
  }
}
console.log(`\nvalidate-engine: ${pass} passed, ${fail} failed (${cases.length} cases)`);
process.exit(fail ? 1 : 0);
