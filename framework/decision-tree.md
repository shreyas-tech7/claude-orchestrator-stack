# Decision tree

A project does not need every rule. Answer these questions at the start, then use only the rules they add. Write the answers in the plan.

## Always
- Write the check for each part before you build the part.
- Make the smallest version that works from start to end first.
- Have a fresh judge try to break it.
- Cut features, never cut parts of the goal.
- Leave one-way doors for a person.
- Archive old work. Do not delete it.

## Then ask

| Question | If yes | If no |
|---|---|---|
| Must it earn money or win a customer? | Run the evidence gate before the build. | Skip the gate. |
| Has a real buyer asked for it in their own words? | Build what they described. | Build only what fits a five-minute demo. |
| Does a version of it exist already? | Run it and record its real numbers and failures. Write why a part exists before you remove it. | Compare three existing projects, then start from the best idea. |
| Will a person look at it? | Pick one excellent real reference. Open your result in a browser and look at it. | Check the output with a script. |
| Will it run when nobody watches? | List the logins it needs. Make a second run change nothing. Send failures to one place. | Watch the run. |
| Does it touch logins, money or other people's data? | Store the least data that works. Test a wrong user, a foreign origin and a huge input. | Keep the normal safety rules. |
| Must it run well on one device? | Measure on that device, under its heaviest load. | Measure where it will run. |
| Will the same job come back? | Climb the [automation ladder](automation-ladder.md). | Keep it a prompt. |
| Is there a choice that is hard to undo? | Write three options that differ in kind. Note what each one gives up. | Pick the likely one and go. |
| Have you done something close to this before? | Open the old work and reuse the parts that held. | Test the riskiest part first. |
| Does it state facts or numbers? | Open the source of each one. Label guesses as guesses. | Nothing to add. |

## When a decision costs days or money

- **Expected value:** multiply the value of each outcome by its probability. Write the probabilities down.
- **Rough estimate:** split the number into parts, estimate each part, multiply.
- **Time:** multiply your first estimate by 1.5 to 3.
- **Premortem:** "It is the finish date and this failed. Why?" Add one guard for each of the top three causes.
- **Counter-metric:** pair each target with a number that gets worse when someone games the target.

Ask an agent to attack the plan, not to praise it:
1. "Assume this plan is a mistake. Give the three strongest reasons not to do it."
2. "Of 100 similar attempts, how many get this result? Name the group you compared with."
3. "It is six months later and this failed. Write the postmortem."

Then write the decision yourself and log it in `DECISIONS.md`.
