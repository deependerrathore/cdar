// CDAR XML generator — mirrors the official Annex B examples byte-for-byte in structure,
// including the MDT comments. Pure function, no DOM.

export interface CdarInput {
  profile: 'invoice' | 'einvoicingF2';
  businessProcess: string; // MDT-2, '' = omit (PPF CDV)
  docName: string; // MDT-5
  docId: string; // MDT-4
  createdAt: string; // MDT-8, yyyyMMddHHmmss
  senderRole: string; // MDT-21
  issuerGlobalId: string; // MDT-38 (scheme 0238) — required when ackType=23
  issuerName: string; // MDT-39
  issuerRole: string; // MDT-40
  recipientGlobalId: string; // MDT-57
  recipientScheme: string; // 0002 | 0238
  recipientName: string; // MDT-58
  recipientRole: string; // MDT-59
  recipientCefAddress: string; // MDT-73 (scheme 0225)
  multiRef: boolean; // MDT-74
  ackType: '305' | '23'; // MDT-77
  statusIssuedAt: string; // MDT-78
  invoiceId: string; // MDT-87
  statusCode: string; // MDT-88
  objectType: string; // MDT-91 (BT-3)
  receivedAt: string; // MDT-95
  invoiceDate: string; // MDT-100, yyyyMMdd
  status: string; // MDT-105
  statusLabel: string; // MDT-106
  sellerSiren: string; // MDT-129
  reasonCode: string; // MDT-113
  reasonLabel: string; // MDT-114
  actionCode: string; // MDT-121
  actionLabel: string; // MDT-122
  sequence: string; // MDT-124-2
  // MDG-43 characteristics (one row per entry); currency (MDT-216) defaults to EUR, date (MDT-219, AAAAMMJJ) optional
  characteristics: { id: string; typeCode: string; name: string; location: string; valuePercent: string; amount: string; currency?: string; date?: string }[];
}

const esc = (s: string) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
const c = (mdt: string, label: string, value: string) =>
  `  <!-- ${mdt} (${label}) : ${value} -->`;

