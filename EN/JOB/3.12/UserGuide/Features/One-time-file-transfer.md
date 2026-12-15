# Quickly distribute files

Same as the usage scenario provided by the "Quickly Execute Script" function, the purpose of quickly distributing files is also to allow users who need to transfer files at one time to quickly execute and get results here.

![image-20241029180411040](media/image-20241029180411040.png)

- mission name

   The task name of the distribution file, which is convenient for follow-up in the execution history

- timeout duration

   The timeout setting for the distribution file, when the file transfer time exceeds, it will be automatically closed, and the result is considered as "execution timeout". The default is 7200 seconds when the field is left empty. The allowed range is 1 second to 259200 seconds, and an administrator can set a stricter maximum per business.

- Upload/download speed limit

   Since the default configuration of the BlueKing management and control platform Agent will be limited according to the server bandwidth and resource usage, to prevent the occurrence of machines that cause business down due to the tasks performed; so when the user himself confirms that the machine allows maximum transmission, by The speed limit setting can increase the transmission rate

- File source

   On the form the field is **File source**. Add files with:

   ![image-20261013201410](media/image-20261013201410.png)

   - `Local file`: upload from the current browser. In a containerized environment, a machine outside the cluster that already has an Agent installed can also be the local source
   - `Remote file`: select from a managed host
   - `File Sources`: select from a connected object-storage file source (the file-source feature must be enabled; see [File Sources](File-source.md))

- Target path

   The absolute path address of the file distribution to the target server, providing 2 built-in variables available:

   ![image-20241029180505573](media/image-20241029180505573.png)

- transfer mode

   > `Force mode`: No matter whether the target path exists or not, it will be forced to transfer according to the target path specified by the user (if it does not exist, it will be created automatically)
   >
   > `Strict Mode`: Strictly judge whether the target path exists, if not, the task will be terminated directly
  
- Account

   The account on the target, such as `root` on Linux or `system` / `Administrator` on Windows. A job step can also reference an `Account` variable.

- target server

   Obtain execution objects from the BlueKing configuration platform. Hosts can be selected by `static IP`, `dynamic topology`, `dynamic group`, and `manual IP / Host ID`, and containers can be selected as well. The selector can copy Host ID and cloud-area:IP. Selecting every node in the business asks for confirmation.

- Rolling execution

   Roll by `transfer target` or `source file`. See [Rolling execution](Rolling-execute.md).

Similarly, in order to meet the usage scenarios where files need to be transferred repeatedly, the page provides the function of quickly viewing the last 5 file distribution records:

![image-20241029180613367](media/image-20241029180613367.png)