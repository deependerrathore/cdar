import type { Metadata } from 'next';
import { LangProvider } from '@/components/lang';
import { Nav } from '@/components/nav';
import './globals.css';

export const metadata: Metadata = {
  title: 'cdar — CDV workbench',
  description: 'Générateur, valideur et référence CDAR/CDV pour la facturation électronique française (FNFE CTC v1.4.0, Z12-012 v1.5). CDAR generator, validator and reference for French e-invoicing.',
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="fr">
      <body>
        <LangProvider>
          <Nav />
          <main>{children}</main>
        </LangProvider>
        <footer>
          Sources : FNFE Schematrons FR CTC V1.4.0.04 · XP Z12-012 Annexes A/B V1.5 · UN/CEFACT CDAR 100.D22B
        </footer>
      </body>
    </html>
  );
}