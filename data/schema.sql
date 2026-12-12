-- baas: reference schema of ONE project database: roles, auth helpers, RLS defaults, storage, an example table.
-- (Run as a superuser when provisioning a project.)
CREATE EXTENSION IF NOT EXISTS citext;

DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN CREATE ROLE anon NOLOGIN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN CREATE ROLE authenticated NOLOGIN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'service_role') THEN CREATE ROLE service_role NOLOGIN BYPASSRLS; END IF;
END $$;

CREATE SCHEMA IF NOT EXISTS auth;
CREATE SCHEMA IF NOT EXISTS storage;

-- Claims are set per request by the API:  SET LOCAL ROLE authenticated; SELECT set_config('request.jwt.claims', '{...}', true);
CREATE OR REPLACE FUNCTION auth.jwt() RETURNS jsonb LANGUAGE sql STABLE AS $$
  SELECT coalesce(nullif(current_setting('request.jwt.claims', true), ''), '{}')::jsonb;
$$;
CREATE OR REPLACE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS $$
  SELECT nullif(auth.jwt()->>'sub', '')::uuid;
$$;
CREATE OR REPLACE FUNCTION auth.role() RETURNS text LANGUAGE sql STABLE AS $$
  SELECT coalesce(auth.jwt()->>'role', 'anon');
$$;

CREATE TABLE auth.users (
  id                   uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email                citext UNIQUE,
  phone                text UNIQUE,
  encrypted_password   text,
  email_confirmed_at   timestamptz,
  raw_app_meta_data    jsonb NOT NULL DEFAULT '{}',   -- written only by the server (roles, provider)
  raw_user_meta_data   jsonb NOT NULL DEFAULT '{}',   -- the user may edit
  is_anonymous         boolean NOT NULL DEFAULT false,
  banned_until         timestamptz,
  created_at           timestamptz NOT NULL DEFAULT now(),
  CHECK (is_anonymous OR email IS NOT NULL OR phone IS NOT NULL)
);

CREATE TABLE auth.sessions (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  aal         text NOT NULL DEFAULT 'aal1' CHECK (aal IN ('aal1','aal2')),
  user_agent  text,
  created_at  timestamptz NOT NULL DEFAULT now(),
  not_after   timestamptz
);

CREATE TABLE auth.refresh_tokens (
  id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  token_hash  char(64) NOT NULL UNIQUE,
  session_id  uuid NOT NULL REFERENCES auth.sessions(id) ON DELETE CASCADE,
  parent_id   bigint REFERENCES auth.refresh_tokens(id) ON DELETE SET NULL,
  revoked     boolean NOT NULL DEFAULT false,
  created_at  timestamptz NOT NULL DEFAULT now()
);

-- The auth schema is never exposed to API roles.
REVOKE ALL ON SCHEMA auth FROM PUBLIC;
GRANT USAGE ON SCHEMA auth TO anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION auth.uid(), auth.role(), auth.jwt() TO anon, authenticated, service_role;

GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT USAGE, SELECT ON SEQUENCES TO anon, authenticated, service_role;

-- Every new table in public gets RLS turned on: no policy = no access through the API.
CREATE OR REPLACE FUNCTION public.enable_rls_on_new_tables() RETURNS event_trigger LANGUAGE plpgsql AS $$
DECLARE obj record;
BEGIN
  FOR obj IN SELECT * FROM pg_event_trigger_ddl_commands() WHERE command_tag = 'CREATE TABLE' AND schema_name = 'public' LOOP
    EXECUTE format('ALTER TABLE %s ENABLE ROW LEVEL SECURITY', obj.object_identity);
  END LOOP;
END $$;
DROP EVENT TRIGGER IF EXISTS enable_rls_on_create;
CREATE EVENT TRIGGER enable_rls_on_create ON ddl_command_end WHEN TAG IN ('CREATE TABLE')
  EXECUTE FUNCTION public.enable_rls_on_new_tables();

-- Storage: files are rows; access is decided by policies on storage.objects.
CREATE TABLE storage.buckets (
  id                  text PRIMARY KEY CHECK (id ~ '^[a-z0-9][a-z0-9_-]{1,62}$'),
  public              boolean NOT NULL DEFAULT false,
  file_size_limit     bigint,
  allowed_mime_types  text[]
);

CREATE TABLE storage.objects (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  bucket_id   text NOT NULL REFERENCES storage.buckets(id) ON DELETE RESTRICT,
  name        text NOT NULL CHECK (name !~ '(^|/)\.\.(/|$)' AND name !~ '^/'),
  owner       uuid DEFAULT auth.uid(),
  metadata    jsonb NOT NULL DEFAULT '{}',
  created_at  timestamptz NOT NULL DEFAULT now(),
  UNIQUE (bucket_id, name)
);
ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY;
GRANT USAGE ON SCHEMA storage TO anon, authenticated, service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON storage.objects TO anon, authenticated, service_role;
GRANT SELECT ON storage.buckets TO anon, authenticated, service_role;

CREATE OR REPLACE FUNCTION storage.foldername(p_name text) RETURNS text[] LANGUAGE sql IMMUTABLE AS $$
  SELECT (string_to_array(p_name, '/'))[1:greatest(array_length(string_to_array(p_name, '/'), 1) - 1, 0)];
$$;
GRANT EXECUTE ON FUNCTION storage.foldername(text) TO anon, authenticated, service_role;

-- Example policies a developer would add: avatars/<user id>/file.png
INSERT INTO storage.buckets (id, public) VALUES ('avatars', true) ON CONFLICT DO NOTHING;
CREATE POLICY "Avatar images are public" ON storage.objects FOR SELECT USING (bucket_id = 'avatars');
CREATE POLICY "Users upload to their own folder" ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'avatars' AND (storage.foldername(name))[1] = (SELECT auth.uid())::text);

-- Example developer table (RLS enabled automatically by the event trigger above).
CREATE TABLE public.todos (
  id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  owner_id    uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  title       text NOT NULL CHECK (length(title) BETWEEN 1 AND 500),
  done        boolean NOT NULL DEFAULT false,
  created_at  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX todos_owner_idx ON public.todos (owner_id);
CREATE POLICY "Own todos: read" ON public.todos FOR SELECT TO authenticated USING (owner_id = (SELECT auth.uid()));
CREATE POLICY "Own todos: write" ON public.todos FOR ALL TO authenticated
  USING (owner_id = (SELECT auth.uid())) WITH CHECK (owner_id = (SELECT auth.uid()));
