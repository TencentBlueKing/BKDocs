# [Tips #01] Associating Modules & Clusters in Log Search

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

Have you ever found an error log for a host in Log Search, only to realize you cannot tell which CMDB set (cluster) and module that host belongs to right on the search page?

Have you found yourself juggling BlueKing Log Platform (BKLog) in one browser tab and CMDB (BKCC) in another just to look up a host's cluster and module?

**How can you display a host's associated CMDB cluster and module directly in BKLog?**

In just 4 simple steps, you can associate CMDB modules and sets with your log search results so you can see every host's cluster and module directly in BKLog—no more manual lookups in CMDB.

**Step 1: Click the Settings icon on the Explore (Log Search) page**

![BKLog Global Settings & Field Display (English)](media/en_05_retrieve_global_settings.png)

**Step 2: Configure Display Fields — select `__module__` and `__set__` on the left and add them to the right**

![BKLog Global Settings & Field Display (English)](media/en_05_retrieve_global_settings.png)

**Step 3: Click Save (you can drag fields on the right to reorder them)**

![BKLog Global Settings & Field Display (English)](media/en_05_retrieve_global_settings.png)

**Step 4: Return to Explore — the module and cluster columns now appear in your search results**

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)
