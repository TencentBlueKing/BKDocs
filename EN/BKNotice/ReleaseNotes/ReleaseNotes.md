# Release Notes

## V1.8.0 (2026-11)

### New

- Support selecting a publishing time zone in the effective time picker; the historical announcement list displays times in the current user's time zone.

### Improvements

- Integrated the permission center IAM v4 authorization model.
- Added filtering by publisher in the historical announcement list.
- Added Chinese and English name support for integrated applications.
- Upgraded the BlueKing PaaS application spec to `specVersion: 3` and Python runtime to `3.11.17`.

### Upgrade Notes

- Before upgrading, refer to the Operations Guide to confirm that IAM v4, User Management, and Permission Center environment variables are properly configured.
