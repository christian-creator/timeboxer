# Timebox Planner: self-hosted setup

Three files:

- `index.html`: the whole site (login page and planner)
- `setup.sql`: creates the database table
- `README.md`: this file

Allow about 15 minutes. You need a free Supabase account (database and login) and a free GitHub account (hosting). Menu names below are from memory of the Supabase and GitHub dashboards and may differ slightly.

## 1. Create the database (Supabase)

1. Go to https://supabase.com, sign up, and create a new project. Pick a region in Europe. Save the database password somewhere; the planner itself does not need it.
2. Open **SQL Editor**, paste the full contents of `setup.sql`, and click **Run**.
3. Open **Project Settings > API Keys** (or the **Connect** button). Copy two values:
   - the **Project URL**, like `https://abcdefgh.supabase.co`
   - the **publishable key**, starting with `sb_publishable_`

   Never use the secret key (`sb_secret_...`) in this file.

## 2. Put the two values into index.html

Open `index.html` in a text editor. Near the top you will find:

```js
window.TIMEBOX_CONFIG = {
  url: "PASTE_PROJECT_URL_HERE",
  key: "PASTE_PUBLISHABLE_KEY_HERE"
};
```

Replace both placeholders and save. The publishable key is designed to be public. Your data is protected by the login and by the access rule in `setup.sql`.

## 3. Host the page (GitHub Pages)

1. Create a new repository on GitHub, for example `timebox`. On a free GitHub account the repository must be public for Pages to work. That is fine: the file contains no secrets and no data.
2. Upload `index.html` to the repository.
3. Go to **Settings > Pages**, choose **Deploy from a branch**, branch `main`, folder `/ (root)`, and save.
4. After a minute your site is live at `https://YOUR-USERNAME.github.io/timebox/`.

Any other static host (Netlify, Cloudflare Pages, a university web server) works the same way: upload `index.html`.

## 4. Switch off email confirmation (needed for username login)

The planner signs you in with a **username and password**, no email. Supabase itself always needs an email-shaped login, so the page quietly turns your username into `username@timeboxer.local` behind the scenes. No email is ever sent, so Supabase must not wait for one:

In Supabase, open **Authentication > Sign In / Providers > Email** and turn **Confirm email** off. Save.

## 5. Create your account

1. Open your site and click **Create an account**. Choose a username (3 to 30 letters, numbers, dots, dashes or underscores) and a password (at least 6 characters). You are signed in straight away.
2. On every other PC, open the same address and sign in with the same username and password. You stay signed in on each browser until you sign out.

Recommended once your account exists: in **Authentication > Sign In / Providers**, turn off **Allow new users to sign up**, so nobody else can create accounts on your project. Other accounts could never see your data anyway.

**Forgotten password.** With no email there is no reset link. You can set a new one in the Supabase **SQL Editor** (replace the username and the password):

```sql
update auth.users
set encrypted_password = crypt('your-new-password', gen_salt('bf'))
where email = 'yourusername@timeboxer.local';
```

Do not delete the user to start over: deleting a user also deletes that user's planner data.

## Good to know

- **Free-plan pausing.** Supabase pauses free projects after about a week without database activity and emails you first. Using the planner a few times a week keeps it active. A paused project can be restored from the Supabase dashboard.
- **Backups.** Use the **Download .json** button in the top bar to save everything as one file. **Account > Restore from backup** loads it again.
- **Two PCs at once.** The last save wins per day page and for the project list. Reload the page when you switch PC.
- **Status indicator.** "Saved" means the data reached the database. "Not synced, kept on this device" means it did not; check your connection and whether the Supabase project is paused.
