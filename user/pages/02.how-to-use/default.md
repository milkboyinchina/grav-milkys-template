---
title: 'How to Use'
published: true
menu: 'How to Use'
taxonomy:
    category: [documentation]
    tag: [guide, setup, usage]
---

# How to Use This Grav CMS Template

Welcome to the **How to Use** guide! This document explains how to set up, configure, and customize this repository for your own web applications.

---

## 1. Setup & Installation

### Option A: Local PHP Server
1. Clone this repository into your web server directory:
   ```bash
   git clone https://github.com/your-username/your-repo-name.git
   cd your-repo-name
   ```
2. Install PHP dependencies via Composer:
   ```bash
   composer install
   ```
3. Copy environment configuration templates:
   ```bash
   cp .env.example .env
   cp .env.deploy.example .env.deploy
   ```

### Option B: Docker Container
If using Docker with a LAMP/LEMP stack:
```bash
docker-compose up -d
```

---

## 2. Environment Configuration

Edit your `.env` file to customize your site environment:
- **`GRAV_ENVIRONMENT`**: Set to `production` or `development`.
- **`GOOGLE_TAG_MANAGER_ID`**: Set your GTM container ID.
- **`GOOGLE_ANALYTICS_ID`**: Set your GA4 measurement ID.
- **`GOOGLE_ADSENSE_ID`**: Set your publisher ID for AdSense units.

---

## 3. Creating Content & Pages

Grav uses flat Markdown files inside `user/pages/`:

1. **Add a new page**: Create a folder like `user/pages/02.about/` and add a `default.md` file.
2. **Page Frontmatter**:
   ```yaml
   ---
   title: 'About Us'
   published: true
   taxonomy:
       category: [pages]
   ---
   ```
3. **Markdown Body**: Write your content in standard Markdown.

---

## 4. Theme & Color Schemes

This template includes the **`hadron-starter`** theme (a customizable sub-theme inheriting from Hadron & Quark).

### Selecting a Color Scheme
You can select one of **5 distinct built-in color schemes** in `user/config/themes/hadron-starter.yaml` or via the Grav Admin panel (`Themes -> Hadron Starter`):

1. **`default_navy`**: Navy Classic (Dark Navy, Gold & Crimson accents)
2. **`emerald_dark`**: Emerald Cyber (Deep Emerald Green & Mint accents)
3. **`purple_neon`**: Neon Cyberpunk (Dark Violet, Magenta & Purple accents)
4. **`ocean_breeze`**: Ocean Breeze (Deep Teal & Cyan/Sky Blue accents)
5. **`sunset_amber`**: Sunset Amber (Warm Dark Charcoal & Amber/Orange accents)

Example `user/config/themes/hadron-starter.yaml`:
```yaml
color_scheme: emerald_dark
```

---

## 5. Admin Account & AI Chatbot

- **Admin Access**: Configure your admin profile at `user/accounts/admin.yaml`.
- **AI Chatbot**: Configure `user/config/plugins/ai-chatbot.yaml` with your AI provider API key or local Ollama endpoint.

