# Job management

"Operation" is one of the core capabilities of the BlueKing operation platform! Its concept is: through the process orchestration capability, multiple script execution or file distribution steps involved in the operation and maintenance operation scenario are combined into a job template. This job template includes as much as possible the common logic related to the scenario, and then The corresponding execution plan is derived according to the actual usage scenario, so the relationship between the job template and the execution plan is "one-to-many".

## Job list

![image-20241029180746000](media/image-20241029180746000.png)

The job list page supports classification management by `tag`, so that the job templates of different scenarios can be well stored and easy to find; the management of tags supports adding/editing directly in the form, which is very convenient! In addition, you can also add personal favorites to the job templates you care about, and you can quickly and easily access them from the home page.

## Create job template

![image-20241029180828289](media/image-20241029180828289.png)

The job template consists of 3 parts: "basic information/global variables/job steps":

1. Basic Information

    - template name

      Set the name of the job template

    - scene label

      Set the classification label of the job template usage scenario

    - template description

      Remarks A detailed description related to the use of job templates

2. Global variables

    ![image-20261013202510](media/image-20261013202510.png)

    - variable type

      - string

        Ordinary string type variables, no usage restrictions, can be shared across hosts or steps

      - Namespaces

        It works as its name suggests. Variables have their own namespaces on different hosts, and the hosts will not affect each other.

      - execution target

        Upgraded from the earlier `host list`. It shares one set of execution objects across steps, and can include hosts and containers. Business sets and tenant sets do not support dynamic groups or containers.

      - ciphertext

        The product layer of the operation platform encrypts ciphertext variables to protect their privacy and will not be displayed in plaintext
      
      - array

        Array structures dedicated to shell scripts, including `associative arrays` and `indexed arrays`

      - Account

        The form label is `Account`. Reference this variable as the account in a script or file step, instead of hard-coding the account. See [How to use an Account variable](../Best-Practices/How-to-use-account-variable.md)

    - variable name

      That is, the name of the variable, which follows the naming convention of the Linux operating system for variables. The form label is **Name**

    - Default value

      The form label is **Default value**. For an execution-target variable, use **+ Execution target**. Check **Is required** when the value must be filled in before execution. After a plan is created, each variable can keep this default or not. The info icon on the plan shows the current mode. **Not following the homework** means the plan value does not change with a new job version and must be edited on the plan. See [What does “Not following the homework” mean for a plan variable?](../FAQs/what-is-follow-template.md)

    - variable description

      It is used to mark the detailed description information such as the purpose and function of the variable

    - other

      - variable assignment

        Indicates that the value of the variable can be changed in any step

      - required

        Indicates that the variable must be filled in before the job is executed and cannot be empty

3. Job steps

    ![image-20241029180938296](media/image-20241029180938296.png)

    - step type

      There are currently 3 types of steps, namely: `execute script`, `distribute file` and `manual confirmation`

    - step name

      Used to indicate the specific role of the step

    - Step content

      The steps of `executing scripts` and `distribution files` are the same as the quick execution method, and will not be repeated here. Starting with 3.12, a step target can be a host or a container, a script step can set a custom interpreter for Windows targets, and the account can reference an `Account` variable.

      The step type of `manual confirmation` is unique to the job, so let’s explain it in detail:

      ![image-20241029181006280](media/image-20241029181006280.png)

      - Confirmor

        The actual stakeholders who fill in the confirmation step, other people who are not in the confirmation list cannot perform the confirmation operation!

      - method to informe

        Select how to send a message to notify "Confirmer" when running to this step

      - confirm description

        Remark some items that need to be checked by the confirmer in the current execution scenario, and clearly describe the points that need to be confirmed.

    - error handling
     
      When the step execution fails, if `Auto Ignore Error` is checked, the process will ignore the failure and continue to execute



## Template debugging

![image-20241029181115822](media/image-20241029181115822.png)

The "**debug**" function of the job template is specially designed for the template owner who needs to debug after changing the template logic. The job content in the debugging mode will be completely consistent with the job template, without the need to Synchronize to get the latest status.



## Generate execution plan

