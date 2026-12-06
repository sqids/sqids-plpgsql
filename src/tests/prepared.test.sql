CREATE OR REPLACE FUNCTION sqids.prepared_test() RETURNS VOID AS $$
DECLARE
  cfg sqids.prepared;
  alphabet TEXT;
  got TEXT;
  ext TEXT;
  mismatches INT;
  vol CHAR;
BEGIN
  RAISE NOTICE 'sqids.prepared_test';
  PERFORM sqids.defaultBlocklist();

  RAISE NOTICE 'prepare() with defaults matches encode / decode';
  IF sqids.encode(array[1, 2, 3], sqids.prepare()) = '86Rf07'
     AND sqids.decode('86Rf07', sqids.prepare()) = array[1, 2, 3]::BIGINT[] THEN
    RAISE NOTICE '  PASSED';
  ELSE
    RAISE NOTICE '  FAILED; got %', sqids.encode(array[1, 2, 3], sqids.prepare());
  END IF;

  RAISE NOTICE 'prepare() uses the default blocklist';
  IF sqids.encode(array[4572721], sqids.prepare()) = 'JExTR' THEN
    RAISE NOTICE '  PASSED';
  ELSE
    RAISE NOTICE '  FAILED; got %', sqids.encode(array[4572721], sqids.prepare());
  END IF;

  RAISE NOTICE 'a NULL blocklist means no blocklist';
  IF sqids.encode(array[4572721], sqids.prepare(minLength => 0, blocklist => NULL)) = 'aho1e' THEN
    RAISE NOTICE '  PASSED';
  ELSE
    RAISE NOTICE '  FAILED';
  END IF;

  RAISE NOTICE 'prepared ids match encodeImmutable, including past the precomputed shuffles';
  mismatches := 0;
  FOREACH alphabet IN ARRAY ARRAY['abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789', 'S68RJ4EL7MNCZQFPG3A95YKHWXUITD02BV1', '0123456789', 'abc'] LOOP
    FOR ml IN 0 .. 3 LOOP
      cfg := sqids.prepare(alphabet, ml * 13);
      SELECT count(*) INTO mismatches FROM (
        SELECT n FROM generate_series(0, 60) n
        WHERE sqids.encode(array[n, n * 7919, 1], cfg) <> sqids.encodeImmutable(array[n, n * 7919, 1], alphabet, ml * 13)
           OR sqids.encode(array[n, 1, 2, 3, 4, 5, 6, n], cfg) <> sqids.encodeImmutable(array[n, 1, 2, 3, 4, 5, 6, n], alphabet, ml * 13)
           OR sqids.decode(sqids.encode(array[n, 1, 2, 3, 4, 5, 6, n], cfg), cfg) <> array[n, 1, 2, 3, 4, 5, 6, n]::BIGINT[]
      ) x;
      EXIT WHEN mismatches > 0;
    END LOOP;
    EXIT WHEN mismatches > 0;
  END LOOP;
  IF mismatches = 0 THEN
    RAISE NOTICE '  PASSED';
  ELSE
    RAISE NOTICE '  FAILED; % mismatches for alphabet %', mismatches, alphabet;
  END IF;

  RAISE NOTICE 'prepare() with a custom blocklist matches encodeImmutable with that list';
  cfg := sqids.prepare('abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789', 0, ARRAY['JSwXFaosAN', 'OCjV9JK64o', 'rBHf', '79SM', '7tE6']);
  IF sqids.encode(array[1000000, 2000000], cfg) = '1aYeB7bRUt'
     AND sqids.encodeImmutable(array[1000000, 2000000], 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789', 0, ARRAY['JSwXFaosAN', 'OCjV9JK64o', 'rBHf', '79SM', '7tE6']) = '1aYeB7bRUt' THEN
    RAISE NOTICE '  PASSED';
  ELSE
    RAISE NOTICE '  FAILED; got %', sqids.encode(array[1000000, 2000000], cfg);
  END IF;

  RAISE NOTICE 'decode with a prepared alphabet matches decode with the alphabet, valid or not';
  cfg := sqids.prepare('S68RJ4EL7MNCZQFPG3A95YKHWXUITD02BV1', 8);
  SELECT count(*) INTO mismatches FROM (VALUES ('S'), ('SS'), ('SB1'), ('X3Y7QIXH'), ('lowercase'), (''), ('5ZZZZZZZZZ'), ('UJRN4WFL')) v(id)
  WHERE sqids.decode(v.id, cfg) IS DISTINCT FROM sqids.decode(v.id, 'S68RJ4EL7MNCZQFPG3A95YKHWXUITD02BV1');
  IF mismatches = 0 THEN
    RAISE NOTICE '  PASSED';
  ELSE
    RAISE NOTICE '  FAILED; % mismatches', mismatches;
  END IF;

  RAISE NOTICE 'prepare() rejects a bad alphabet';
  BEGIN
    PERFORM sqids.prepare('aab');
    RAISE NOTICE '  FAILED';
  EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '  PASSED';
  END;

  RAISE NOTICE 'NULL alphabets and ids give NULL or false, not errors';
  IF sqids.encode(array[1], sqids.prepare(NULL)) IS NULL
     AND sqids.decode('abc', sqids.prepare(NULL)) IS NULL
     AND sqids.decode('abc', NULL::TEXT) IS NULL
     AND sqids.encode(array[1, 2], NULL::TEXT) IS NULL
     AND sqids.encode('{}'::BIGINT[], NULL::TEXT) = ''
     AND NOT sqids.isBlockedId(NULL, ARRAY['abcd'])
     AND NOT sqids.isBlockedId(NULL) THEN
    RAISE NOTICE '  PASSED';
  ELSE
    RAISE NOTICE '  FAILED';
  END IF;

  RAISE NOTICE 'prepare, encode(prepared) and decode(prepared) are IMMUTABLE';
  SELECT string_agg(DISTINCT p.provolatile::TEXT, '') INTO vol
  FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
  WHERE n.nspname = 'sqids' AND (p.proname = 'prepare'
    OR (p.proname IN ('encode', 'decode') AND pg_get_function_identity_arguments(p.oid) LIKE '%sqids.prepared'));
  IF vol = 'i' THEN
    RAISE NOTICE '  PASSED';
  ELSE
    RAISE NOTICE '  FAILED; volatility %', vol;
  END IF;

  RAISE NOTICE 'encode with prepare() is allowed in a generated column';
  DROP TABLE IF EXISTS sqids.prepared_gen_test;
  CREATE TABLE sqids.prepared_gen_test (
    id integer PRIMARY KEY,
    external_id text GENERATED ALWAYS AS (
      sqids.encode(ARRAY[id]::BIGINT[], sqids.prepare('abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789', 5))
    ) STORED
  );
  INSERT INTO sqids.prepared_gen_test(id) VALUES (1);
  SELECT external_id INTO ext FROM sqids.prepared_gen_test WHERE id = 1;
  got := sqids.encodeImmutable(ARRAY[1]::BIGINT[], 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789', 5);
  IF ext = got THEN
    RAISE NOTICE '  PASSED';
  ELSE
    RAISE NOTICE '  FAILED; generated=% expected=%', ext, got;
  END IF;
  DROP TABLE sqids.prepared_gen_test;
END
$$ LANGUAGE plpgsql;
