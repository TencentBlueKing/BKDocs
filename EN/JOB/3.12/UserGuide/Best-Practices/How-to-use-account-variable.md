# How to use an Account variable

When the same job must run under different system accounts in different environments, hard-coding the account in a step means editing the template and syncing plans every time the machines change. Starting with 3.12, the account can be a global variable. On the form the type is `Account`.

## When to use it

- The same template uses different system accounts in test, staging, and production
- The source account and target account of a file transfer need to change by plan
- You want to confirm the account at execution time instead of editing the step

## Steps

1. In the job template, add a global variable of type `Account`, for example `exec_account`
2. Set **Default value** (optional) and check **Is required** when the value must be filled in before execution
3. In the account of a script step or file step, choose the account variable and select `exec_account`. The account of a file-source host can reference an account variable as well
4. After creating a job plan, fill in the account for that scenario
5. If the plan should keep its own account, leave the variable as **Not following the homework**. If every plan should keep the job default, do not use that mode

## Notes

- An Account variable cannot be rewritten across steps. It is not an assignable variable
- The system account must already exist in the business. The variable only references it and does not create an account
- Built-in accounts include Linux `root` and Windows `system` and `Administrator`. A custom account can be referenced as well
