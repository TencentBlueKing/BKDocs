# How to Implement Loops with Exclusive Gateways

In operational workflows, you may need to execute a set of steps repeatedly—for example, rolling through a list of target IPs one by one instead of running in parallel. You can implement this pattern using an Exclusive Gateway.

## 1. Connect an Outgoing Branch Back to the Loop Start Node

![Loop wiring](../assets/循环.png)

## 2. Expose the Start Node's Loop Counter as a Global Variable

Toggle the start node's **Loop Count** output parameter as a global variable so downstream branch conditions can decide whether to continue or exit the loop.

![Expose loop counter variable](../assets/循环变量.png)

## 3. Configure Continue and Exit Branch Expressions

Use `${_loop}` in the Exclusive Gateway branch expressions to control loop continuation and termination:

Continue branch:

![Loop continue branch](../assets/循环未结束.png)

Exit branch:

![Loop exit branch](../assets/循环已结束.png)

## 4. Iterate Through Target IPs

![Iterate target IPs](../assets/遍历IP.png)

> Tips: Combine Python variable expressions for dynamic iteration:
> - Get the total number of IPs: `${len(ips.split(","))}`
> - Pick the current IP for each iteration: `${ips.split(",")[_loop - 1]}`
