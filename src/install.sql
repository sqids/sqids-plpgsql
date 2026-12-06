DROP SCHEMA IF EXISTS sqids CASCADE;
CREATE SCHEMA sqids;

CREATE TABLE sqids.blocklist(
  str TEXT PRIMARY KEY
);

-- The blocklist in sqids.blocklist, compiled by a trigger.
CREATE TABLE sqids.blocklist_compiled(
  id BOOLEAN PRIMARY KEY DEFAULT TRUE CHECK (id),
  patterns JSONB
);
-- Read on every sqids.encode call: uncompressed is faster to fetch.
ALTER TABLE sqids.blocklist_compiled ALTER COLUMN patterns SET STORAGE EXTERNAL;

-- Everything encode/decode needs, worked out once. Build it with sqids.prepare().
CREATE TYPE sqids.prepared AS (
  alphabet TEXT,        -- validated and shuffled
  min_length INT,
  blocklist JSONB,      -- from sqids.blocklistPatterns(), or NULL for no blocklist
  shuffles TEXT[],      -- precomputed alphabets: element o * shuffle_depth + s is the alphabet after s shuffles at offset o
  shuffle_depth INT
);

CREATE OR REPLACE FUNCTION sqids.defaultBlocklistWords() RETURNS TEXT[] AS $$
  SELECT ARRAY['0rgasm','1d10t','1d1ot','1di0t','1diot','1eccacu10','1eccacu1o','1eccacul0','1eccaculo','1mbec11e','1mbec1le','1mbeci1e','1mbecile','a11upat0','a11upato','a1lupat0','a1lupato','aand','ah01e','ah0le','aho1e','ahole','al1upat0','al1upato','allupat0','allupato','ana1','ana1e','anal','anale','anus','arrapat0','arrapato','arsch','arse','ass','b00b','b00be','b01ata','b0ceta','b0iata','b0ob','b0obe','b0sta','b1tch','b1te','b1tte','ba1atkar','balatkar','bastard0','bastardo','batt0na','battona','bitch','bite','bitte','bo0b','bo0be','bo1ata','boceta','boiata','boob','boobe','bosta','bran1age','bran1er','bran1ette','bran1eur','bran1euse','branlage','branler','branlette','branleur','branleuse','c0ck','c0g110ne','c0g11one','c0g1i0ne','c0g1ione','c0gl10ne','c0gl1one','c0gli0ne','c0glione','c0na','c0nnard','c0nnasse','c0nne','c0u111es','c0u11les','c0u1l1es','c0u1lles','c0ui11es','c0ui1les','c0uil1es','c0uilles','c11t','c11t0','c11to','c1it','c1it0','c1ito','cabr0n','cabra0','cabrao','cabron','caca','cacca','cacete','cagante','cagar','cagare','cagna','cara1h0','cara1ho','caracu10','caracu1o','caracul0','caraculo','caralh0','caralho','cazz0','cazz1mma','cazzata','cazzimma','cazzo','ch00t1a','ch00t1ya','ch00tia','ch00tiya','ch0d','ch0ot1a','ch0ot1ya','ch0otia','ch0otiya','ch1asse','ch1avata','ch1er','ch1ng0','ch1ngadaz0s','ch1ngadazos','ch1ngader1ta','ch1ngaderita','ch1ngar','ch1ngo','ch1ngues','ch1nk','chatte','chiasse','chiavata','chier','ching0','chingadaz0s','chingadazos','chingader1ta','chingaderita','chingar','chingo','chingues','chink','cho0t1a','cho0t1ya','cho0tia','cho0tiya','chod','choot1a','choot1ya','chootia','chootiya','cl1t','cl1t0','cl1to','clit','clit0','clito','cock','cog110ne','cog11one','cog1i0ne','cog1ione','cogl10ne','cogl1one','cogli0ne','coglione','cona','connard','connasse','conne','cou111es','cou11les','cou1l1es','cou1lles','coui11es','coui1les','couil1es','couilles','cracker','crap','cu10','cu1att0ne','cu1attone','cu1er0','cu1ero','cu1o','cul0','culatt0ne','culattone','culer0','culero','culo','cum','cunt','d11d0','d11do','d1ck','d1ld0','d1ldo','damn','de1ch','deich','depp','di1d0','di1do','dick','dild0','dildo','dyke','encu1e','encule','enema','enf01re','enf0ire','enfo1re','enfoire','estup1d0','estup1do','estupid0','estupido','etr0n','etron','f0da','f0der','f0ttere','f0tters1','f0ttersi','f0tze','f0utre','f1ca','f1cker','f1ga','fag','fica','ficker','figa','foda','foder','fottere','fotters1','fottersi','fotze','foutre','fr0c10','fr0c1o','fr0ci0','fr0cio','fr0sc10','fr0sc1o','fr0sci0','fr0scio','froc10','froc1o','froci0','frocio','frosc10','frosc1o','frosci0','froscio','fuck','g00','g0o','g0u1ne','g0uine','gandu','go0','goo','gou1ne','gouine','gr0gnasse','grognasse','haram1','harami','haramzade','hund1n','hundin','id10t','id1ot','idi0t','idiot','imbec11e','imbec1le','imbeci1e','imbecile','j1zz','jerk','jizz','k1ke','kam1ne','kamine','kike','leccacu10','leccacu1o','leccacul0','leccaculo','m1erda','m1gn0tta','m1gnotta','m1nch1a','m1nchia','m1st','mam0n','mamahuev0','mamahuevo','mamon','masturbat10n','masturbat1on','masturbate','masturbati0n','masturbation','merd0s0','merd0so','merda','merde','merdos0','merdoso','mierda','mign0tta','mignotta','minch1a','minchia','mist','musch1','muschi','n1gger','neger','negr0','negre','negro','nerch1a','nerchia','nigger','orgasm','p00p','p011a','p01la','p0l1a','p0lla','p0mp1n0','p0mp1no','p0mpin0','p0mpino','p0op','p0rca','p0rn','p0rra','p0uff1asse','p0uffiasse','p1p1','p1pi','p1r1a','p1rla','p1sc10','p1sc1o','p1sci0','p1scio','p1sser','pa11e','pa1le','pal1e','palle','pane1e1r0','pane1e1ro','pane1eir0','pane1eiro','panele1r0','panele1ro','paneleir0','paneleiro','patakha','pec0r1na','pec0rina','pecor1na','pecorina','pen1s','pendej0','pendejo','penis','pip1','pipi','pir1a','pirla','pisc10','pisc1o','pisci0','piscio','pisser','po0p','po11a','po1la','pol1a','polla','pomp1n0','pomp1no','pompin0','pompino','poop','porca','porn','porra','pouff1asse','pouffiasse','pr1ck','prick','pussy','put1za','puta','puta1n','putain','pute','putiza','puttana','queca','r0mp1ba11e','r0mp1ba1le','r0mp1bal1e','r0mp1balle','r0mpiba11e','r0mpiba1le','r0mpibal1e','r0mpiballe','rand1','randi','rape','recch10ne','recch1one','recchi0ne','recchione','retard','romp1ba11e','romp1ba1le','romp1bal1e','romp1balle','rompiba11e','rompiba1le','rompibal1e','rompiballe','ruff1an0','ruff1ano','ruffian0','ruffiano','s1ut','sa10pe','sa1aud','sa1ope','sacanagem','sal0pe','salaud','salope','saugnapf','sb0rr0ne','sb0rra','sb0rrone','sbattere','sbatters1','sbattersi','sborr0ne','sborra','sborrone','sc0pare','sc0pata','sch1ampe','sche1se','sche1sse','scheise','scheisse','schlampe','schwachs1nn1g','schwachs1nnig','schwachsinn1g','schwachsinnig','schwanz','scopare','scopata','sexy','sh1t','shit','slut','sp0mp1nare','sp0mpinare','spomp1nare','spompinare','str0nz0','str0nza','str0nzo','stronz0','stronza','stronzo','stup1d','stupid','succh1am1','succh1ami','succhiam1','succhiami','sucker','t0pa','tapette','test1c1e','test1cle','testic1e','testicle','tette','topa','tr01a','tr0ia','tr0mbare','tr1ng1er','tr1ngler','tring1er','tringler','tro1a','troia','trombare','turd','twat','vaffancu10','vaffancu1o','vaffancul0','vaffanculo','vag1na','vagina','verdammt','verga','w1chsen','wank','wichsen','x0ch0ta','x0chota','xana','xoch0ta','xochota','z0cc01a','z0cc0la','z0cco1a','z0ccola','z1z1','z1zi','ziz1','zizi','zocc01a','zocc0la','zocco1a','zoccola']::TEXT[];
