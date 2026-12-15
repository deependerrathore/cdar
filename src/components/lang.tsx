'use client';

import { createContext, useContext, useEffect, useState } from 'react';
import { STR, type Lang } from '@/data/i18n';

const Ctx = createContext<{ lang: Lang; t: (k: string) => string; toggle: () => void }>({
  lang: 'fr', t: k => k, toggle: () => {},
});

export function LangProvider({ children }: { children: React.ReactNode }) {
  const [lang, setLang] = useState<Lang>('fr');
  useEffect(() => {
    const saved = localStorage.getItem('cdar-lang');
    if (saved === 'en' || saved === 'fr') setLang(saved);
  }, []);
  const toggle = () => setLang(p => {
    const n = p === 'fr' ? 'en' : 'fr';
    localStorage.setItem('cdar-lang', n);
    return n;
  });
  const t = (k: string) => STR[lang][k] ?? STR.fr[k] ?? k;
  return <Ctx.Provider value={{ lang, t, toggle }}>{children}</Ctx.Provider>;
}

export const useLang = () => useContext(Ctx);