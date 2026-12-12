# storage module

**Owns:** `/storage/v1`.

- **Upload:**
  1. Check the bucket limits (size, mime).
  2. As the user, `INSERT INTO storage.objects …` (RLS decides; a failure → 403).
  3. Stream to S3 at `<project>/<bucket>/<name>`.
  4. Update the metadata.
  Rolled back if the upload fails.
- **Download:** as the user, `SELECT` the object row (RLS) → stream from S3; public buckets skip the RLS for reads.
- **Signed URLs:** HMAC with the expiry; no RLS at use time (checked at signing).
- **Transforms:** imgproxy behind a cache; the width/height/quality limits.