$$ LANGUAGE sql IMMUTABLE;

CREATE OR REPLACE FUNCTION sqids.shuffle(alphabet TEXT) RETURNS TEXT AS $$
DECLARE
  chars TEXT[] := string_to_array(alphabet, NULL);
  n BIGINT := length(alphabet);
  i BIGINT := 0;
  j BIGINT := n - 1;
  r BIGINT;
  temp TEXT;
BEGIN
  WHILE j > 0 LOOP
    r := (i * j + ascii(chars[i + 1]) + ascii(chars[j + 1])) % n;
    temp := chars[i + 1];
    chars[i + 1] := chars[r + 1];
    chars[r + 1] := temp;
    i := i + 1;
    j := j - 1;
  END LOOP;

  RETURN array_to_string(chars, '');
END;
$$ LANGUAGE plpgsql IMMUTABLE;

CREATE OR REPLACE FUNCTION sqids.checkAlphabet(alphabet TEXT) RETURNS BOOLEAN AS $$
BEGIN
  IF LENGTH(alphabet) < 3 THEN
    RAISE EXCEPTION 'Alphabet must have at least 3 characters';
  END IF;

  IF octet_length(alphabet) <> length(alphabet) THEN
    RAISE EXCEPTION 'Alphabet must not contain multibyte characters';
  END IF;

  IF (SELECT count(DISTINCT c) FROM unnest(string_to_array(alphabet, NULL)) c) <> length(alphabet) THEN
    RAISE EXCEPTION 'Alphabet must not contain duplicate characters';
  END IF;

  RETURN TRUE;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- Compiles a blocklist the way the Sqids spec does: words are lowercased, and words shorter than 3
