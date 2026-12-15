'use client';

import { useMemo, useState } from 'react';
import { generateCdar, type CdarInput } from '@/lib/generate';
import { STATUSES, BUSINESS_PROCESSES, ROLE_CODES, ACTION_CODES, REASON_CODES_BY_STATUS, DATA_TYPE_CODES, OBJECT_TYPE_CODES } from '@/data/cdar';
import { useLang } from '@/components/lang';

const now = () => new Date().toISOString().slice(0, 10).replace(/-/g, '') + '120000';

const DEFAULTS: CdarInput = {
  profile: 'invoice',
  businessProcess: 'REGULATED',
  docName: 'CDV_200',
  docId: 'F202500003_200_' + now() + '#380_' + new Date().toISOString().slice(0, 10).replace(/-/g, ''),
  createdAt: now(),
  senderRole: 'WK',
  issuerGlobalId: '',
  issuerName: '',
  issuerRole: 'WK',
  recipientGlobalId: '100000009',
  recipientScheme: '0002',
  recipientName: 'VENDEUR',
  recipientRole: 'SE',
  recipientCefAddress: '100000009_STATUTS',
  multiRef: false,
  ackType: '305',
  statusIssuedAt: now(),
  invoiceId: 'F202500003',
  statusCode: '10',
  objectType: '380',
  receivedAt: now(),
  invoiceDate: new Date().toISOString().slice(0, 10).replace(/-/g, ''),
  status: '200',
  statusLabel: 'Déposée',
  sellerSiren: '100000009',
  reasonCode: '',
  reasonLabel: '',
  actionCode: '',
  actionLabel: '',
  sequence: '',
  characteristics: [],
};

