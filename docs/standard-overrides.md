# Standard overrides

Every place where Contoso's apps change standard Business Central behaviour: `IsHandled` subscribers, changes to posting, and copied reports. Add an entry in the same PR as the change; the tech lead approves each one.

| Work item | App | Object | Event or object | What standard does | What we do instead | Test |
| --- | --- | --- | --- | --- | --- | --- |
| | | | | | | |

None yet. The freight subscriber (`BSC Freight Subscribers`, AB#5478) adds a freight entry during sales posting but doesn't skip or change any standard logic, so it isn't an override.
