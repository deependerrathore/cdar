'use client';

import { useEffect, useState } from 'react';
import { useLang } from '@/components/lang';

const SAMPLES = [
  { file: 'CDV-200-Deposee.xml', labelKey: 'ex.s1' },
  { file: 'CDV-200-Deposee-PPF.xml', labelKey: 'ex.s2' },
  { file: 'CDV-207-En_litige.xml', labelKey: 'ex.s3' },
  { file: 'CDV-212-Encaissee.xml', labelKey: 'ex.s4' },
];

export default function ExamplesPage() {
  const { t } = useLang();
  const [open, setOpen] = useState<string | null>(SAMPLES[0].file);
  const [bodies, setBodies] = useState<Record<string, string>>({});

  useEffect(() => {
    for (const s of SAMPLES) {
      fetch(`/samples/${s.file}`).then(r => r.text()).then(t =>
        setBodies(p => ({ ...p, [s.file]: t.replace(/^\uFEFF/, '') }))
      );
    }
  }, []);

  return (
    <>
      <h1>{t('ex.title')}</h1>
      <p className="lede">{t('ex.lede')}</p>
      {SAMPLES.map(s => (
        <div key={s.file} style={{ marginBottom: 24 }}>
          <h3>
            <button onClick={() => setOpen(open === s.file ? null : s.file)}>
              {open === s.file ? '− ' : '+ '}{t(s.labelKey)}
            </button>
          </h3>
          {open === s.file && (
            <pre>{bodies[s.file] ?? t('ex.loading')}</pre>
          )}
        </div>
      ))}
    </>
  );
}