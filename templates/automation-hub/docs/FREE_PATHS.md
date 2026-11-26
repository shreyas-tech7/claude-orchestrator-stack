# Free paths

Every skill runs a free path by default. This table lists common paid services and the free route to use instead. Free tiers change often: check the provider's current limits before you rely on one.

| Need | Common paid option | Free path |
|---|---|---|
| Model calls inside scripts | Metered API key | OmniRoute with free-tier providers, set in the hub `.env` only. Or run the step interactively in Claude Code on your plan. |
| Local business leads | Paid lead databases | Apify free plan credit for a maps scraper, then read each business website for public contact pages. |
| Email finding | Paid email finders | Public contact and team pages on the company site. Never guess addresses in bulk. |
| Cold email sending | Sending platforms | Gmail drafts that a person reviews and sends, or a mail merge in your own Google account inside Gmail's sending limits. |
| Proposals | Proposal SaaS | A Google Doc or a Claude doc built from a template. |
| Thumbnails and images | Image generation APIs | Generate by hand in a free web tool, then let the skill pick and name the files. |
| YouTube research | Paid analytics tools | `yt-dlp` metadata and transcripts, run locally. |
| Vector search for RAG | Hosted vector databases | Postgres with pgvector on the Supabase free tier. |
| Webhooks | Hosted functions | An always-on machine running a local server bound to 127.0.0.1, with Cloudflare Tunnel or n8n in front. |
| Workflow triggers | Hosted automation plans | Self-hosted n8n, cron, or Hermes Agent schedules. |
| Video edits | Paid editors | FFmpeg locally. Silence cuts with a voice activity detector. Check Remotion's license before company use. |
| Web search for agents | Paid search APIs | Self-hosted SearXNG. |
| Web scraping to markdown | Paid scraping APIs | crawl4ai, run locally. |
| Social scheduling | Paid schedulers | Self-hosted Postiz (AGPL). |