export function generateCdar(i: CdarInput): string {
  const L: string[] = [];
  L.push('<?xml version="1.0" encoding="UTF-8"?>');
  L.push('<rsm:CrossDomainAcknowledgementAndResponse');
  L.push(' xmlns:qdt="urn:un:unece:uncefact:data:standard:QualifiedDataType:100"');
  L.push(' xmlns:udt="urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100"');
  L.push(' xmlns:ram="urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100"');
  L.push(' xmlns:rsm="urn:un:unece:uncefact:data:standard:CrossDomainAcknowledgementAndResponse:100"');
  L.push(' xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">');

  // ExchangedDocumentContext
  L.push('  <rsm:ExchangedDocumentContext>');
  if (i.businessProcess) {
    L.push('    <ram:BusinessProcessSpecifiedDocumentContextParameter>');
    L.push(`      <ram:ID>${esc(i.businessProcess)}</ram:ID>` + c('MDT-2', 'Type de processus métier (cadre de facturation)', i.businessProcess));
    L.push('    </ram:BusinessProcessSpecifiedDocumentContextParameter>');
  }
  const profileUrn = i.profile === 'invoice' ? 'urn.cpro.gouv.fr:1p0:CDV:invoice' : 'urn.cpro.gouv.fr:1p0:CDV:einvoicingF2';
  L.push('    <ram:GuidelineSpecifiedDocumentContextParameter>');
  L.push(`      <ram:ID>${profileUrn}</ram:ID>` + c('MDT-3', 'Type de profil', profileUrn));
  L.push('    </ram:GuidelineSpecifiedDocumentContextParameter>');
  L.push('  </rsm:ExchangedDocumentContext>');

  // ExchangedDocument
  L.push('  <rsm:ExchangedDocument>');
  L.push(`    <ram:ID>${esc(i.docId)}</ram:ID>` + c('MDT-4', 'Id document', i.docId));
  if (i.docName) L.push(`    <ram:Name>${esc(i.docName)}</ram:Name>` + c('MDT-5', 'Nom document', i.docName));
  L.push('    <ram:IssueDateTime>');
  L.push(`      <udt:DateTimeString format="204">${i.createdAt}</udt:DateTimeString>` + c('MDT-8', 'Date-heure de création du CDV', i.createdAt));
  L.push('    </ram:IssueDateTime>');
  L.push('    <ram:SenderTradeParty>');
  L.push(`      <ram:RoleCode>${esc(i.senderRole)}</ram:RoleCode>` + c('MDT-21', 'Code rôle', i.senderRole));
  L.push('    </ram:SenderTradeParty>');
  L.push('    <ram:IssuerTradeParty>');
  if (i.ackType === '23' && i.issuerGlobalId) {
    L.push(`      <ram:GlobalID schemeID="0238">${esc(i.issuerGlobalId)}</ram:GlobalID>` + c('MDT-38', 'ID émetteur document (global)', i.issuerGlobalId));
    if (i.issuerName) L.push(`      <ram:Name>${esc(i.issuerName)}</ram:Name>` + c('MDT-39', 'Raison sociale', i.issuerName));
  }
  L.push(`      <ram:RoleCode>${esc(i.issuerRole)}</ram:RoleCode>` + c('MDT-40', 'Code rôle', i.issuerRole));
  L.push('    </ram:IssuerTradeParty>');
  L.push('    <ram:RecipientTradeParty>');
  L.push(`      <ram:GlobalID schemeID="${esc(i.recipientScheme)}">${esc(i.recipientGlobalId)}</ram:GlobalID>` + c('MDT-57', 'ID destinataire (global)', i.recipientGlobalId));
  if (i.recipientName) L.push(`      <ram:Name>${esc(i.recipientName)}</ram:Name>` + c('MDT-58', 'Raison sociale', i.recipientName));
  L.push(`      <ram:RoleCode>${esc(i.recipientRole)}</ram:RoleCode>` + c('MDT-59', 'Code rôle', i.recipientRole));
  if (i.recipientCefAddress) {
    L.push('      <ram:URIUniversalCommunication>');
    L.push(`        <ram:URIID schemeID="0225">${esc(i.recipientCefAddress)}</ram:URIID>` + c('MDT-73', 'Adresse électronique (réseau CEF)', i.recipientCefAddress));
    L.push('      </ram:URIUniversalCommunication>');
  }
  L.push('    </ram:RecipientTradeParty>');
  L.push('  </rsm:ExchangedDocument>');

  // AcknowledgementDocument
  L.push('  <rsm:AcknowledgementDocument>');
  L.push('    <ram:MultipleReferencesIndicator>');
  L.push(`      <udt:Indicator>${i.multiRef}</udt:Indicator>` + c('MDT-74', 'Indicateur CDV MONO (false) ou MULTI (true)', String(i.multiRef)));
  L.push('    </ram:MultipleReferencesIndicator>');
  L.push(`    <ram:TypeCode>${i.ackType}</ram:TypeCode>` + c('MDT-77', 'Code type document', i.ackType));
  L.push('    <ram:IssueDateTime>');
  L.push(`      <udt:DateTimeString format="204">${i.statusIssuedAt}</udt:DateTimeString>` + c('MDT-78', 'Date-heure de dépôt du statut CDV', i.statusIssuedAt));
  L.push('    </ram:IssueDateTime>');
  L.push('    <ram:ReferenceReferencedDocument>');
  L.push(`      <ram:IssuerAssignedID>${esc(i.invoiceId)}</ram:IssuerAssignedID>` + c('MDT-87', 'ID objet (BT-1 d\'une facture)', i.invoiceId));
  if (i.statusCode) L.push(`      <ram:StatusCode>${esc(i.statusCode)}</ram:StatusCode>` + c('MDT-88', 'Code statut', i.statusCode));
  L.push(`      <ram:TypeCode>${esc(i.objectType)}</ram:TypeCode>` + c('MDT-91', 'Code type de l\'objet (BT-3)', i.objectType));
  L.push('      <ram:ReceiptDateTime>');
  L.push(`        <udt:DateTimeString format="204">${i.receivedAt}</udt:DateTimeString>` + c('MDT-95', 'Date-heure de réception de l\'objet', i.receivedAt));
  L.push('      </ram:ReceiptDateTime>');
  if (i.invoiceDate) {
    L.push('      <ram:FormattedIssueDateTime>');
    L.push(`        <qdt:DateTimeString format="102">${i.invoiceDate}</qdt:DateTimeString>` + c('MDT-100', 'Date de facture (BT-2)', i.invoiceDate));
    L.push('      </ram:FormattedIssueDateTime>');
  }
  L.push(`      <ram:ProcessConditionCode>${esc(i.status)}</ram:ProcessConditionCode>` + c('MDT-105', 'Code statut traitement', i.status));
  if (i.statusLabel) L.push(`      <ram:ProcessCondition>${esc(i.statusLabel)}</ram:ProcessCondition>` + c('MDT-106', 'Libellé statut traitement', i.statusLabel));
  if (i.sellerSiren) {
    L.push('      <ram:IssuerTradeParty>');
    L.push(`        <ram:GlobalID schemeID="0002">${esc(i.sellerSiren)}</ram:GlobalID>` + c('MDT-129', 'Id émetteur document référencé (global)', i.sellerSiren));
    L.push('      </ram:IssuerTradeParty>');
  }
  const hasDetail = i.reasonCode || i.actionCode || i.sequence || i.characteristics.length;
  if (hasDetail) {
    L.push('      <ram:SpecifiedDocumentStatus>');
    if (i.reasonCode) {
      L.push(`        <ram:ReasonCode>${esc(i.reasonCode)}</ram:ReasonCode>` + c('MDT-113', 'Code motif', i.reasonCode));
      if (i.reasonLabel) L.push(`        <ram:Reason>${esc(i.reasonLabel)}</ram:Reason>` + c('MDT-114', 'Libellé motif', i.reasonLabel));
    }
    if (i.actionCode) {
      L.push(`        <ram:RequestedActionCode>${esc(i.actionCode)}</ram:RequestedActionCode>` + c('MDT-121', 'Code action attendue', i.actionCode));
      if (i.actionLabel) L.push(`        <ram:RequestedAction>${esc(i.actionLabel)}</ram:RequestedAction>` + c('MDT-122', 'Action attendue', i.actionLabel));
    }
    if (i.sequence) L.push(`        <ram:SequenceNumeric>${esc(i.sequence)}</ram:SequenceNumeric>` + c('MDT-124-2', 'Numéro incremental', i.sequence));
    for (const ch of i.characteristics) {
      L.push('        <ram:SpecifiedDocumentCharacteristic>');
      if (ch.id) L.push(`          <ram:ID>${esc(ch.id)}</ram:ID>` + c('MDT-206', 'ID de la donnée du document', ch.id));
      if (ch.typeCode) L.push(`          <ram:TypeCode>${esc(ch.typeCode)}</ram:TypeCode>` + c('MDT-207', 'Code du type de donnée', ch.typeCode));
      L.push('          <ram:ValueChangedIndicator>');
      L.push('            <udt:IndicatorString>true</udt:IndicatorString>' + c('MDT-209', 'Indicateur', 'true'));
      L.push('          </ram:ValueChangedIndicator>');
      if (ch.name) L.push(`          <ram:Name>${esc(ch.name)}</ram:Name>` + c('MDT-211', 'Nom de la donnée', ch.name));
      if (ch.location) L.push(`          <ram:Location>${esc(ch.location)}</ram:Location>` + c('MDT-213', 'Localisation dans le XML', ch.location));
      if (ch.valuePercent) L.push(`          <ram:ValuePercent>${esc(ch.valuePercent)}</ram:ValuePercent>` + c('MDT-224', 'Pourcentage', ch.valuePercent));
      if (ch.amount) L.push(`          <ram:ValueAmount currencyID="${esc(ch.currency ?? 'EUR')}">${esc(ch.amount)}</ram:ValueAmount>` + c('MDT-215', 'Montant', ch.amount));
      if (ch.date) {
        L.push('          <ram:ValueDateTime>');
        L.push(`            <udt:DateTimeString format="102">${esc(ch.date)}</udt:DateTimeString>` + c('MDT-219', 'Date-heure', ch.date));
        L.push('          </ram:ValueDateTime>');
      }
      L.push('        </ram:SpecifiedDocumentCharacteristic>');
    }
    L.push('      </ram:SpecifiedDocumentStatus>');
  }
  L.push('    </ram:ReferenceReferencedDocument>');
  L.push('  </rsm:AcknowledgementDocument>');
  L.push('</rsm:CrossDomainAcknowledgementAndResponse>');
  return L.join('\n') + '\n';
}