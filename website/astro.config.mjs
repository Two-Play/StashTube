// StashTube's website: landing page and documentation, built with Starlight.
// It is served from GitHub Pages under /StashTube/, next to the AltStore
// source (altstore.json), which .github/workflows/pages.yml adds to the build.
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

export default defineConfig({
  site: 'https://two-play.github.io',
  base: '/StashTube',
  trailingSlash: 'always',
  vite: {
    // The screenshots and badges live in the repository's docs/images, shared
    // with the README.
    server: { fs: { allow: ['..'] } },
  },
  integrations: [
    starlight({
      title: 'StashTube',
      description: 'A YouTube-style app for your own Stash server, for Android and iOS.',
      logo: { src: './src/assets/logo.svg', alt: 'StashTube' },
      favicon: '/favicon.svg',
      defaultLocale: 'root',
      locales: {
        root: { label: 'English', lang: 'en' },
        de: { label: 'Deutsch', lang: 'de' },
      },
      social: [
        { icon: 'github', label: 'GitHub', href: 'https://github.com/Two-Play/StashTube' },
      ],
      editLink: { baseUrl: 'https://github.com/Two-Play/StashTube/edit/develop/website/' },
      customCss: ['./src/styles/custom.css'],
      head: [
        { tag: 'meta', attrs: { name: 'theme-color', content: '#111111' } },
      ],
      sidebar: [
        {
          label: 'Getting started',
          translations: { de: 'Erste Schritte' },
          items: [{ autogenerate: { directory: 'getting-started' } }],
        },
        {
          label: 'Using StashTube',
          translations: { de: 'StashTube benutzen' },
          items: [{ autogenerate: { directory: 'guide' } }],
        },
        {
          label: 'Privacy & security',
          translations: { de: 'Privatsphäre & Sicherheit' },
          items: [{ autogenerate: { directory: 'privacy' } }],
        },
        {
          label: 'Help',
          translations: { de: 'Hilfe' },
          items: [{ autogenerate: { directory: 'help' } }],
        },
        {
          label: 'Developers',
          translations: { de: 'Entwickler' },
          collapsed: true,
          items: [{ autogenerate: { directory: 'developers' } }],
        },
      ],
    }),
  ],
});
