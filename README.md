# Family planner

A shared family calendar for Kate, Mike, Nancy and Esther. It's a single web page
(`index.html`) that stores events in a free Supabase database. Anyone with the link
and the family password can view and edit it. Nobody needs an account.

## One-time setup (about 15 minutes)

### 1. Create the database (Supabase)

1. Sign up at https://supabase.com (free plan) and click **New project**.
   Choose a name ("family-planner"), a database password (save it in your password
   manager; it's *not* the family password), and the region nearest you (London).
2. When the project is ready, open **SQL Editor → New query**.
3. Paste in everything from [`supabase/setup.sql`](supabase/setup.sql).
   Near the bottom, replace `CHANGE-ME` with your family password, for example four
   random words like `teapot-bramble-rocket-puddle`. Click **Run**. You should see
   "Success. No rows returned".
4. Open **Project Settings → API** (or the **Connect** button) and copy:
   - the **Project URL**
   - the **anon / publishable** key (*not* the service_role / secret key)
5. Paste both into [`config.js`](config.js).

Don't save the family password in `setup.sql` in this folder, since the folder may
end up on GitHub. Type it into the Supabase editor only.

### 2. Put the website online (GitHub Pages)

1. Create a GitHub account if you don't have one, then click **New repository**.
   Name it `family-planner`. It needs to be **Public** for free GitHub Pages hosting.
   That's fine: the code holds no secrets, and the events live in the database
   behind the password.
2. Push this folder to it (GitHub shows the commands after you create the repo).
3. In the repo, go to **Settings → Pages**, set **Source: Deploy from a branch**,
   **Branch: main / (root)**, then click **Save**.
4. After a minute your planner is at `https://<your-github-name>.github.io/family-planner/`.

**No-git alternative:** go to https://app.netlify.com/drop and drag this folder onto
the page. You get a link straight away. Make a free account to keep it.

### 3. Add it to your phones

Open the link, enter the family password once, then:
- **iPhone (Safari):** Share → *Add to Home Screen*
- **Android (Chrome):** ⋮ menu → *Add to Home screen*

## Day-to-day

- Changes show up on other phones within 30 seconds, and straight away when you
  reopen the app.
- **Change the family password:** in Supabase's SQL Editor, run the `do $$ … $$;`
  block at the bottom of `setup.sql` with a new password. Every device will ask for it again.
- **Lost phone:** change the password as above.
- **Free-plan note:** Supabase pauses free projects after about a week with no use.
  If the planner says it can't connect, log in to Supabase and click **Restore project**.
  A family using it every few days won't hit this.

## Files

| File | What it is |
|---|---|
| `index.html` | The whole app: calendar, forms, styles and code |
| `config.js` | Your Supabase URL and public key |
| `supabase/setup.sql` | Creates the database tables and the password-checking functions |
