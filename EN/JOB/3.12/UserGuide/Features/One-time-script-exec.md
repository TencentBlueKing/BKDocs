# Execute the script quickly

The usage scenario provided by the quick execution script is for one-time tasks that need to be executed quickly, and the script logic may be repeatedly adjusted to execute to obtain the results that the user wants to know, similar to the effect of executing on the console of the terminal springboard.

![image-20241029175930094](media/image-20241029175930094.png)

- mission name

   The name of the task executed by the script this time, so that it can be traced in the execution history later

- Script source

   There are two ways to provide the script content of this execution: `Custom` and `Quoted`

   - "Custom" means that the user directly writes the script content in the script editor of the current page
     - In the upper right corner of the script editing box, `Upload`, `Drafts`, `Full-screen`, and the [AI Assistant](AI-assistant.md) are available. The editor is Monaco
   - "Quoted" is to support the execution of existing scripts from the script management or public script library
     - Quoted script content cannot be edited

- script content

   Displays the current manually entered or quoted script content area. The supported script languages are: `Shell` `Bat` `Perl` `Python` `Powershell` `SQL`. The editor is Monaco and supports search. Use the [AI Assistant](AI-assistant.md) in the editor to check the script.

- Interpreter (Windows)

   When the script type is not Shell or SQL, you can select "custom Windows interpreter path" and enter the absolute `.exe` path on the target, such as `D:\Software\python3\python.exe`. Do not include command-line options. This applies only to Windows. If the targets also include Linux hosts, Linux still uses the system interpreter.

- Script parameters

   The parameter passed in when the script is executed is the same as the parameter passed format when the script is executed on the terminal, such as: `./test.sh xxxx xxx xxx`

   The `Sensitive Parameters` feature supports masking of script parameters, which is useful when the parameter information is sensitive.

- timeout duration

   The timeout setting for this script execution, when the script execution exceeds this time, it will be automatically closed, and the result is regarded as "execution timeout". The allowed range is 1 second to 259200 seconds (72 hours). The default is 7200 seconds when the field is left empty. The platform can set a stricter maximum per business.

- Execution account

   Select the account related to the target server for script execution, such as `root` on Linux or `system` / `Administrator` on Windows

- target server

   Obtain execution objects from the BlueKing configuration platform. Hosts can be selected by `topology IP`, `manual IP / Host ID`, `topology node`, and `dynamic group`, or you can switch to containers (see [Container Execution](container-execute.md)). The selector can copy Host ID and cloud-area:IP. Selecting every node in the business asks for confirmation. Execution operations can request permission by topology node. See [How to request permission by topology node for an execution](../FAQs/how-to-apply-permission-by-topo-node.md).

In order to meet the usage scenarios that require repeated parameter adjustment and execution, the page also provides a quick view of the last 5 execution records:

![image-20241029180120371](media/image-20241029180120371.png)