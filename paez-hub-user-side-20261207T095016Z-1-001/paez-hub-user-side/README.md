# PAEZ Hub in VS Code

## Run the preview

1. Extract the ZIP and open the folder containing dev.cjs in VS Code.
2. Open Terminal > New Terminal. Use Node.js 22 or newer.
3. Run node dev.cjs and open the printed URL, normally http://127.0.0.1:3000.
4. Leave the terminal running while you edit. Press Ctrl+C when you're done.

The project bundles React, Babel, and Tailwind. You can start the preview without npm install or Vite.

## Connect PHP and MySQL

Run migration `040_portal_features.sql` once against the database that serves the portal. It applies after migration 039 and preserves existing enrollments as approved. A fresh install can use the root `PAEZ-database-setup.sql` through migration 032, followed by migrations 033 through 040 in order. Those earlier scripts name the `paez_hub` schema explicitly.

Set `PAEZ_DB_PASSWORD` for PHP. The connection defaults to `paez_app` on `127.0.0.1:3306` using `paez_hub_mysql`. Set `PAEZ_DB_HOST`, `PAEZ_DB_PORT`, `PAEZ_DB_NAME`, and `PAEZ_DB_USER` to target a different MySQL instance. For a cloud instance using TLS, set `PAEZ_DB_SSL_CA` to the trusted CA file. The Node preview proxies the existing and new `/api` routes to PHP on port 8000. If deploying behind a different server, use the same route mappings in `dev.cjs`.

The shared sign-in form uses the existing database roles. `Admin` opens the Teacher workspace and `Superadmin` opens the Admin workspace. New join-code requests require teacher approval before students can access the class.

The header shows connectivity and pending changes. Open it and choose **Sync now** to retry manually. Class join requests, module posts, essay files, assessment answers, and submission requests use browser storage until the hub acknowledges them. Signing in again on the same device resumes delivery. Starting an assessment or restoring a signed-in session requires the hub. Answers that reach the hub after the deadline can go through teacher recovery, and delayed files are marked for review.

Assessment reference and answer files can be up to 2 MB each. Configure PHP `upload_max_filesize` to at least `2M` and `post_max_size` to at least `8M`. The draft editor can save up to 7 MB of new references per request. Teachers enter essay scores from **Submitted answers**. The result follows the configured release schedule once grading is complete.

## Edit the project

| File | What to edit |
| --- | --- |
| tailwind.css | Tailwind utilities grouped with @apply, fonts, gradients, layout, and visual states |
| src/screens/264-16.jsx | Login layout and text |
| src/screens/264-257.jsx | Student dashboard layout and text |
| src/screens/ | Other React screen and dialog layouts |
| src/portal.jsx | Button behavior, forms, and shared UI |
| src/design-data.js | Prototype click destinations |
| src/frames.json | List of screens and their Figma IDs |
| assets/ | Local images and fonts |

To change a design detail, find the element in its .jsx file, copy its className, then search for the matching selector in tailwind.css. For example, the login header is .screen-264-16-header. Save your change and the preview reloads. The portal restores an active session after reload when the hub is reachable.

dev.cjs compiles both JSX and Tailwind when the preview starts or the source changes. tailwind-compiler.cjs connects that server to the bundled Tailwind compiler. The server sends compiled CSS to the browser through the stylesheet link in index.html. Edit the source tailwind.css in VS Code.

Staff can redeem an invitation from the shared sign-in page. PAEZ Hub can be installed from supported browsers on localhost or HTTPS. After the first online load, the app interface can open offline.
