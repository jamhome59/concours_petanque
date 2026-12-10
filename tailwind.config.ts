import type { Config } from 'tailwindcss';

// Thème inspiré de la maquette PétanqueManager : vert boulodrome, sable et cochonnet.
// Couples de couleurs utilisés vérifiés en WCAG AA >= 4.5:1 (DSF NFR-03 / RG-24).
// Texte blanc : uniquement sur boulodrome-600 et plus foncé, sable-700 et cochonnet-600.
const config: Config = {
  content: ['./src/**/*.{ts,tsx}'],
  theme: {
    extend: {
      fontFamily: {
        sans: ['Inter', 'ui-sans-serif', 'system-ui', 'sans-serif'],
        display: ['Outfit', 'Inter', 'ui-sans-serif', 'system-ui', 'sans-serif'],
      },
      colors: {
        boulodrome: {
          50: '#f4f7f4',
          100: '#e3ebe4',
          200: '#c7d7c9',
          300: '#9ebba3',
          400: '#719978',
          500: '#4f7c58',
          600: '#3c6244',
          700: '#314f38',
          800: '#29402e',
          900: '#223527',
        },
        sable: {
          50: '#fbf9f5',
          100: '#f5efe4',
          200: '#eadcc7',
          300: '#dcc29f',
          400: '#cca274',
          500: '#bf8853',
          600: '#b17344',
          700: '#935b39',
          800: '#784b33',
          900: '#623f2c',
        },
        cochonnet: {
          500: '#e04f3e',
          600: '#c93827',
        },
      },
    },
  },
  plugins: [],
};
export default config;
