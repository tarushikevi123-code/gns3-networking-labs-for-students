# Results

Checkpoint C5 was verified.

- WebDAV: directory listing and authenticated download succeeded; unauthenticated access returned `401 Unauthorized`.
- SFTP: file retrieval succeeded using SSH key authentication.
- SMBv3: retrieval succeeded; upload to the read-only share was denied.
- Integrity: SHA-256 hashes of the original and all three downloaded files matched.

Reference file: `C5 reference` (13 bytes).

SHA-256:
`8e148f2821aab72650dbe39cb38dec6f9aa5f06f967ec82285b125c7b93dee32`
