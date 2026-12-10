---
description: "Public site integrations: Maps, reCAPTCHA, analytics and search."
applyTo:
  - data/wordpress/wp-content/mu-plugins/tma-contact-form.php
  - data/wordpress/wp-content/mu-plugins/tma-service-pages.php
---
# Public Site Integrations

- Keep the Maps browser key restricted by referrer and service. Escape the address used in the map URL.
- Keep the reCAPTCHA server key restricted to the server and out of page markup. Never include credentials or submitted form data in logs.
- Keep the public analytics measurement ID separate from server credentials.
- For structured data, metadata and sitemaps, use the public site's SEO instructions where available.

## Schema Markup (JSON-LD) — `tma-schema.php`

- **LocalBusiness** schema at `wp_head` priority 1 — global on every page
- **Service** schema at priority 2 — only on service slugs (gates, railings, fences, furniture, stairs, art)
- **FAQPage** schema at priority 3 — per-service FAQs embedded in structured data
- **BreadcrumbList** schema — navigation path for Google search breadcrumbs
- Use `tma_output_jsonld()` — centralized helper that `json_encode`s + wraps in `<script type="application/ld+json">`
- Keep `@id` anchors consistent: `home_url('/#localbusiness')` for cross-referencing
- Provider always references `@id` of LocalBusiness (do not duplicate full data)

## SEO Meta Tags — `tma-meta-tags.php`

- Title override via `pre_get_document_title` filter
- `<meta name="description">` based on per-slug mapping in `tma_get_seo_mapping()`
- Open Graph: `og:site_name`, `og:locale`, `og:type`, `og:title`, `og:description`, `og:url`, `og:image`
- Twitter Card: `summary_large_image` with matching title/description/image
- `hreflang` tags: `en`, `es`, `x-default` — on pages and portfolio singles
- Canonical URL: on front page, singular posts, portfolio archives
- Add new pages to `tma_get_seo_mapping()` array when creating service pages

## XML Sitemap — `tma-sitemap.php`

- Custom rewrite rule: `sitemap.xml` → `index.php?tma_sitemap=1`
- Includes: all published pages + all published `tma_portfolio` posts + portfolio archive
- Output: XML with `<urlset>`, `<url>`, `<loc>`, `<lastmod>` (ISO 8601)
- Submit to Google Search Console using the verified domain property
- After adding new pages: flush rewrite rules (`flush_rewrite_rules()`) if needed

## Google Fonts

- Loaded via theme `functions.php` with `wp_enqueue_style()` and `theme.json`
- Fonts: **Cormorant Garamond** (display/headings), **DM Sans** (body), **Inter** (alt body)
- CDN: `https://fonts.googleapis.com/css2?family=...&display=swap`
- Preconnect hints: `fonts.googleapis.com` + `fonts.gstatic.com` (crossorigin)
- CSP headers must whitelist both domains
- Do NOT self-host — Google Fonts CDN provides optimal caching and subsetting
