# 1. Patch Microsoft.OpenApi to 2.7.5

**Decision:** Pin Microsoft.OpenApi to 2.7.5 instead of 2.0.0.
**Why:** 2.0.0 has a high-severity security warning (GHSA-v5pm-xwqc-g5wc).
2.7.5 is the fixed version in the same 2.x line.
**Options weighed:** keep 2.0.0 and ignore the warning, or apply the patch.
**Cost:** one package differs from the class demo. If anything breaks
with Scalar or the OpenAPI document, I go back to the demo version.