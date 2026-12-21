# Log Desensitization

BlueKing Log Platform (BKLog) provides log desensitization for ingested logs, allowing users to match target content using parsed fields and regular expressions to meet desensitization requirements across diverse scenarios.

### Configuration Modes
#### Regular Expression + Field Name
Provides precise matching by combining a regular expression with a field name (`Key`), preventing regex rules from over-matching recurring patterns in unrelated fields.
**Log Sample:**
`time` (13 digits): `1697422130000`
`dtEventTimeStamp` (13 digits): `1697422130004`
Expected behavior: Mask the middle digits of the fixed-length number without affecting other fields.
Result: Exact match—the rule does not apply to the `time` field.
![BKLog Log Desensitization (English)](media/en_15_manage_desensitize.png)
**Final Result:**
![BKLog Log Desensitization (English)](media/en_15_manage_desensitize.png)

#### Field Name Only
Designed for well-structured, standardized logs with clear, unambiguous field names. Enables quick field-based desensitization without writing regular expressions, and supports configuring multiple field names at once (such as mobile number fields like `phone`, `iphone`, and `Tel`).
**Log Sample:**
Expected behavior: Mask fields with homogeneous content that can be configured in bulk.
Result: Fast masking that produces the expected output (the screenshot illustrates a single-log simulation; in practice, this is most often used across multiple logs).
![BKLog Log Desensitization (English)](media/en_15_manage_desensitize.png)
**Final Result:**
![BKLog Log Desensitization (English)](media/en_15_manage_desensitize.png)

#### Regular Expression Only
Provides rule-based desensitization using regular expression matching. Ideal for broad, pattern-based sensitive keywords across logs, such as extra-long numeric strings or fixed-format generated IDs.
**Log Sample:**
Expected behavior: Match 13-digit numbers anywhere in the log.
Result: Desensitize 13-digit numbers while preserving the first 3 and last 3 digits.
![BKLog Log Desensitization (English)](media/en_15_manage_desensitize.png)
**Final Result:**
![BKLog Log Desensitization (English)](media/en_15_manage_desensitize.png)

#### Desensitization Operators
Desensitization operators define how matched content is transformed. Two operators are currently supported: **Replace** and **Mask**.
- **Replace**: Replaces matched content with a target string, supporting partial replacement via regex patterns.
![BKLog Log Desensitization (English)](media/en_15_manage_desensitize.png)
- **Mask**: Masks parts of the matched content to obscure its identifying characteristics.
![BKLog Log Desensitization (English)](media/en_15_manage_desensitize.png)
**Result**
Supports both query-time desensitization and export desensitization. Once configured, matched sensitive content is rendered according to the configured desensitization format.
![BKLog Log Desensitization (English)](media/en_15_manage_desensitize.png)

### Desensitization Results
Configure once to cover every desensitization scenario:
- **Platform-wide**: UI surfaces—including syntax suggestions, Dashboards, and BlueKing Monitor (BKMonitor)—all display desensitized content.
- **Downloads**: Meets requirements for downloading and externally sharing desensitized log data.
- **Permission-based Isolation**: Uses permission group isolation so different users on the same platform see appropriately scoped outputs.

### Key Highlights
#### Hierarchical Management
Provides multi-tier desensitization rule management tailored to different governance needs. Two hierarchy levels—**Global** and **Business**—support both organization-wide standards and business-specific custom rules.
#### Automatic Matching
Offers one-click desensitization rule matching that automatically applies matching rules to target content and recommends rules based on log content, eliminating tedious manual setup and reducing configuration complexity.
![BKLog Log Desensitization (English)](media/en_15_manage_desensitize.png)  ![BKLog Log Desensitization (English)](media/en_15_manage_desensitize.png)
#### Permission Integration (In Development)
Unifies desensitization with permission controls on a single platform to govern log viewing, downloading, and exporting.
#### Real-Time Preview
Visual configuration workflow with real-time preview of desensitized output—no repeated trial-and-error debugging required.
