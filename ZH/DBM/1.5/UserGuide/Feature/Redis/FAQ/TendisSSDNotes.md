---
docid: 4013643348
title: TendisSSD使用特别说明
synced_at: 2026-05-09 11:20:00
---

# TendisSSD使用特别说明

***!!#ff0000 写在最前：Tendis SSD版本按规划不再进行迭代，为了稳定性和可维护性，建议存量集群都逐步迁移到Tendisplus集群。!!***

1. 在使用TedisSSD时，**所有类型value需小于1kb**
	     -原因：value过大会导致实例CPU非常高、磁盘放大严重、延迟非常高、会有OOM的风险
2. 如果**对延迟有要求**，比如百ms以内延迟， 需要保证TendisSSD存储key**全部为string类型**，并且value大小小于1kb
	     -原因：符合类型在rocksdb中属于范围查找（比如显示的hgetall，或者key过期都会导致延迟极其不稳定，而string类型属于点查询有一定的延迟保障）
3. **List要求元素个数不超过5000**，并且不能使用 LRANE 等范围操作，**在设计key命名规则时，需保证：随机因子(openid/QQ)在key名最前面**
	     -原因：List元素在过期、或者查询时，会影响到主线程，使得集群延迟不可控
4.  **Hash要求元素个数不超过5000**，并且不能使用 HGETALL，HVALS 操作（都会返回所有value，时间复杂度都是O(N)， N 为哈希表的大小），在设计key命名规则时，**需保证：随机因子(openid/QQ)在key名最前面**
	    -原因：Hash元素在过期、或者查询时，会影响到主线程，使得集群延迟不可控
5. **Set要求元素个数不超过5000**，并且不能使用 SMEMBERS 范围操作，在设计key命名规则时，**需保证：随机因子(openid/QQ)在key名最前面**
	   -原因：Set元素在过期、或者查询时，会影响到主线程，使得集群延迟不可控
6. **Zset不要使用**TendisSSD存储 「独立到Cache集群」
	   -原因：Zset经常会伴随复杂操作，不如ZRANGE、ZRANGEBYSCORE等，此类命令性能差、延迟不稳定
7. **使用pipeline时不能和 hgetall 、hmget、hmget、mset、mget 命令一起使用，且单次pipeline内命令个数控制在10以内**
	   -原因：使用pipeline叠加是的 放大倍数不可控，可能会带来恐怖的放大倍数，影响集群整体容量
	   
8.  **setrange不要和expire同时使用**
-原因：存在未修复Bug，同时使用会导致实例core。
