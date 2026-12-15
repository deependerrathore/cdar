'use client';

import Link from 'next/link';
import { useLang } from '@/components/lang';

export default function Home() {
  const { t } = useLang();
  return (
    <>
      <h1>{t('home.title')}</h1>
      <p className="lede">{t('home.lede')}</p>
      <div className="cards">
        <div className="card">
          <h3><Link href="/generate">{t('nav.generate')}</Link></h3>
          <p>{t('home.c1')}</p>
        </div>
        <div className="card">
          <h3><Link href="/validate">{t('nav.validate')}</Link></h3>
          <p>{t('home.c2')}</p>
        </div>
        <div className="card">
          <h3><Link href="/docs">{t('nav.docs')}</Link></h3>
          <p>{t('home.c3')}</p>
        </div>
        <div className="card">
          <h3><Link href="/examples">{t('nav.examples')}</Link></h3>
          <p>{t('home.c4')}</p>
        </div>
      </div>
      <h2>{t('home.what')}</h2>
      <p>{t('home.whatbody')}</p>
    </>
  );
}