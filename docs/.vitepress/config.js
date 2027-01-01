import { defineConfig } from 'vitepress'

const repository = 'https://github.com/jonathangrinstead/ruby_mcp'
const site = 'https://jonathangrinstead.github.io/ruby_mcp/'

export default defineConfig({
  title: 'RubyMCP',
  description: 'Give AI assistants access to your Rails app with plain Ruby classes.',
  lang: 'en-GB',
  base: '/ruby_mcp/',
  cleanUrls: true,
  lastUpdated: true,
  sitemap: { hostname: site },
  head: [
    ['link', { rel: 'icon', type: 'image/svg+xml', href: '/ruby_mcp/favicon.svg' }],
    ['meta', { property: 'og:title', content: 'RubyMCP' }],
    ['meta', { property: 'og:description', content: 'Give AI assistants access to your Rails app with plain Ruby classes.' }],
    ['meta', { property: 'og:image', content: `${site}social-card.png` }],
    ['meta', { name: 'twitter:card', content: 'summary_large_image' }]
  ],
  markdown: {
    theme: { light: 'github-light', dark: 'github-dark' }
  },
  themeConfig: {
    logo: { light: '/logotype.svg', dark: '/logotype-dark.svg', alt: 'RubyMCP' },
    siteTitle: false,
    search: { provider: 'local' },
    nav: [
      { text: 'Guide', link: '/guide/getting-started', activeMatch: '/guide/' },
      { text: 'Reference', link: '/reference/configuration', activeMatch: '/reference/' }
    ],
    sidebar: [
      {
        text: 'Start here',
        items: [
          { text: 'Getting started', link: '/guide/getting-started' },
          { text: 'How it works', link: '/guide/how-it-works' }
        ]
      },
      {
        text: 'Build',
        items: [
          { text: 'Tools', link: '/guide/tools' },
          { text: 'Permissions', link: '/guide/permissions' },
          { text: 'Testing', link: '/guide/testing' }
        ]
      },
      {
        text: 'Connect',
        items: [
          { text: 'Sign-in with Devise', link: '/guide/devise' },
          { text: 'Custom authentication', link: '/guide/custom-authentication' },
          { text: 'Connect an assistant', link: '/guide/connect-an-assistant' }
        ]
      },
      {
        text: 'Reference',
        items: [
          { text: 'Configuration', link: '/reference/configuration' },
          { text: 'Commands', link: '/reference/commands' },
          { text: 'Troubleshooting', link: '/reference/troubleshooting' }
        ]
      }
    ],
    socialLinks: [{ icon: 'github', link: repository }],
    editLink: { pattern: `${repository}/edit/main/docs/:path`, text: 'Edit this page on GitHub' },
    footer: { message: 'Released under the MIT License.' }
  }
})
