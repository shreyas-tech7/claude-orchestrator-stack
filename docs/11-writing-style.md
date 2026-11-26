# Writing style

Two styles run through this stack: one for prompts that agents read, one for text that people read.

## Prompts: Simplified Technical English

Prompts follow about 80 percent of ASD-STE100, a controlled English made for maintenance manuals. Machines and tired people both follow it better.

- One instruction per sentence.
- Imperative verbs: "Run", "Write", "Check".
- Steps of 20 words or fewer.
- One word for one meaning. If a file is a "report" in step 2, it is not a "summary" in step 7.
- Active voice.
- No idioms and no slang.

Before: "It would be great if you could maybe take a look at the tests and see whether anything seems off."
After: "Run the tests. List each failure with its file and line."

## Text people read

- Active voice and plain, specific words.
- A natural rhythm: mix short sentences with longer ones.
- Honest and conversational, not polished corporate prose.
- No em dashes, no semicolons, and no hyphens used as dashes. Use a period, a comma, a colon or parentheses.
- No filler phrases such as "it is important to note", and no buzzwords such as "seamless" or "leverage".
- Nothing a real person would not say out loud.

Before: "Our seamless platform leverages AI to deliver pivotal insights."
After: "The app reads your support tickets and tells you which three problems cost you the most customers."

## Checked by a script

`python3 scripts/check-repo.py` checks every markdown file in this repo for em dashes, semicolons, spaced hyphens and a short list of filler words. Code blocks and inline code are skipped. Change the word list in the script if your style differs.

## Make it yours

These rules are defaults. Edit the "Text a person reads" line in the router block (`global/CLAUDE.md`), rule 10 in `prompt-builder`, and the copy rules in `cinematic-site-builder`. The `humanizer` skill is a good second pass for anything public.