![image-20241029181207287](media/image-20241029181207287.png)

After the job template is created, one or more "**Execution Plans**" customized according to the scenario requirements can be created from the template; each execution plan can check the steps it needs from the template and keep its own global variable values.

![image-20261013202610](media/image-20261013202610.png)

The info icon on a plan variable shows the current mode. In the screenshot the tooltip is **Not following the homework**: the default value does not change with a new version of the job, and must be modified on the plan when needed.

<font color=red>Important! Besides selecting steps and editing global variables that are not following the homework, an execution plan cannot change step order, cannot change step content, and cannot delete global variables. </font>



## Run the execution plan

![image-20241029181313400](media/image-20241029181313400.png)

Select the execution plan you need, click "**Execute**" to go to the execution page; for the execution plan with global variables set, you will first enter the global variable confirmation page, in this page, users can follow their own needs Modify the scene and fill in the corresponding variable value, confirm and then click Execute.

![image-20241029181711532](media/image-20241029181711532.png)

After the execution starts, you can see the overall execution status of the task, including the current progress, time-consuming, status and other information of the task; click on a step to enter and view the execution details of the step:

![image-20241029181747019](media/image-20241029181747019.png)

On the step execution details page, you can view information such as the execution time, return code, and result log of each target server; in addition, some auxiliary functions are provided to help users view configurations related to this step, Step information, including operation records.

## Import and Export

![image-20241029181905507](media/image-20241029181905507.png)

Check the job templates that need to be exported from the list, and click the `Export` button to export them.

### Export process

![image-20241029182011116](media/image-20241029182011116.png)

The process is as follows: `User Notice` -> `Export Content Confirmation` -> `Export Settings` -> `Start Export`

1. Notice to users

    Job export/import will have some established rules, which are described in detail in the first step of import/export `User Notice`, please read it carefully for the first time use.

2. Export content confirmation

    ![image-20241029182044653](media/image-20241029182044653.png)

    In this step, users can customize and select the job execution schemes that need to be exported, without exporting all of them.

3. Export settings

    ![image-20241029182132549](media/image-20241029182132549.png)

    Mainly some general basics and security settings for the exported compressed package;

    - Compression package name

      Support for customizing the name of the exported file compression package

    - Processing of ciphertext variable values

      When the exported job contains variables of `ciphertext` type, here you can set whether to export the original value of the ciphertext, or choose not to export

    - encrypt documents

      After setting the password, you need to enter the correct password when importing

    - Document validity period

      Select the import validity period of the file compression package. After the validity period, it will no longer be imported

4. Start the export

    ![image-20241029182157573](media/image-20241029182157573.png)

    This step will officially start the job export action. After the export task is completed, a pop-up window will automatically pop up to save the file locally. If you lose it, you can click `Re-download file` to download it again.

### Import process

![image-20241029182334883](media/image-20241029182334883.png)

The process is as follows: `User Notice` -> `File Package Upload` -> `Import Content Confirmation` -> `Import Settings` -> `Start Import`

1. Notice to users

    Job export/import will have some established rules, which are described in detail in the first step of import/export `User Notice`, please read it carefully for the first time use.

2. File package upload

    ![image-20241029182403778](media/image-20241029182403778.png)

    After clicking Upload file compression package, if the background detects that the file is encrypted, a password input box will pop up automatically, and the correct password must be filled in to continue importing

3. Import content confirmation

    ![image-20241029182545173](media/image-20241029182545173.png)

    In this step, users can select the job templates or execution plans to be imported as needed, without importing all of them.

4. Import settings

    ![image-20241029182608670](media/image-20241029182608670.png)

    - duplicate name suffix

      When the imported job template name already exists, the suffix name will be automatically appended according to this setting

    - Job ID handling

      Select what to do with job template IDs after import

5. Start the import

    ![image-20241029182630019](media/image-20241029182630019.png)

    This step will officially start the job import task. During the import process, you can click the link in the log to view the job information that has been successfully imported in time.

## Video guide

▶️[How to implement job scheduling in different scenarios](https://www.bilibili.com/video/BV1CY411H7JC/)