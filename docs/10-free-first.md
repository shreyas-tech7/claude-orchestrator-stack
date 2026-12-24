# Free first

The rule: spend nothing unless you said yes to that one cost.

## What you pay for

The framework works with any agent, including free and local ones, so it has no required cost. If you pick the Claude Code setup, you need a paid Claude plan (Pro, Max, Team or Enterprise) or a Claude Console API account. Every tool the installer adds is free and open source, or a free tier with no card.

## Where money could leak, and the guard for each

| Leak | Guard in this stack |
|---|---|
| A script calls a metered model API in a loop | `execution/llm.py` refuses a metered endpoint unless `ALLOW_PAID=1` |
| Claude Code itself moves to a metered route | Never set `ANTHROPIC_BASE_URL` globally. Never run `omniroute configure claude`. |
| A skill uses a paid service | Every hub skill has a free path and keeps the paid path off by default |
| An agent buys or books something | The shopping slot never buys without the exact words "buy it" |
| A self-improving loop runs all night on a paid API | autoresearch-loop needs a cycle cap and a cost estimate in `program.md` before a paid run |
| Hosting | Vercel and Netlify free tiers for sites, Supabase free tier for databases, Cloudflare Tunnel instead of a paid host for webhooks |

## OmniRoute's two roles

1. **When your Claude limit hits mid-job.** Run `/handover`, then `omniroute run claude --model auto` in a new terminal. That one session goes through OmniRoute. Your normal sessions stay on your plan.
2. **Free model calls for unattended scripts.** Set the route in that project's `.env` only.

Use API-key and free-tier providers. Never route a subscription login through a proxy.

## Free tiers have strings

- Some free tiers may use your prompts to train their models.
- Some forbid commercial use.
- Limits are small and change without notice.

Read the terms before you build anything that earns money on top of a free tier, and never send customer data to a provider that trains on prompts. Lists of free providers: [awesome-freellm-apis](https://github.com/open-free-llm-api/awesome-freellm-apis) and OmniRoute's own free-tier catalog.
