# CHANGELOG

## V0.1
-Created install.sql with working but probably under tested working encode/decode

## V0.2
-Added spec tests & fixed any failures

## V0.3
-Marked pure helpers and decode as IMMUTABLE
-Kept table-backed encode STABLE (it reads sqids.blocklist)
-Added sqids.encodeImmutable for generated columns (compiled-in default blocklist, or a TEXT[] argument)
-Reject negative and NULL numbers instead of hanging in toId

## V0.4
-Blocklist matching now follows the Sqids spec: words with digits only block IDs that start or end with them, and words shorter than 3 characters are ignored. v0.3 checked for a literal `\d`, so it blocked digit words anywhere and produced a few different IDs. Decoding is unaffected.
-Added sqids.prepare and sqids.encode / sqids.decode with a sqids.prepared value: validate, shuffle and compile once, then encode in about 7 µs per ID
-Compile blocklists once into a jsonb key set (lowercased, short words dropped, plus the first and last 4 characters of each word), so an ID is cleared by a few binary-search lookups instead of a loop over every word, whatever the list size; whole words are only checked when a lookup hits. A trigger keeps sqids.blocklist compiled into sqids.blocklist_compiled
-Fixed: a NULL alphabet no longer hangs encode (it returns NULL)
-Rewrote the encoder and decoder around string operations; the existing wrappers are inlinable SQL, so constant alphabets are validated and shuffled once per statement
-Blocklist words and IDs are lowercased ASCII-only (plus the Kelvin sign, which JS lowercases to k), so IDs no longer depend on the database locale (in a Turkish locale, `lower('I')` is not `i`)
-sqids.encode no longer needs SELECT on sqids.blocklist: the compiled list is read through a SECURITY DEFINER function
-Blocklist edits are serialized (a statement-level lock taken before rows change), and every statement on sqids.blocklist recompiles the whole list
-NULLs: encode and decode with a NULL alphabet return NULL (v0.3 decode returned {NULL}), except that an empty array still encodes to '' and an empty id decodes to {}; decode(NULL) returns NULL instead of raising; isBlockedId(NULL) is false
-The encode wrappers are inlined, so a constant invalid alphabet now raises when the statement is planned, even if no row is encoded