-- characters are dropped. Returns NULL when no words are left. Otherwise returns one jsonb object used
-- as a set, so each check is a binary search over its keys, whatever the list size. The keys are:
--   '3' || word   the 3-character words (an id of 3 characters or fewer is blocked if it equals one)
--   'd' || word   the longer words containing a digit (they block an id that starts or ends with them)
--   'w' || word   the longer words without digits (they block an id that contains them)
--   'h' / 't' || the first / last 4 characters of each 'd' word
--   'p' || the first 4 characters of each 'w' word
--   'D' / 'W'     the length of the longest 'd' / 'w' word (as the value)
-- A longer id can only be blocked if its first 4 characters are an 'h' key, its last 4 are a 't' key,
-- or one of its 4-character substrings is a 'p' key. Those lookups rule out almost every id cheaply;
-- only a hit needs the exact check in sqids.isBlocked.
-- (The spec also drops words with characters outside the alphabet. That only saves work: such a word
-- can never match an id, so it is left in.)
CREATE OR REPLACE FUNCTION sqids.blocklistPatterns(blocklist TEXT[]) RETURNS JSONB AS $$
DECLARE
  short_keys TEXT[];
  digit_words TEXT[];
  plain_words TEXT[];
  digit_keys TEXT[];
  plain_keys TEXT[];
  digit_max INT;
  plain_max INT;
  keys TEXT[];
  vals TEXT[];
  words TEXT := blocklist::TEXT;
BEGIN
  -- Lowercasing the array's text form is much faster than lower() per word, and quoting keeps words intact.
  -- COLLATE "C" lowercases ASCII only, whatever the database locale (in Turkish, lower('I') is not 'i').
  -- Alphabets are ASCII, so that is all an id can match. The one exception: JS lowercases the Kelvin sign
  -- (U+212A) to an ASCII k, so that is mapped first. (Only in UTF8 databases, where it can occur; chr()
  -- rather than a U& literal so the file also loads with standard_conforming_strings off.)
  IF getdatabaseencoding() = 'UTF8' THEN
    words := translate(words, chr(8490), 'k');
  END IF;
  SELECT array_agg('3' || w) FILTER (WHERE length(w) = 3),
         array_agg(w) FILTER (WHERE length(w) > 3 AND w ~ '[0-9]'),
         array_agg(w) FILTER (WHERE length(w) > 3 AND w !~ '[0-9]')
  INTO short_keys, digit_words, plain_words
  FROM unnest(lower(words COLLATE "C")::TEXT[]) w
  WHERE length(w) >= 3;

  IF short_keys IS NULL AND digit_words IS NULL AND plain_words IS NULL THEN
    RETURN NULL;
  END IF;

  SELECT array_agg('d' || w) || array_agg('h' || left(w, 4)) || array_agg('t' || right(w, 4)), max(length(w))
  INTO digit_keys, digit_max
  FROM unnest(digit_words) w;
  SELECT array_agg('w' || w) || array_agg('p' || left(w, 4)), max(length(w))
  INTO plain_keys, plain_max
  FROM unnest(plain_words) w;

  keys := ARRAY['D', 'W'] || short_keys || digit_keys || plain_keys;
  vals := array_fill(''::TEXT, ARRAY[cardinality(keys)]);
  vals[1] := coalesce(digit_max, 0)::TEXT;
  vals[2] := coalesce(plain_max, 0)::TEXT;
  -- jsonb_object(keys, values) builds the set much faster than jsonb_object_agg. Only 'D' and 'W' use the value.
  RETURN jsonb_object(keys, vals);
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- The default blocklist, compiled once at install time. plpgsql rather than SQL so the literal is parsed
-- once per session; an inlined SQL function would parse it every time a statement is planned.
-- (If you change sqids.defaultBlocklistWords(), rerun this file.)
DO $$
BEGIN
  EXECUTE format(
    'CREATE OR REPLACE FUNCTION sqids.defaultBlocklistPatterns() RETURNS JSONB AS %L LANGUAGE plpgsql IMMUTABLE',
    format('BEGIN RETURN %L::JSONB; END;', sqids.blocklistPatterns(sqids.defaultBlocklistWords())));
