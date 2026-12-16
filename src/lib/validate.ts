// CDAR validator — implements the 43 BR-FR-CDV asserts against a parsed CDAR XML.
// Client-side only (DOMParser). Returns findings with rule id, level and message.

import {
  BUSINESS_PROCESSES, PROFILES, REASON_CODES_GLOBAL, REASON_CODES_BY_STATUS,
  ACTION_CODES, DATA_TYPE_CODES, MOTIF_REQUIRED_STATUSES, OBJECT_TYPE_CODES,
  STATUS_CODE_BY_PHASE, INVOICE_STATUS_CODES,
} from '@/data/cdar';

export interface Finding { rule: string; level: 'error' | 'warning'; message: string }

const RAM = 'urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100';
const RSM = 'urn:un:unece:uncefact:data:standard:CrossDomainAcknowledgementAndResponse:100';

function el(parent: Element | null, name: string): Element | null {
  return parent ? parent.getElementsByTagNameNS(RSM, name)[0] ?? parent.querySelector(name) : null;
}
function kids(parent: Element | null, name: string): Element[] {
  if (!parent) return [];
  const byNs = parent.getElementsByTagNameNS(RAM, name);
  if (byNs.length) return Array.from(byNs);
  return Array.from(parent.querySelectorAll(name));
}
function text(e: Element | null | undefined): string {
  return e?.textContent?.trim() ?? '';
}

