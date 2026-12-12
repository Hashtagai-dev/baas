# Questionnaire: ask before building

**How to use it:**
- Ask in **one message**, in the person's language. The questions are written for people who
  have never programmed.
- Skip what the request already answers.
- ★ marks the default.
- Record the answers in `specs/000-foundation/spec.md`.

---

**1. Who will use the platform?**
- a) ★ Our own teams (an internal backend for our apps)
- b) Other developers (a hosted product we sell)
- c) Developers who install it on their servers (open source, self-hosted)

→ b: multi-tenancy, billing, abuse controls. c: a single-binary or compose setup
(PocketBase-style simplicity matters).

**2. Which database engine?**
- a) ★ PostgreSQL (full SQL, RLS)
- b) SQLite (one file, simplest to host — PocketBase-style)

**3. Which building blocks are needed first?** (several)
- a) ★ Database + API
- b) ★ User accounts and login
- c) File storage
- d) Realtime updates
- e) Server functions

**4. Which logins should apps offer?** (email + password, magic link, Google, Apple,
GitHub, phone SMS…)

**5. Which client platforms need SDKs?** (web, Flutter, iOS, Android, React Native)

**6. How many projects and how much data, roughly?** (for example 50 projects, 10 GB each)

→ The hosting model: one Postgres per project vs shared clusters (`infra/README.md`).
