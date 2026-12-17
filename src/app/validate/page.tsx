'use client';

import { useState } from 'react';
import { validateCdar, type Finding } from '@/lib/cdar-validate';
import { useLang } from '@/components/lang';

const SAMPLE = `<?xml version="1.0" encoding="UTF-8"?>
<rsm:CrossDomainAcknowledgementAndResponse
 xmlns:rsm="urn:un:unece:uncefact:data:standard:CrossDomainAcknowledgementAndResponse:100"
 xmlns:ram="urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100"
 xmlns:udt="urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100">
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

export default function ValidatePage() {
  const [xml, setXml] = useState('');
  const { t } = useLang();
  const [findings, setFindings] = useState<Finding[] | null>(null);

  const run = () => setFindings(validateCdar(xml));
  const errors = findings?.filter(f => f.level === 'error').length ?? 0;
  const warns = findings?.filter(f => f.level === 'warning').length ?? 0;

  return (
    <>
      <h1>{t('val.title')}</h1>
      <p className="lede">{t('val.lede')}</p>
      <label>{t('val.xml')}</label>
      <textarea rows={14} value={xml} onChange={e => setXml(e.target.value)} placeholder={SAMPLE} spellCheck={false} />
      <div className="actions">
        <button className="primary" onClick={run} disabled={!xml.trim()}>{t('val.run')}</button>
        <button onClick={() => { setXml(SAMPLE); setFindings(null); }}>{t('val.demo')}</button>
      </div>
      {findings && (
        <>
          <p>
            {errors === 0 && warns === 0 && <span className="badge ok">0 {t('val.err')} · 0 {t('val.warn')}</span>}
            {errors > 0 && <span className="badge error">{errors} {errors > 1 ? t('val.errs') : t('val.err')}</span>}{' '}
            {warns > 0 && <span className="badge warn">{warns} {warns > 1 ? t('val.warns') : t('val.warn')}</span>}
          </p>
          <ul className="findings">
            {findings.map((f, i) => (
              <li key={i}>
                <span className={`badge ${f.level === 'error' ? 'error' : 'warn'}`}>{f.level}</span>{' '}
                <span className="rule">{f.rule}</span> — {f.message}
              </li>
            ))}
          </ul>
        </>
      )}
    </>
  );
}