export function validateCdar(xml: string): Finding[] {
  const out: Finding[] = [];
  const err = (rule: string, message: string) => out.push({ rule, level: 'error', message });
  const warn = (rule: string, message: string) => out.push({ rule, level: 'warning', message });

  const doc = new DOMParser().parseFromString(xml, 'application/xml');
  if (doc.querySelector('parsererror')) {
    err('XML', 'Le document n’est pas du XML bien formé : ' + text(doc.querySelector('parsererror')).slice(0, 200));
    return out;
  }
  const root = doc.documentElement;
  if (root.localName !== 'CrossDomainAcknowledgementAndResponse') {
    err('XML', `Racine attendue rsm:CrossDomainAcknowledgementAndResponse, trouvée ${root.localName}.`);
    return out;
  }

  // Structural pass derived from CrossDomainAcknowledgementAndResponse_100pD22B.xsd:
  // sequence = ExchangedDocumentContext (0..1), ExchangedDocument (1), AcknowledgementDocument (1..n).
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

  const ctx = el(root, 'ExchangedDocumentContext');
  const docEl = el(root, 'ExchangedDocument');
  const acks = root.getElementsByTagNameNS(RSM, 'AcknowledgementDocument');
  const ack = acks.length ? acks[0] : null;

  // --- context ---
  const guideline = ctx ? kids(ctx, 'GuidelineSpecifiedDocumentContextParameter')[0] : null;
  if (!guideline) err('BR-FR-CDV-01/MDG-3', 'ram:GuidelineSpecifiedDocumentContextParameter manquant.');
  const mdt3 = text(guideline ? kids(guideline, 'ID')[0] : null);
  if (mdt3 && mdt3 !== PROFILES.invoice && mdt3 !== PROFILES.einvoicingF2)
    err('BR-FR-CDV-02/MDT-3', `MDT-3 invalide : "${mdt3}".`);

  const bpParam = ctx ? kids(ctx, 'BusinessProcessSpecifiedDocumentContextParameter')[0] : null;
  const mdt2 = text(bpParam ? kids(bpParam, 'ID')[0] : null);
  const recipients = docEl ? kids(docEl, 'RecipientTradeParty') : [];
  const isPpfCdv = recipients.length === 1 &&
    text(kids(recipients[0], 'GlobalID')[0]) === '0000' &&
    kids(recipients[0], 'GlobalID')[0]?.getAttribute('schemeID') === '0238' &&
    text(kids(recipients[0], 'RoleCode')[0]) === 'DFH';
  if (mdt2) {
    if (isPpfCdv) {
      if (mdt2.length >= 3) err('BR-FR-CDV-CL-01/MDT-2', 'CDV pour le PPF : MDT-2 doit faire moins de 3 caractères (ou être absent).');
    } else if (!(BUSINESS_PROCESSES as readonly string[]).includes(mdt2))
      err('BR-FR-CDV-CL-01/MDT-2', `MDT-2 "${mdt2}" hors liste ${BUSINESS_PROCESSES.join(', ')}.`);
  }
  if (mdt3 === PROFILES.einvoicingF2 && !isPpfCdv)
    err('BR-FR-CDV-02/MDT-3', 'Profil einvoicingF2 autorisé uniquement si destinataire unique = PPF (0000/0238/DFH).');

  // --- ExchangedDocument ---
  if (!docEl) err('XML', 'rsm:ExchangedDocument manquant.');
  if (!text(el(docEl, 'ID'))) err('BR-FR-CDV-03/MDT-4', 'ram:ID (MDT-4) manquant dans rsm:ExchangedDocument.');
  if (!el(docEl, 'IssueDateTime')) err('BR-FR-CDV-04/MDG-4', 'ram:IssueDateTime (MDG-4) manquant.');
  const sender = docEl ? kids(docEl, 'SenderTradeParty')[0] : null;
  if (!sender) err('BR-FR-CDV-05/MDG-9', 'ram:SenderTradeParty manquant.');
  const senderRole = text(sender ? kids(sender, 'RoleCode')[0] : null);
  if (!senderRole) err('BR-FR-CDV-06/MDT-21', 'ram:RoleCode (MDT-21) manquant dans ram:SenderTradeParty.');

  const issuer = docEl ? kids(docEl, 'IssuerTradeParty')[0] : null;
  const issuerRole = text(issuer ? kids(issuer, 'RoleCode')[0] : null);
  const issuerGid = issuer ? kids(issuer, 'GlobalID')[0] : null;

  for (const r of recipients) {
    const role = text(kids(r, 'RoleCode')[0]);
    if (!role) err('BR-FR-CDV-CL-04/MDT-59', 'Code rôle destinataire (MDT-59) manquant.');
    else if (!['BY', 'AB', 'DL', 'SE', 'SR', 'PE', 'PR', 'II', 'IV', 'WK', 'DFH'].includes(role))
      err('BR-FR-CDV-CL-04/MDT-59', `Rôle destinataire "${role}" hors liste.`);
    if (role !== 'WK' && role !== 'DFH') {
      const uri = kids(r, 'URIUniversalCommunication')[0];
      if (!text(uri ? kids(uri, 'URIID')[0] : null))
        err('BR-FR-CDV-08/MDT-73', `Rôle ${role} ≠ WK/DFH : ram:URIID (MDT-73) manquant.`);
    }
  }

  // --- per AcknowledgementDocument ---
  Array.from(acks).forEach((a, idx) => {
    const tag = acks.length > 1 ? ` [AcknowledgementDocument #${idx + 1}]` : '';
    const mdt77 = text(el(a, 'TypeCode'));
    if (!mdt77) err('BR-FR-CDV-09/MDT-77', `MDT-77 manquant${tag}.`);
    else if (mdt77 !== '23' && mdt77 !== '305') err('BR-FR-CDV-09/MDT-77', `MDT-77 "${mdt77}" ≠ 23/305${tag}.`);

    // MDT-38 presence per phase
    if (mdt77 === '23' && !issuerGid) err('BR-FR-CDV-07/MDT-38', `MDT-77=23 : ram:GlobalID (MDT-38) requis dans ram:IssuerTradeParty${tag}.`);

    // roles per phase
    if (mdt77 === '305' && senderRole && senderRole !== 'WK')
      err('BR-FR-CDV-CL-02/MDT-21', `MDT-77=305 : rôle émetteur "${senderRole}" doit être WK${tag}.`);
    if (mdt77 === '23' && senderRole && !['BY', 'AB', 'DL', 'SE', 'SR', 'WK', 'PE', 'PR', 'II', 'IV'].includes(senderRole))
      err('BR-FR-CDV-CL-02/MDT-21', `MDT-77=23 : rôle émetteur "${senderRole}" hors liste${tag}.`);
    if (mdt77 === '305' && issuerRole && issuerRole !== 'WK')
      err('BR-FR-CDV-CL-03/MDT-40', `MDT-77=305 : rôle émetteur document "${issuerRole}" doit être WK${tag}.`);
    if (mdt77 === '23' && issuerRole && !['BY', 'AB', 'DL', 'SE', 'SR', 'PE', 'PR', 'II', 'IV'].includes(issuerRole))
      err('BR-FR-CDV-CL-03/MDT-40', `MDT-77=23 : rôle émetteur document "${issuerRole}" hors liste${tag}.`);

    const ref = kids(a, 'ReferenceReferencedDocument')[0];
    if (!ref) { err('BR-FR-CDV-10/MDT-87', `ram:ReferenceReferencedDocument manquant${tag}.`); return; }

    const mdt88 = text(el(ref, 'StatusCode'));
    if (mdt77 === '305' && mdt88 && !(STATUS_CODE_BY_PHASE['305'] as { code: string }[]).some(x => x.code === mdt88))
      err('BR-FR-CDV-CL-05/MDT-88', `MDT-77=305 : MDT-88 "${mdt88}" ∉ {10,51,43,8,48}${tag}.`);
    if (mdt77 === '23' && mdt88 && !(STATUS_CODE_BY_PHASE['23'] as { code: string }[]).some(x => x.code === mdt88))
      err('BR-FR-CDV-CL-05/MDT-88', `MDT-77=23 : MDT-88 "${mdt88}" ∉ {45,39,37,50,49,47,46,1,5}${tag}.`);

    const mdt91 = text(el(ref, 'TypeCode'));
    if (mdt91 && !OBJECT_TYPE_CODES.includes(mdt91))
      warn('BR-FR-04/MDT-91', `MDT-91 "${mdt91}" — vérifier contre la liste FR (380, 389, 393, …).`);

    if (!text(el(ref, 'IssuerAssignedID'))) err('BR-FR-CDV-10/MDT-87', `ram:IssuerAssignedID (MDT-87) manquant${tag}.`);

    const status = text(el(ref, 'ProcessConditionCode'));
    if (!status) err('BR-FR-CDV-12/MDT-105', `ram:ProcessConditionCode (MDT-105) manquant${tag}.`);
    else if (!INVOICE_STATUS_CODES.includes(status))
      warn('BR-FR-CDV-CL-06/MDT-105', `MDT-105 "${status}" hors liste fermée (31 codes)${tag}.`);
    const status115 = text(kids(kids(ref, 'SpecifiedDocumentStatus')[0] ?? null, 'ProcessConditionCode')[0]);
    if (status115 && !INVOICE_STATUS_CODES.includes(status115))
      warn('BR-FR-CDV-CL-06/MDT-115', `MDT-115 "${status115}" hors liste fermée (31 codes)${tag}.`);

    if (status !== '501' && !el(ref, 'FormattedIssueDateTime'))
      err('BR-FR-CDV-11/MDG-35', `ram:FormattedIssueDateTime (MDG-35) manquant alors que MDT-105 ≠ 501${tag}.`);

    const refIssuer = kids(ref, 'IssuerTradeParty')[0];
    const refIssuerGid = refIssuer ? kids(refIssuer, 'GlobalID')[0] : null;
    if (status !== '501' && !refIssuerGid)
      err('BR-FR-CDV-13/MDT-129', `ram:IssuerTradeParty/GlobalID (MDT-129) manquant alors que MDT-105 ≠ 501${tag}.`);
    else if (refIssuerGid && refIssuerGid.getAttribute('schemeID') !== '0002')
      warn('BR-FR-CDV-13/MDT-129-2', `MDT-129 sans schemeID=0002 (SIREN) : erreur sauf vendeur non assujetti TVA${tag}.`);

    // MOTIF required
    const details = kids(ref, 'SpecifiedDocumentStatus');
    const detail = details[0] ?? null;
    const reasonCode = text(detail ? kids(detail, 'ReasonCode')[0] : null);
    if (MOTIF_REQUIRED_STATUSES.includes(status) && !reasonCode)
      err('BR-FR-CDV-15/MDT-113', `Statut ${status} : MOTIF (MDT-113) obligatoire${tag}.`);

    // BR-FR-CDV-16 context is EVERY SpecifiedDocumentStatus node, not just the first
    for (const [di, d] of details.entries()) {
      const dtag = `${tag} (détail ${di + 1})`;
      if (!text(kids(d, 'SequenceNumeric')[0]))
        err('BR-FR-CDV-16/MDT-124-2', `Détail de statut présent sans ram:SequenceNumeric (MDT-124-2)${dtag}.`);
      const action = text(kids(d, 'RequestedActionCode')[0]);
      if (action && !(ACTION_CODES as { code: string }[]).some(x => x.code === action))
        err('BR-FR-CDV-CL-10/MDT-121', `MDT-121 "${action}" hors liste${dtag}.`);
      const dReason = text(kids(d, 'ReasonCode')[0]);
      if (dReason) {
        if (!REASON_CODES_GLOBAL.includes(dReason))
          err('BR-FR-CDV-CL-09/MDT-113', `MDT-113 "${dReason}" hors liste globale${dtag}.`);
        const perStatus = REASON_CODES_BY_STATUS[status];
        if (perStatus && !perStatus.includes(dReason))
          err('BR-FR-CDV-CL-09/MDT-113', `MDT-113 "${dReason}" non autorisé pour le statut ${status}${dtag}.`);
      }
      // MDG-43 characteristics
      for (const ch of kids(d, 'SpecifiedDocumentCharacteristic')) {
        const t = text(kids(ch, 'TypeCode')[0]);
        if (t && !(DATA_TYPE_CODES as readonly string[]).includes(t))
          err('BR-FR-CDV-CL-11/MDT-207', `MDT-207 "${t}" hors liste fermée${dtag}.`);
      }
    }

    // BR-FR-CDV-14 : Encaissée
    if (status === '212') {
      const chars = detail ? kids(detail, 'SpecifiedDocumentCharacteristic') : [];
      const men = chars.filter(ch => text(kids(ch, 'TypeCode')[0]) === 'MEN');
      if (!men.length) err('BR-FR-CDV-14/MDT-207', `Statut 212 : au moins un bloc MDG-43 avec MDT-207=MEN attendu${tag}.`);
      for (const m of men) {
        if (!text(kids(m, 'ValueAmount')[0])) err('BR-FR-CDV-14/MDT-207', `Bloc MEN sans MDT-215 (montant)${tag}.`);
        if (!text(kids(m, 'ValuePercent')[0])) err('BR-FR-CDV-14/MDT-207', `Bloc MEN sans MDT-224 (% TVA)${tag}.`);
        // BR-FR-CDV-20 : un bloc MEN exige aussi MDT-219 (date d'encaissement) et la devise MDT-216 sur MDT-215
        if (!kids(m, 'ValueDateTime')[0])
          err('BR-FR-CDV-20/MDT-219', `Bloc MEN sans MDT-219 (date d'encaissement)${tag}.`);
        const amount215 = kids(m, 'ValueAmount')[0];
        if (amount215 && !amount215.getAttribute('currencyID'))
          err('BR-FR-CDV-20/MDT-216', `Bloc MEN : MDT-215 sans devise (MDT-216)${tag}.`);
      }
    }
  });

  return out;
}