# e2e/

Playwright against a seeded stack.

**Journeys:**
- create a project → get URL + anon key → create table "todos" in the studio → RLS on with policy "own rows";
- app signs up a user → inserts a todo with the SDK → another user cannot read it;
- subscribe to todos changes → insert from another tab → event arrives (only for own rows);
- upload an avatar to bucket "avatars" with policy "users write their own folder";
- deploy a function that sends a welcome email on signup.