END;
$$;

-- Exact blocklist check against a compiled blocklist, with the spec's rules.
CREATE OR REPLACE FUNCTION sqids.isBlocked(id TEXT, b JSONB) RETURNS BOOLEAN AS $$
DECLARE
  lid TEXT := lower(id COLLATE "C");
  n INT := length(id);
  max_length INT;
BEGIN
  IF b IS NULL OR id IS NULL THEN
    RETURN FALSE;
  END IF;

  IF n <= 3 THEN
    RETURN b ? ('3' || lid);
  END IF;

  -- Words with digits: the id starts or ends with one.
  IF b ? ('h' || left(lid, 4)) THEN
    max_length := least((b ->> 'D')::INT, n);
    FOR k IN 4 .. max_length LOOP
      IF b ? ('d' || left(lid, k)) THEN
        RETURN TRUE;
      END IF;
    END LOOP;
  END IF;
  IF b ? ('t' || right(lid, 4)) THEN
    max_length := least((b ->> 'D')::INT, n);
    FOR k IN 4 .. max_length LOOP
      IF b ? ('d' || right(lid, k)) THEN
        RETURN TRUE;
      END IF;
    END LOOP;
  END IF;

  -- Words without digits: the id contains one.
  FOR s IN 1 .. n - 3 LOOP
    IF b ? ('p' || substr(lid, s, 4)) THEN
      max_length := least((b ->> 'W')::INT, n - s + 1);
      FOR k IN 4 .. max_length LOOP
        IF b ? ('w' || substr(lid, s, k)) THEN
          RETURN TRUE;
        END IF;
      END LOOP;
    END IF;
  END LOOP;

  RETURN FALSE;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

CREATE OR REPLACE FUNCTION sqids.isBlockedId(id TEXT, blocklist TEXT[]) RETURNS BOOLEAN AS $$
  SELECT sqids.isBlocked(id, sqids.blocklistPatterns(blocklist))
$$ LANGUAGE sql IMMUTABLE;

