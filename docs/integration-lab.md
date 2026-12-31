<!-- docs/integration-lab.md -->

# Synthetic delivery recovery

Open **Developer Tools → Integration Lab**. No provider, credentials, wall clock
or delivery queue is involved. Each form has a fresh request key. Reposting it
for the same owner and scenario returns the existing receipt. Bookmark the
receipt to resume after reload.

| Scenario | Expected receipt |
| --- | --- |
| Timeout | Back off for 1s and then 2s, deliver at T+3 |
| Transient | Retry once after 1s |
| Rate limit | Honor Retry-After of 30s |
| Permanent | Reject and require a new request |
| Duplicate | Apply sequence 1 once |
| Out of order | Apply sequence 2 and ignore sequence 1 |

A row lock protects each recovery step. A stale attempt number, early retry or
terminal receipt cannot apply a second delivery. Run the request suite including
the committed-data concurrency case and the integration_lab browser tests.
Synthetic receipts are stored until their owner is deleted.

—
Stan Carver II
Made in Texas 🤠
https://stancarver.com
