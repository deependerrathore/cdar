'use client';

import {
  MDT_FIELDS, STATUSES, MOTIF_REQUIRED_STATUSES, REASON_CODES_GLOBAL, REASON_CODES_BY_STATUS,
  ACTION_CODES, DATA_TYPE_CODES, ROLE_CODES, ROLE_LABELS, BUSINESS_PROCESSES, OBJECT_TYPE_LABELS,
  ID_SCHEMES, STATUS_CODE_BY_PHASE, RULES,
} from '@/data/cdar';
import { useLang } from '@/components/lang';

export default function DocsPage() {
  const { t, lang } = useLang();
  return (
    <>
      <h1>{t('docs.title')}</h1>
      <p className="lede">{t('docs.lede')}</p>

      <h2>{t('docs.structure')}</h2>
      <pre>{`rsm:CrossDomainAcknowledgementAndResponse
├─ rsm:ExchangedDocumentContext        (optionnel)
│   ├─ ram:BusinessProcessSpecifiedDocumentContextParameter/ID   MDT-2
│   └─ ram:GuidelineSpecifiedDocumentContextParameter/ID         MDT-3 (profil)
├─ rsm:ExchangedDocument
│   ├─ ram:ID                                              MDT-4
│   ├─ ram:Name                                           MDT-5
│   ├─ ram:IssueDateTime/udt:DateTimeString[@204]         MDT-8
│   ├─ ram:SenderTradeParty/ram:RoleCode                  MDT-21
│   ├─ ram:IssuerTradeParty (GlobalID MDT-38, Name MDT-39, RoleCode MDT-40)
│   └─ ram:RecipientTradeParty ×n (GlobalID MDT-57, Name MDT-58,
│       RoleCode MDT-59, URIID MDT-73 scheme 0225)
└─ rsm:AcknowledgementDocument ×n
    ├─ ram:MultipleReferencesIndicator/udt:Indicator      MDT-74
    ├─ ram:TypeCode                                      MDT-77 (23|305)
    ├─ ram:IssueDateTime                                 MDT-78
    └─ ram:ReferenceReferencedDocument
        ├─ ram:IssuerAssignedID                          MDT-87 (BT-1)
        ├─ ram:StatusCode                                MDT-88 (UNTDID 1373)
        ├─ ram:TypeCode                                  MDT-91 (BT-3)
        ├─ ram:ReceiptDateTime                           MDT-95
        ├─ ram:FormattedIssueDateTime/qdt[@102]          MDT-100 (BT-2)
        ├─ ram:ProcessConditionCode                      MDT-105
        ├─ ram:ProcessCondition                          MDT-106
        ├─ ram:IssuerTradeParty/GlobalID[@0002]          MDT-129 (SIREN vendeur)
        └─ ram:SpecifiedDocumentStatus (MDG-37)
            ├─ ram:ReasonCode / ram:Reason               MDT-113/114
            ├─ ram:RequestedActionCode / Action          MDT-121/122
            ├─ ram:SequenceNumeric                       MDT-124-2
            └─ ram:SpecifiedDocumentCharacteristic ×n (MDG-43)
                ID MDT-206 · TypeCode MDT-207 · Name MDT-211 ·
                Location MDT-213 · ValuePercent MDT-224 · ValueAmount MDT-215`}</pre>

      <h2>{t('docs.mdt')}</h2>
      <table>
        <thead><tr><th>MDT</th><th>{t('docs.mdt-h').split('|')[1]}</th><th>{t('docs.mdt-h').split('|')[2]}</th><th>{t('docs.mdt-h').split('|')[3]}</th></tr></thead>
        <tbody>
          {MDT_FIELDS.map(f => (
            <tr key={f.mdt}>
              <td className="mono">{f.mdt}</td>
              <td className="mono">{f.path}</td>
              <td>{f.label}</td>
              <td>{f.required}</td>
            </tr>
          ))}
        </tbody>
      </table>

      <h2>{t('docs.lifecycle')}</h2>
      <p className="muted">{t('docs.cl06')}{MOTIF_REQUIRED_STATUSES.join(', ')}.</p>
      <p>{t('docs.conflict')}</p>
      <p className="muted">{t('docs.dead')}</p>
      <table>
        <thead><tr><th>{t('docs.h-code')}</th><th>{t('docs.h-label')}</th><th>{t('docs.h-phase')}</th><th>{t('docs.h-note')}</th></tr></thead>
        <tbody>
          {STATUSES.map(s => (
            <tr key={s.code}>
              <td className="mono">{s.code}</td>
              <td>{lang === 'fr' ? s.label : (s.en ?? s.label)}</td>
              <td className="mono">{s.phase}</td>
              <td className="muted">{s.note ?? ''}</td>
            </tr>
          ))}
        </tbody>
      </table>

      <h2>{t('docs.mdt88')}</h2>
      {(['305', '23'] as const).map(phase => (
        <div key={phase}>
          <h3>MDT-77 = {phase} ({phase === '305' ? t('docs.phase-t') : t('docs.phase-p')})</h3>
          <table>
            <thead><tr><th>MDT-88</th><th>{t('docs.h-status')}</th></tr></thead>
            <tbody>
              {STATUS_CODE_BY_PHASE[phase].map(m => (
                <tr key={m.code}><td className="mono">{m.code}</td><td>{m.label}</td></tr>
              ))}
            </tbody>
          </table>
        </div>
      ))}

      <h2>{t('docs.reasons')}</h2>
      <h3>{t('docs.reasons-global')}</h3>
      <p className="mono muted">{REASON_CODES_GLOBAL.join(' · ')}</p>
      <h3>{t('docs.reasons-by')}</h3>
      {Object.entries(REASON_CODES_BY_STATUS).map(([status, codes]) => (
        <div key={status}>
          <h3>{status === '210_B2G' ? t('docs.b2g') : `${t('docs.statut')}${status}`}</h3>
          <p className="mono muted">{codes.join(' · ')}</p>
        </div>
      ))}

      <h2>{t('docs.actions')}</h2>
      <table>
        <thead><tr><th>{t('docs.h-code')}</th><th>{t('docs.h-meaning')}</th></tr></thead>
        <tbody>
          {ACTION_CODES.map(a => <tr key={a.code}><td className="mono">{a.code}</td><td>{a.label}</td></tr>)}
        </tbody>
      </table>

      <h2>{t('docs.dt')}</h2>
      <p className="mono muted">{DATA_TYPE_CODES.join(' · ')}</p>

      <h2>{t('docs.roles')}</h2>
      <table>
        <thead><tr><th>Code</th><th>Signification</th></tr></thead>
        <tbody>
          {ROLE_CODES.map(r => <tr key={r}><td className="mono">{r}</td><td>{ROLE_LABELS[r] ?? ''}</td></tr>)}
        </tbody>
      </table>
      <p className="muted">{t('docs.roles-note')}</p>

      <h2>{t('docs.other')}</h2>
      <p><strong>{t('docs.mdt2')}</strong> <span className="mono muted">{BUSINESS_PROCESSES.join(' · ')}</span> {t('docs.mdt2-note')}</p>
      <p><strong>{t('docs.mdt3')}</strong> <span className="mono muted">urn.cpro.gouv.fr:1p0:CDV:invoice · urn.cpro.gouv.fr:1p0:CDV:einvoicingF2</span> {t('docs.mdt3-note')}</p>
      <p><strong>{t('docs.mdt91')}</strong> {Object.entries(OBJECT_TYPE_LABELS).map(([k, v]) => `${k} ${v}`).join(' · ')} {t('docs.mdt91-note')}</p>
      <p><strong>{t('docs.schemes')}</strong> {Object.values(ID_SCHEMES).map(s => `${s.id} ${s.label}`).join(' · ')}.</p>

      <h2>{t('docs.rules')}</h2>
      <table>
        <thead><tr><th>{t('docs.h-rule')}</th><th>{t('docs.h-level')}</th><th>{t('docs.h-req')}</th></tr></thead>
        <tbody>
          {RULES.map(r => (
            <tr key={r.id}>
              <td className="mono">{r.id}</td>
              <td><span className={`badge ${r.level === 'error' ? 'error' : 'warn'}`}>{r.level}</span></td>
              <td>{r.text}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </>
  );
}