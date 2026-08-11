# 🚀 Grav CMS Starter Template with AI Chatbot & 5 Color Schemes

A modern, high-performance, and lightweight **Grav CMS 1.7+** starter template designed for personal portfolios, technical documentation, developer blogs, and web applications.

Features an integrated **RAG-capable AI Chatbot plugin**, a custom **Hadron Starter theme (`hadron-starter`)** with **5 selectable color schemes**, Docker support, multilingual capabilities, and complete data sanitization for public deployment.

---

## ✨ Key Features

- **⚡ Fast & Database-Free**: Powered by Grav CMS flat-file architecture with zero database query overhead.
- **🎨 5 Theme Color Schemes**: Selectable via Grav Admin or configuration:
  1. `default_navy` — Navy Classic (Dark Navy `#101a2b`, Gold `#f5b027` & Crimson `#d93829`)
  2. `emerald_dark` — Emerald Cyber (Dark Green `#0a1c15` & Mint `#34d399`)
  3. `purple_neon` — Neon Cyberpunk (Dark Violet `#140c1d` & Magenta/Purple `#c084fc`)
  4. `ocean_breeze` — Ocean Breeze (Deep Teal `#081d24` & Cyan `#38bdf8`)
  5. `sunset_amber` — Sunset Amber (Warm Charcoal `#1a0f0a` & Amber Orange `#fbbf24`)
- **🤖 Built-in AI Chatbot**: Multi-provider support (Ollama, OpenAI, Gemini) with local TF-IDF RAG indexing and FAQ auto-resolution.
- **🐳 Containerized Docker Stack**: Pre-configured support for Docker LAMP/LEMP stacks (PHP 8.3 + Apache + MariaDB).
- **🌐 Multilingual Ready**: Pre-configured support for English (`en`) and Bahasa Indonesia (`id`) with built-in language switcher.
- **📦 Deployment & Backup Scripts**: Automated CLI scripts (`bin/deploy.sh`, `bin/backup.sh`) for rsync/FTP deployment and timestamped backups.
- **🔒 Hardened & Sanitized**: Zero exposed credentials, sensitive emails, or local machine paths.

---

## 📖 How to Use

### 1. Setup & Installation

#### Option A: Local PHP Server
1. Clone this repository into your web server directory:
   ```bash
   git clone https://github.com/your-username/your-repo-name.git
   cd your-repo-name
   ```
2. Install dependencies via Composer:
   ```bash
   composer install
   ```
3. Copy environment configuration files:
   ```bash
   cp .env.example .env
   cp .env.deploy.example .env.deploy
   ```

#### Option B: Running with Docker
Run the stack using Docker Compose:
```bash
docker-compose up -d
```
Access the site at `http://localhost` and the Grav Admin Panel at `http://localhost/admin`.

---

### 2. Environment Configuration

Copy `.env.example` to `.env` and set your site-specific environment variables:

```ini
# Active environment mode (production or development)
GRAV_ENVIRONMENT=production

# Google Tag Manager & GA4 IDs
GOOGLE_TAG_MANAGER_ID=GTM-XXXXXXX
GOOGLE_ANALYTICS_ID=G-XXXXXXXXXX

# Google AdSense Publisher & Slot IDs
GOOGLE_ADSENSE_ID=ca-pub-XXXXXXXXXXXXXXXX
GOOGLE_ADSENSE_SLOT_IN_ARTICLE=1234567890
```

---

### 3. Selecting a Color Scheme

You can select one of the **5 built-in color schemes** in `user/config/themes/hadron-starter.yaml` or directly via the Grav Admin Panel under **Themes -> Hadron Starter**:

```yaml
# Options: default_navy, emerald_dark, purple_neon, ocean_breeze, sunset_amber
color_scheme: emerald_dark
```

---

### 4. Creating & Managing Content

Grav uses flat Markdown files inside `user/pages/`:

1. Create a new folder under `user/pages/` (e.g., `03.blog/`).
2. Add a `default.md` file with standard YAML frontmatter:
   ```yaml
   ---
   title: 'My First Post'
   published: true
   taxonomy:
       category: [blog]
       tag: [tutorial, grav]
   ---

   # Hello World
   Welcome to my new website powered by Grav CMS!
   ```

---

### 5. Configuring the AI Chatbot Plugin

Configure your AI provider settings in `user/config/plugins/ai-chatbot.yaml` or via Admin -> Plugins -> AI Chatbot:

```yaml
provider: omniroute # Options: ollama, openai, gemini, omniroute
api_key: YOUR_AI_CHATBOT_API_KEY_HERE
model: chatbot
custom_endpoint: 'https://api.example.com/v1'
```

---

### 6. Automated Deployments & Backups

Use the included Makefile or binary scripts:

```bash
# Create local timestamped backup archive
make backup

# Deploy pages to remote production server via rsync/FTP
make deploy-pages

# Deploy entire project
make deploy-all
```

---

## 📂 Project Structure

```text
grav-template/
├── .env.example              # Sample environment variables
├── .env.deploy.example       # Sample deployment credentials
├── Makefile                  # CLI shortcuts for deploy, backup, cache clear
├── bin/
│   ├── backup.sh / .ps1      # Backup script for Linux/macOS/Windows
│   └── deploy.sh / .ps1      # Deployment script for Linux/macOS/Windows
├── user/
│   ├── config/               # Site, plugin, and system configurations
│   ├── pages/                # Content pages (01.home, 02.how-to-use)
│   ├── plugins/              # Grav plugins (ai-chatbot, email, etc.)
│   └── themes/
│       └── hadron-starter/   # Custom Hadron Starter sub-theme
│           ├── css/custom.css# Color schemes & custom styles
│           └── blueprints.yaml# Theme options & color scheme dropdown
└── vendor/                   # Composer PHP dependencies
```

---

## 📄 License & Credits

- **CMS Engine**: [Grav CMS](https://getgrav.org) (MIT License)
- **Theme Base**: Extended from [Hadron Theme](https://github.com/Crabston/grav-theme-hadron) & [Quark Theme](https://github.com/getgrav/grav-theme-quark).
- **License**: Open-source under the [MIT License](LICENSE.txt).