export default function GeneratePage() {
  const [input, setInput] = useState<CdarInput>(DEFAULTS);
  const { t, lang } = useLang();
  const xml = useMemo(() => generateCdar(input), [input]);
  const set = <K extends keyof CdarInput>(k: K, v: CdarInput[K]) => setInput(p => ({ ...p, [k]: v }));

  const onStatus = (code: string) => {
    const s = STATUSES.find(x => x.code === code);
    setInput(p => ({
      ...p,
      status: code,
      statusLabel: s?.label ?? '',
      ackType: s && s.phase === '23' ? '23' : '305',
      statusCode: s?.phase === '23' ? (code === '212' || code === '211' ? '47' : code === '207' ? '46' : code === '205' ? '1' : code === '204' ? '45' : '5') : code === '213' ? '8' : '10',
    }));
  };

  const reasons = input.status ? (REASON_CODES_BY_STATUS[input.status] ?? []) : [];
  const needsMotif = ['206', '207', '208', '210', '213', '501'].includes(input.status);

  const download = () => {
    const blob = new Blob([xml], { type: 'application/xml' });
    const a = document.createElement('a');
    a.href = URL.createObjectURL(blob);
    a.download = `${input.invoiceId}_${input.status}.xml`;
    a.click();
    URL.revokeObjectURL(a.href);
  };

  return (
    <>
      <h1>{t('gen.title')}</h1>
      <p className="lede">{t('gen.lede')}</p>

      <fieldset>
        <legend>{t('gen.context')}</legend>
        <div className="grid2">
          <div>
            <label>{t('gen.profile')}</label>
            <select value={input.profile} onChange={e => set('profile', e.target.value as CdarInput['profile'])}>
              <option value="invoice">urn.cpro.gouv.fr:1p0:CDV:invoice</option>
              <option value="einvoicingF2">urn.cpro.gouv.fr:1p0:CDV:einvoicingF2 (PPF {lang === 'fr' ? 'uniquement' : 'only'})</option>
            </select>
          </div>
          <div>
            <label>{t('gen.process')} <span className="hint">— {t('gen.ppf-empty')}</span></label>
            <select value={input.businessProcess} onChange={e => set('businessProcess', e.target.value)}>
              <option value="">— absent (PPF) —</option>
              {BUSINESS_PROCESSES.map(b => <option key={b} value={b}>{b}</option>)}
            </select>
          </div>
        </div>
      </fieldset>

      <fieldset>
        <legend>{t('gen.status')}</legend>
        <div className="grid2">
          <div>
            <label>{t('gen.inv-status')}</label>
            <select value={input.status} onChange={e => onStatus(e.target.value)}>
              {STATUSES.map(s => <option key={s.code} value={s.code}>{s.code} — {lang === 'fr' ? s.label : (s.en ?? s.label)}</option>)}
            </select>
          </div>
          <div>
            <label>{t('gen.phase')}</label>
            <select value={input.ackType} onChange={e => set('ackType', e.target.value as '305' | '23')}>
              <option value="305">{t('gen.phase305')}</option>
              <option value="23">{t('gen.phase23')}</option>
            </select>
          </div>
          <div>
            <label>{t('gen.statuscode')} <span className="hint">{t('gen.untdid')}</span></label>
            <input value={input.statusCode} onChange={e => set('statusCode', e.target.value)} />
          </div>
          <div>
            <label>{t('gen.objtype')}</label>
            <select value={input.objectType} onChange={e => set('objectType', e.target.value)}>
              {OBJECT_TYPE_CODES.map(o => <option key={o} value={o}>{o}</option>)}
            </select>
          </div>
        </div>
        {needsMotif && (
          <div className="grid2">
            <div>
              <label>{t('gen.motif')} <span className="hint">{t('gen.motif-req')}</span></label>
              <select value={input.reasonCode} onChange={e => set('reasonCode', e.target.value)}>
                <option value="">{t('gen.pick')}</option>
                {reasons.map(r => <option key={r} value={r}>{r}</option>)}
              </select>
            </div>
            <div>
              <label>{t('gen.action')}</label>
              <select value={input.actionCode} onChange={e => {
                const a = ACTION_CODES.find(x => x.code === e.target.value);
                setInput(p => ({ ...p, actionCode: e.target.value, actionLabel: a?.label ?? '' }));
              }}>
                <option value="">{t('gen.none')}</option>
                {ACTION_CODES.map(a => <option key={a.code} value={a.code}>{a.code} — {a.label}</option>)}
              </select>
            </div>
          </div>
        )}
        {input.status === '212' && (
          <div className="grid2">
            <div>
              <label>{t('gen.men')} <span className="hint">{t('gen.men-req')}</span></label>
              <input
                value={input.characteristics[0]?.amount ?? ''}
                onChange={e => {
                  const ch = input.characteristics[0] ?? { id: '', typeCode: 'MEN', name: 'Montant encaissé', location: '', valuePercent: '', amount: '' };
                  set('characteristics', [{ ...ch, typeCode: 'MEN', amount: e.target.value }]);
                }}
              />
            </div>
            <div>
              <label>{t('gen.pct')} <span className="hint">{t('gen.pct-req')}</span></label>
              <input
                value={input.characteristics[0]?.valuePercent ?? ''}
                onChange={e => {
                  const ch = input.characteristics[0] ?? { id: 'BT-152', typeCode: 'MEN', name: 'Montant encaissé', location: '', valuePercent: '', amount: '' };
                  set('characteristics', [{ ...ch, id: ch.id || 'BT-152', typeCode: 'MEN', valuePercent: e.target.value }]);
                }}
              />
            </div>
          </div>
        )}
        <label>{t('gen.mdg43')} <span className="hint">{t('gen.optional')}</span></label>
        <select
          value={input.characteristics[0]?.typeCode ?? ''}
          onChange={e => {
            const ch = input.characteristics[0] ?? { id: '', typeCode: '', name: '', location: '', valuePercent: '', amount: '' };
            set('characteristics', e.target.value ? [{ ...ch, typeCode: e.target.value }] : []);
          }}
        >
          <option value="">{t('gen.noentry')}</option>
          {DATA_TYPE_CODES.map(tc => <option key={tc} value={tc}>{tc}</option>)}
        </select>
      </fieldset>

      <fieldset>
        <legend>{t('gen.parties')}</legend>
        <div className="grid2">
          <div>
            <label>{t('gen.inv-id')}</label>
            <input value={input.invoiceId} onChange={e => set('invoiceId', e.target.value)} />
          </div>
          <div>
            <label>{t('gen.siren')} <span className="hint">{t('gen.siren-hint')}</span></label>
            <input value={input.sellerSiren} onChange={e => set('sellerSiren', e.target.value)} placeholder="100000009" />
          </div>
          <div>
            <label>{t('gen.recip-id')}</label>
            <input value={input.recipientGlobalId} onChange={e => set('recipientGlobalId', e.target.value)} />
          </div>
          <div>
            <label>{t('gen.scheme')}</label>
            <select value={input.recipientScheme} onChange={e => set('recipientScheme', e.target.value)}>
              <option value="0002">{t('gen.siren-scheme')}</option>
              <option value="0238">{t('gen.pa-scheme')}</option>
            </select>
          </div>
          <div>
            <label>{t('gen.recip-name')}</label>
            <input value={input.recipientName} onChange={e => set('recipientName', e.target.value)} />
          </div>
          <div>
            <label>{t('gen.recip-role')}</label>
            <select value={input.recipientRole} onChange={e => set('recipientRole', e.target.value)}>
              {ROLE_CODES.map(r => <option key={r} value={r}>{r}</option>)}
            </select>
          </div>
          <div>
            <label>{t('gen.cef')}</label>
            <input value={input.recipientCefAddress} onChange={e => set('recipientCefAddress', e.target.value)} />
          </div>
          <div>
            <label>{t('gen.sender-role')}</label>
            <select value={input.senderRole} onChange={e => set('senderRole', e.target.value)}>
              {ROLE_CODES.map(r => <option key={r} value={r}>{r}</option>)}
            </select>
          </div>
          {input.ackType === '23' && (
            <>
              <div>
                <label>{t('gen.issuer-id')}</label>
                <input value={input.issuerGlobalId} onChange={e => set('issuerGlobalId', e.target.value)} />
              </div>
              <div>
                <label>{t('gen.issuer-name')}</label>
                <input value={input.issuerName} onChange={e => set('issuerName', e.target.value)} />
              </div>
              <div>
                <label>{t('gen.issuer-role')}</label>
                <select value={input.issuerRole} onChange={e => set('issuerRole', e.target.value)}>
                  {ROLE_CODES.map(r => <option key={r} value={r}>{r}</option>)}
                </select>
              </div>
            </>
          )}
        </div>
      </fieldset>

      <fieldset>
        <legend>{t('gen.dates')}</legend>
        <div className="grid2">
          <div>
            <label>{t('gen.doc-id')}</label>
            <input value={input.docId} onChange={e => set('docId', e.target.value)} />
          </div>
          <div>
            <label>{t('gen.doc-name')}</label>
            <input value={input.docName} onChange={e => set('docName', e.target.value)} />
          </div>
          <div>
            <label>{t('gen.created')}</label>
            <input value={input.createdAt} onChange={e => set('createdAt', e.target.value)} />
          </div>
          <div>
            <label>{t('gen.issued')}</label>
            <input value={input.statusIssuedAt} onChange={e => set('statusIssuedAt', e.target.value)} />
          </div>
          <div>
            <label>{t('gen.received')}</label>
            <input value={input.receivedAt} onChange={e => set('receivedAt', e.target.value)} />
          </div>
          <div>
            <label>{t('gen.inv-date')}</label>
            <input value={input.invoiceDate} onChange={e => set('invoiceDate', e.target.value)} />
          </div>
        </div>
        <label>
          <input type="checkbox" style={{ width: 'auto', marginRight: 8 }} checked={input.multiRef} onChange={e => set('multiRef', e.target.checked)} />
          {t('gen.multi')}
        </label>
      </fieldset>

      <div className="actions">
        <button className="primary" onClick={() => navigator.clipboard.writeText(xml)}>{t('gen.copy')}</button>
        <button onClick={download}>{t('gen.download')}</button>
      </div>
      <pre>{xml}</pre>
    </>
  );
}