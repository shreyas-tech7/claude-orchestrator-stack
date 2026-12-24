# execution/

Shared scripts that more than one skill uses. Skills call these instead of copying code.

## Rules for every script
- Inputs come in as flags. Config comes from `.env`.
- `--dry-run` prints what would happen and sends nothing.
- Exit code 0 on success, non-zero on failure, 2 when a gate blocks the run.
- Write outputs to `outputs/<skill>/<date>/`. Never write into `config/`.
- Standard library first. Add a dependency only when it saves real work, and pin it.
- Every script has a `test_<name>.py` next to it. Run all tests with:
  `python3 -m unittest discover -s execution -p "test_*.py"`

## What is here
- `llm.py`: one function, `complete(prompt, tier)`, that reads the API type and model tiers from `.env`, speaks the Anthropic and OpenAI-compatible formats, and refuses a metered endpoint unless `ALLOW_PAID=1`. Try it with `python3 execution/llm.py --dry-run "hello"`.
- `test_llm.py`: its tests.
