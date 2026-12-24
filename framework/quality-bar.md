# Quality bar

**High quality means that a person who never saw the work opens it cold and does the whole job with it, and a fresh judge who tried to break it finds nothing serious.**

"It works" is one check. "It looks done to the builder" is not a check.

## When to stop
Stop when all four are true for the same version of the files:
1. Every part of the goal has a check, and every check passes.
2. Every check below that fits the project gets a yes, with evidence.
3. The last judge found no serious problem. For high-stakes work, ask for two clean rounds from two fresh judges.
4. Nothing changed after the last judge round.

**Serious** means a part of the goal is missing, the main job fails, data is lost or leaked, something shown is not true, or the user would notice it in ten minutes. Everything else is minor.

Set a limit on rounds before you start, for example eight. At the limit, stop and report the honest gap. Never lower a check to pass.

## Every project
- [ ] Every part of the goal is there. Nothing was dropped or swapped for something easier.
- [ ] The written steps work the first time in a fresh copy.
- [ ] Someone did the main job from start to finish the way a user would.
- [ ] Empty, wrong, huge and repeated input gives a clear message and loses nothing.
- [ ] There are no dead buttons, placeholder text, unlabeled fake data or broken links.
- [ ] There are no secrets in the files or the git history.
- [ ] There is nothing the goal did not need.
- [ ] The report says what was not tested.

## App or website
- [ ] Work survives a reload.
- [ ] Loading, empty and error states say what to do next.
- [ ] The browser console and the server log are clean during the main job.
- [ ] You looked at it at phone and desktop width. Nothing overlaps or scrolls sideways.
- [ ] It works by keyboard, and the text is easy to read against its background.
- [ ] You opened the live address signed out and used it.

## Script or tool
- [ ] It shows what it will change first, or it can undo the change.
- [ ] A second run on the same input changes nothing, or says why.
- [ ] An error names the input that failed, and the exit code is right.

## Skill or prompt
- [ ] It starts on three natural ways to ask for it, and stays quiet on two near misses.
- [ ] A fresh session finishes a real task with it.
- [ ] The same task without it gives a clearly worse result.

## Document
- [ ] The answer is in the first five lines.
- [ ] Every fact that matters links to a source someone opened.
- [ ] The strongest case against the conclusion is in it.

## Runs with nobody watching
- [ ] Ten runs on fixed inputs were saved, and at least nine passed.
- [ ] You caused a failure on purpose, and the alert arrived.
- [ ] The logins and keys it needs are listed by name, never by value.

## Private data or logins
- [ ] A signed-out visitor and a wrong user get nothing. You tried both.
- [ ] A foreign origin and oversized input are refused.
- [ ] It stores the least data that does the job.
