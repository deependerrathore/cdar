'use client';

import Link from 'next/link';
import { useLang } from './lang';

const NAV = [
  ['/', 'nav.home'],
  ['/generate', 'nav.generate'],
  ['/validate', 'nav.validate'],
  ['/docs', 'nav.docs'],
  ['/examples', 'nav.examples'],
] as const;

export function Nav() {
  const { lang, t, toggle } = useLang();
  return (
    <header className="nav">
      <Link href="/" className="wordmark">cdar</Link>
      <nav>
        {NAV.map(([href, key]) => (
          <Link key={href} href={href}>{t(key)}</Link>
        ))}
      </nav>
      <button className="lang" onClick={toggle} aria-label="Switch language">
        {lang === 'fr' ? 'EN' : 'FR'}
      </button>
    </header>
  );
}