# Terms

| Term | Meaning | Example |
| --- | --- | --- |
| Connected system | A product or application that lets BlueKing IAM manage its permissions | Sample configuration platform |
| Action | A function in a connected system that requires permission control | View host, edit host |
| Resource type | A class of object under permission control | Project, host |
| Resource instance | A specific object of a resource type, supplied by the connected system | Sample Project, Sample Host 01 |
| Resource attribute | A characteristic supplied by the connected system and used in a policy condition | Host status, service level |
| Role | A set of actions in one connected system that fit a business scenario | Host Operations |
| Authorization level | The resource level at which an action in a role can be scoped | Select a project when granting host actions |
| Role permission | A role granted to a subject, with a resource scope on actions that need one | Host operations permission for Sample Project |
| Policy permission | A permission granted by action and attribute conditions | Edit hosts whose service level is L1 |
| User group | A unit for maintaining members and group permissions together | Sample Project operations group |
| Management space | A unit whose user scope and permission scope define an administrator's grant boundary | Sample Project operations space |
| Validity period | How long this grant can be used | 30 days from the time it takes effect |
