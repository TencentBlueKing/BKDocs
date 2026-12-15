# Account management

The account management function allows users to store and manage different types of OS execution accounts according to different businesses; of course, if there is a corresponding "account management system" (such as the Iron General system) within the enterprise, then the account here needs to be configured by the user according to the actual situation Use; because the operating platform itself is not directly related to the account authentication module on the server operating system, only account configuration maintenance management is provided here.

Each business has built-in default system accounts: Linux `root`, Windows `system`, and Windows `Administrator`. Custom accounts are still created with the rules below. A job step can also reference these accounts through an `Account` variable instead of hard-coding the account.

![image-20241029165801858](media/image-20241029165801858.png)

## Create an account

Click the "**New**" button above the form to create a new server account:

![image-20241029170011868](media/image-20241029170011868.png)

- purpose

   Select the corresponding account to use, such as `system account` `database account`

- type

   According to different objects, select the corresponding account type

   - Supported types of system accounts: `Linux` `Windows`
   - Supported types of database accounts: `MySQL` `Oracle` `DB2`

- name

   The actual name of the account, that is, the real name on the server operating system, such as `root` `user00`

   Each business already has built-in accounts, so you do not need to create them: Linux `root`, and Windows `system` and `Administrator`. When a Windows target is executed through the fast-execute API, a password can also be passed in the request.

- alias

   The alias of the account, it is more necessary in the case of an account with the same name

- password

   The password of the server account, such as the Administrator password of the Windows operating system

- Confirm Password

   Confirm the password twice

- describe

   Fill in the description of the applicable scenarios or application objects of the account