# Skill slots

A build list for the hub. Each row is a skill worth having, with its free path and its gate. Fill a slot by writing the skill yourself (copy `.claude/skills/_template/`, or ask Claude Code to build it with the `skill-creator` skill), or by installing one you have the rights to use. Mark a slot done when its skill passes a dry run.

## Leads
| Slot | What it does | Free path | Gate |
|---|---|---|---|
| maps-leads | Pull local businesses for a niche and city, then read each website for public contact details | Apify free plan credit | Read-only |
| web-leads | Pull leads from a source after a test run on 20 rows. Continue only when 80% or more match the target | Free scrapers, crawl4ai | Read-only |
| classify-leads | Label each lead by fit, with a reason | OmniRoute or interactive Claude Code | None |
| casualize-names | Turn legal names into the names people use ("Acme Holdings LLC" to "Acme") for email copy | Local rules first, model for the rest | None |

## Outreach
| Slot | What it does | Free path | Gate |
|---|---|---|---|
| cold-email-sequences | Write short sequences: 2 steps, no links in the first email, no "breakup" email | Gmail drafts or your own mail merge | Drafts only |
| follow-up-nurture | Draft follow-ups for open threads | Gmail drafts | `FOLLOWUP_SEND=1` plus a yes |
| proposal | Build a proposal from call notes | Google Doc or Claude doc | Draft only |
| onboarding-kickoff | Summarize a new client's intake and draft the kickoff email | Local summary | Send flag plus a yes |

## Inbox
| Slot | What it does | Free path | Gate |
|---|---|---|---|
| inbox-cleaner | Mark newsletters and noise as read | Gmail API with your own OAuth client | Never deletes |
| inbox-labeler | Label threads Action Required, Waiting On or Reference | Gmail API, parallel subagents | Labels only |

## Content
| Slot | What it does | Free path | Gate |
|---|---|---|---|
| youtube-outliers | Find videos that beat their channel's average, in your niche and in nearby niches | `yt-dlp` | Read-only |
| title-variants | Write title options from a winning pattern | Interactive Claude Code | None |
| video-edit | Cut silences and assemble clips | FFmpeg | Local files only |

## Research and reports
| Slot | What it does | Free path | Gate |
|---|---|---|---|
| literature-research | Search papers and summarize with citations | PubMed, arXiv and Semantic Scholar APIs | Read-only |
| generate-report | Turn a data folder into a short report with charts | Local Python | None |
| community-monitor | Watch a community or forum for questions you can answer | Platform's public pages or API | Read-only by default |

## Shopping and bookings
| Slot | What it does | Free path | Gate |
|---|---|---|---|
| shopping-assistant | Build a cart and compare prices | Browser tools | Never buys without "buy it" |
