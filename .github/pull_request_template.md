## Work item

AB#<id>

## Problem

<!-- What the work item asks for, in two or three sentences. -->

## Approach

<!-- How you solved it, and any alternatives you rejected. Note every deviation from the BSC handbook and why. -->

## Objects changed

| Object | Change |
| --- | --- |
| | |

## Events used and why

<!-- Each event subscribed to or published: why it is the right point (you read the publisher's code), and whether it runs inside the posting transaction. Any IsHandled needs tech-lead approval and an entry in docs/standard-overrides.md. -->

## Data and upgrade impact

<!-- New tables/fields/keys (justify keys), schema changes, install/upgrade code and upgrade tags, DataClassification, permission sets updated. -->

## Test evidence

<!-- Tests added or changed, and the build/test run. List any changed procedure without a test. -->

## Open questions

<!-- Anything the reviewer should decide or know. -->

---

- [ ] Builds with zero new analyzer warnings
- [ ] Tests added where required, all passing
- [ ] BCQuality / Claude review: no blocker or major findings, or each one answered below
- [ ] Permission sets cover every new object; DataClassification on every new field
- [ ] Install/upgrade code for schema or data changes; standard overrides recorded
- [ ] `CHANGELOG.md` updated
- [ ] AI-assisted: `ai-assisted` label and `Co-Authored-By` trailer