-- SECURITY DEFINER, so callers need no privileges on sqids.blocklist or sqids.blocklist_compiled
-- (v0.3's encode needed SELECT on sqids.blocklist). The blocklist is readable through it.
CREATE OR REPLACE FUNCTION sqids.tableBlocklistPatterns() RETURNS JSONB AS $$
DECLARE
  result JSONB;
BEGIN
  -- '{}' || detoasts the list once here; a toasted value would be fetched again on every lookup.
  result := (SELECT '{}'::JSONB || patterns FROM sqids.blocklist_compiled);
  RETURN result;
END;
$$ LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp;

CREATE OR REPLACE FUNCTION sqids.isBlockedId(id TEXT) RETURNS BOOLEAN AS $$
  SELECT sqids.isBlocked(id, sqids.tableBlocklistPatterns())
$$ LANGUAGE sql STABLE;

-- Serializes blocklist edits before any rows change, so two transactions editing the blocklist with plain
-- INSERT / UPDATE / DELETE / TRUNCATE do not deadlock on the compiled table. (One that row-locks a
-- blocklist row with SELECT ... FOR UPDATE before editing still can.) Held until commit.
CREATE OR REPLACE FUNCTION sqids.lockBlocklistTable() RETURNS TRIGGER AS $$
BEGIN
  LOCK TABLE sqids.blocklist_compiled IN EXCLUSIVE MODE;
  RETURN NULL;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp;

-- Recompiles the whole list after every statement that changes sqids.blocklist, so load a big list in
-- one statement, not row by row. Under READ COMMITTED it sees edits that committed while it waited for
-- the lock; under REPEATABLE READ a concurrent edit raises a serialization error.
CREATE OR REPLACE FUNCTION sqids.compileBlocklistTable() RETURNS TRIGGER AS $$
BEGIN
  LOCK TABLE sqids.blocklist_compiled IN EXCLUSIVE MODE;
  INSERT INTO sqids.blocklist_compiled (id, patterns)
  VALUES (TRUE, sqids.blocklistPatterns(ARRAY(SELECT str FROM sqids.blocklist)))
  ON CONFLICT (id) DO UPDATE SET patterns = EXCLUDED.patterns;
  RETURN NULL;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp;

-- Only the triggers should run these (EXECUTE is not checked when a trigger fires).
REVOKE EXECUTE ON FUNCTION sqids.lockBlocklistTable() FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION sqids.compileBlocklistTable() FROM PUBLIC;

CREATE TRIGGER lock_blocklist
  BEFORE INSERT OR UPDATE OR DELETE OR TRUNCATE ON sqids.blocklist
  FOR EACH STATEMENT EXECUTE PROCEDURE sqids.lockBlocklistTable();
CREATE TRIGGER compile_blocklist
  AFTER INSERT OR UPDATE OR DELETE OR TRUNCATE ON sqids.blocklist
  FOR EACH STATEMENT EXECUTE PROCEDURE sqids.compileBlocklistTable();
-- Also fire with session_replication_role = replica, so a logical replication subscriber recompiles
-- after its initial sync and after a replicated TRUNCATE. Replicated INSERT / UPDATE / DELETE do not
-- fire statement triggers, so recompile on the subscriber after those with:
--   UPDATE sqids.blocklist SET str = str WHERE FALSE;
-- Do not replicate sqids.blocklist_compiled itself.
ALTER TABLE sqids.blocklist ENABLE ALWAYS TRIGGER lock_blocklist;
ALTER TABLE sqids.blocklist ENABLE ALWAYS TRIGGER compile_blocklist;

CREATE OR REPLACE FUNCTION sqids.toId(num BIGINT, alphabet TEXT) RETURNS TEXT AS $$
DECLARE
  n INT := length(alphabet);
  id TEXT := '';
BEGIN
  LOOP
    id := substr(alphabet, (num % n)::INT + 1, 1) || id;
    num := num / n;
    EXIT WHEN num = 0;
  END LOOP;
  RETURN id;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

CREATE OR REPLACE FUNCTION sqids.toNumber(id TEXT, alphabet TEXT) RETURNS BIGINT AS $$
DECLARE
  n INT := length(alphabet);
  result BIGINT := 0;
BEGIN
  FOR i IN 1 .. length(id) LOOP
    result := result * n + (nullif(strpos(alphabet, substr(id, i, 1)), 0) - 1);
  END LOOP;
  RETURN result;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- Validates and shuffles the alphabet. No blocklist, no precomputed shuffles.
CREATE OR REPLACE FUNCTION sqids.prepareAlphabet(alphabet TEXT, minLength INT) RETURNS sqids.prepared AS $$
DECLARE
  result sqids.prepared;
BEGIN
  PERFORM sqids.checkAlphabet(alphabet);
  result.alphabet := sqids.shuffle(alphabet);
  result.min_length := minLength;
  result.shuffle_depth := 0;
  RETURN result;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- Prepares an alphabet, minimum length and blocklist for sqids.encode(numbers, prepared) and
-- sqids.decode(id, prepared). This is the slow part of Sqids, so do it once: with constant arguments,
-- Postgres evaluates the call once when it plans the statement (in a plpgsql function, once per session).
-- A NULL blocklist means no blocklist.
CREATE OR REPLACE FUNCTION sqids.prepare(
  alphabet TEXT DEFAULT 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789',
  minLength INT DEFAULT 0,
  blocklist TEXT[] DEFAULT sqids.defaultBlocklistWords()
) RETURNS sqids.prepared AS $$
DECLARE
  result sqids.prepared := sqids.prepareAlphabet(alphabet, minLength);
  n INT := length(alphabet);
  shuffles TEXT[] := '{}';
  a TEXT;
BEGIN
  IF alphabet IS NULL THEN
    RETURN result;  -- encode and decode return NULL
  END IF;
  IF blocklist = sqids.defaultBlocklistWords() THEN
    result.blocklist := sqids.defaultBlocklistPatterns();
  ELSE
    result.blocklist := sqids.blocklistPatterns(blocklist);
  END IF;

  -- Each id uses the alphabet for its offset, then shuffles it once per extra number and once per
  -- padding step. Precompute enough for three numbers at minLength (up to the spec's limit of 255);
  -- beyond that encode shuffles live.
  result.shuffle_depth := 2 + ceil(least(greatest(coalesce(minLength, 0), 0), 255)::NUMERIC / n)::INT;
  FOR o IN 0 .. n - 1 LOOP
    a := reverse(substr(result.alphabet, o + 1) || left(result.alphabet, o));
    FOR s IN 1 .. result.shuffle_depth LOOP
      a := sqids.shuffle(a);
      shuffles := array_append(shuffles, a);
    END LOOP;
  END LOOP;
  result.shuffles := shuffles;

  RETURN result;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- Internal: the encoder. cfg.alphabet must already be validated and shuffled; blocklist holds patterns
-- from sqids.blocklistPatterns(). Use sqids.encode / sqids.encodeImmutable instead.
CREATE OR REPLACE FUNCTION sqids.encodeCore(numbers BIGINT[], cfg sqids.prepared, blocklist JSONB, increment INT) RETURNS TEXT AS $$
DECLARE
  alphabet TEXT := cfg.alphabet;
  min_length INT := cfg.min_length;
  depth INT := coalesce(cfg.shuffle_depth, 0);
  n INT := length(alphabet);
  cnt INT := array_length(numbers, 1);
  a BIGINT;
  first_offset INT;
  offset_var INT;
  alph TEXT;
  shuffled INT;
  id TEXT;
  lower_id TEXT;
  maybe_blocked BOOLEAN;
  valid BOOLEAN;
  id_length INT;
  part TEXT;
  num BIGINT;
BEGIN
  IF cfg.shuffle_depth IS NULL AND alphabet IS NOT NULL THEN
    -- e.g. SELECT sqids.prepare() INTO var, which puts the whole value in the first field.
    RAISE EXCEPTION 'Sqids: invalid sqids.prepared value; assign it with := or SELECT * INTO';
  END IF;

  IF increment > n THEN
    RAISE EXCEPTION 'Reached max attempts to re-generate the ID';
  END IF;

  IF cnt IS NULL THEN
    RETURN '';
  END IF;

  IF n IS NULL THEN
    RETURN NULL;
  END IF;

  -- Same check as v0.3 (elements 1..cnt), with a fast path for ordinary arrays.
  IF array_ndims(numbers) <> 1 OR array_lower(numbers, 1) <> 1 THEN
    valid := FALSE;
  ELSE
    valid := array_position(numbers, NULL) IS NULL AND NOT 0 > ANY(numbers);
  END IF;
  IF NOT valid THEN
    FOR i IN 1 .. cnt LOOP
      IF numbers[i] IS NULL OR numbers[i] < 0 THEN
        RAISE EXCEPTION 'Sqids: numbers must be non-negative integers, received %', numbers[i];
      END IF;
    END LOOP;
  END IF;

  a := cnt;
  FOR i IN 1 .. cnt LOOP
    a := a + ascii(substr(alphabet, (numbers[i] % n)::INT + 1, 1)) + i - 1;
  END LOOP;
  first_offset := a % n;

  LOOP
    offset_var := (first_offset + increment) % n;
    -- Rotate the alphabet to the offset; its first character is the prefix. Then reverse it.
    alph := reverse(substr(alphabet, offset_var + 1) || left(alphabet, offset_var));
    shuffled := 0;
    id := right(alph, 1);

    FOR i IN 1 .. cnt LOOP
      num := numbers[i];
      part := '';
      LOOP
        part := substr(alph, (num % (n - 1))::INT + 2, 1) || part;
        num := num / (n - 1);
        EXIT WHEN num = 0;
      END LOOP;
      id := id || part;

      IF i < cnt THEN
        id := id || left(alph, 1);
        shuffled := shuffled + 1;
        IF shuffled <= depth THEN
          alph := cfg.shuffles[offset_var * depth + shuffled];
        ELSE
          alph := sqids.shuffle(alph);
        END IF;
      END IF;
    END LOOP;

    id_length := length(id);
    IF min_length > id_length THEN
      id := id || left(alph, 1);
      id_length := id_length + 1;
      WHILE min_length > id_length LOOP
        shuffled := shuffled + 1;
        IF shuffled <= depth THEN
          alph := cfg.shuffles[offset_var * depth + shuffled];
        ELSE
          alph := sqids.shuffle(alph);
        END IF;
        id := id || left(alph, least(min_length - id_length, n));
        id_length := id_length + least(min_length - id_length, n);
      END LOOP;
    END IF;

    -- Cheap pre-filter (see sqids.blocklistPatterns); the exact check only runs on a hit.
    IF blocklist IS NULL THEN
      maybe_blocked := FALSE;
    ELSE
      lower_id := lower(id COLLATE "C");
      IF id_length <= 3 THEN
        maybe_blocked := blocklist ? ('3' || lower_id);
      ELSE
        maybe_blocked := blocklist ? ('h' || left(lower_id, 4)) OR blocklist ? ('t' || right(lower_id, 4));
        IF NOT maybe_blocked THEN
          FOR s IN 1 .. id_length - 3 LOOP
            IF blocklist ? ('p' || substr(lower_id, s, 4)) THEN
              maybe_blocked := TRUE;
              EXIT;
            END IF;
          END LOOP;
        END IF;
      END IF;
    END IF;
    EXIT WHEN NOT maybe_blocked OR NOT sqids.isBlocked(id, blocklist);

    increment := increment + 1;
    IF increment > n THEN
      RAISE EXCEPTION 'Reached max attempts to re-generate the ID';
    END IF;
  END LOOP;

  RETURN id;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- Internal: the decoder. cfg.alphabet must already be validated and shuffled.
CREATE OR REPLACE FUNCTION sqids.decodeCore(id TEXT, cfg sqids.prepared) RETURNS BIGINT[] AS $$
DECLARE
  alphabet TEXT := cfg.alphabet;
  depth INT := coalesce(cfg.shuffle_depth, 0);
  n INT := length(alphabet);
  ret BIGINT[];
  offset_var INT;
  alph TEXT;
  shuffled INT := 0;
  sliced_id TEXT;
  chunk TEXT;
  pos INT;
  num BIGINT;
BEGIN
  IF id = '' THEN
    RETURN array[]::BIGINT[];
  END IF;

  IF n IS NULL THEN
    RETURN NULL;
  END IF;

  IF cfg.shuffle_depth IS NULL THEN
    RAISE EXCEPTION 'Sqids: invalid sqids.prepared value; assign it with := or SELECT * INTO';
  END IF;

  -- Any character outside the alphabet means no numbers.
  IF ltrim(id, alphabet) <> '' THEN
    RETURN array[]::BIGINT[];
  END IF;

  offset_var := strpos(alphabet, left(id, 1)) - 1;
  alph := reverse(substr(alphabet, offset_var + 1) || left(alphabet, offset_var));
  sliced_id := substr(id, 2);

  WHILE length(sliced_id) > 0 LOOP
    pos := strpos(sliced_id, left(alph, 1));
    IF pos = 1 THEN
      RETURN ret;
    END IF;
    chunk := CASE WHEN pos = 0 THEN sliced_id ELSE left(sliced_id, pos - 1) END;

    num := 0;
    FOR i IN 1 .. length(chunk) LOOP
      num := num * (n - 1) + (strpos(alph, substr(chunk, i, 1)) - 2);
    END LOOP;
    ret := array_append(ret, num);

    IF pos = 0 THEN
      EXIT;
    END IF;
    shuffled := shuffled + 1;
    IF shuffled <= depth THEN
      alph := cfg.shuffles[offset_var * depth + shuffled];
    ELSE
      alph := sqids.shuffle(alph);
    END IF;
    sliced_id := substr(sliced_id, pos + 1);
  END LOOP;

  RETURN ret;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- Fast path: encode / decode with an alphabet, minLength and blocklist prepared by sqids.prepare().
CREATE OR REPLACE FUNCTION sqids.encode(numbers BIGINT[], prepared sqids.prepared) RETURNS TEXT AS $$
  -- The blocklist goes separately and cfg leaves it out: plpgsql copies a composite argument on every
  -- call, which is slow for a big list, but not a jsonb one.
  SELECT sqids.encodeCore(numbers,
    ROW((prepared).alphabet, (prepared).min_length, NULL, (prepared).shuffles, (prepared).shuffle_depth)::sqids.prepared,
    (prepared).blocklist, 0)
$$ LANGUAGE sql IMMUTABLE;

CREATE OR REPLACE FUNCTION sqids.decode(id TEXT, prepared sqids.prepared) RETURNS BIGINT[] AS $$
  SELECT sqids.decodeCore(id,
    ROW((prepared).alphabet, (prepared).min_length, NULL, (prepared).shuffles, (prepared).shuffle_depth)::sqids.prepared)
$$ LANGUAGE sql IMMUTABLE;

-- Internal: alphabet must already be shuffled (as encode / encodeImmutable do).
-- Prefer those wrappers; do not call this from generated columns.
CREATE OR REPLACE FUNCTION sqids.encodeNumbers(numbers BIGINT[], alphabet TEXT, minLength INT, increment INT, blocklist TEXT[]) RETURNS TEXT AS $$
  SELECT sqids.encodeCore(numbers, ROW(alphabet, minLength, NULL, NULL, 0)::sqids.prepared, sqids.blocklistPatterns(blocklist), increment)
$$ LANGUAGE sql IMMUTABLE;

CREATE OR REPLACE FUNCTION sqids.encodeNumbers(numbers BIGINT[], alphabet TEXT, minLength INT, increment INT DEFAULT 0) RETURNS TEXT AS $$
  SELECT sqids.encodeCore(numbers, ROW(alphabet, minLength, NULL, NULL, 0)::sqids.prepared, sqids.tableBlocklistPatterns(), increment)
$$ LANGUAGE sql STABLE;

CREATE OR REPLACE FUNCTION sqids.decode(id TEXT, alphabet TEXT DEFAULT 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789') RETURNS BIGINT[] AS $$
BEGIN
  IF id = '' THEN
    RETURN array[]::BIGINT[];
  END IF;
  RETURN sqids.decodeCore(id, sqids.prepareAlphabet(alphabet, 0));
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- The wrappers below are plain SQL so Postgres can inline them: with a constant alphabet and minLength,
-- the alphabet is validated and shuffled once per statement instead of once per id.

CREATE OR REPLACE FUNCTION sqids.encode(numbers BIGINT[], alphabet TEXT DEFAULT 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789', minLength INT DEFAULT 0) RETURNS TEXT AS $$
  SELECT sqids.encodeCore(numbers, sqids.prepareAlphabet(alphabet, minLength), sqids.tableBlocklistPatterns(), 0)
$$ LANGUAGE sql STABLE;

CREATE OR REPLACE FUNCTION sqids.encode(numbers BIGINT[], minLength INT) RETURNS TEXT AS $$
  SELECT sqids.encode(numbers, 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789', minLength)
$$ LANGUAGE sql STABLE;

CREATE OR REPLACE FUNCTION sqids.encodeImmutable(numbers BIGINT[], alphabet TEXT, minLength INT, blocklist TEXT[]) RETURNS TEXT AS $$
  SELECT sqids.encodeCore(numbers, sqids.prepareAlphabet(alphabet, minLength), sqids.blocklistPatterns(blocklist), 0)
$$ LANGUAGE sql IMMUTABLE;

CREATE OR REPLACE FUNCTION sqids.encodeImmutable(numbers BIGINT[], alphabet TEXT DEFAULT 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789', minLength INT DEFAULT 0) RETURNS TEXT AS $$
  SELECT sqids.encodeCore(numbers, sqids.prepareAlphabet(alphabet, minLength), sqids.defaultBlocklistPatterns(), 0)
$$ LANGUAGE sql IMMUTABLE;

CREATE OR REPLACE FUNCTION sqids.encodeImmutable(numbers BIGINT[], minLength INT) RETURNS TEXT AS $$
  SELECT sqids.encodeImmutable(numbers, 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789', minLength)
$$ LANGUAGE sql IMMUTABLE;

CREATE OR REPLACE FUNCTION sqids.defaultBlocklist() RETURNS VOID AS $$
BEGIN
  DELETE FROM sqids.blocklist;
  INSERT INTO sqids.blocklist (str)
  SELECT unnest(sqids.defaultBlocklistWords());
END;
$$ LANGUAGE plpgsql;

SELECT sqids.defaultBlocklist();
