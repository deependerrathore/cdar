import coreWebVitals from 'eslint-config-next/core-web-vitals';

export default [
  ...coreWebVitals,
  {
    rules: {
      // src/components/lang.tsx reads localStorage in a mount effect (SSR-safe hydration);
      // the set-state-in-effect rule false-positives on that pattern.
      'react-hooks/set-state-in-effect': 'off',
    },
  },
];