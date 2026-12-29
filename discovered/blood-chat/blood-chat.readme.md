# Blood chat

A chat server for two people or a group, written in [Blood](https://github.com/anomalyco/blood), and its web app in JavaScript. There is also an Android app, which waits for an update. The server is one program with one SQLite file and needs no other services.

https://github.com/user-attachments/assets/e6178ff4-4944-4bc5-8fd5-f9fb30c9e4b2

- Accounts, one-to-one messages and saved history
- Groups of up to 50 people. A stranger can only invite you, not add you
- Answering a message or a part of it, editing and deleting. Deleting is for everyone, or only for your own view
- The password never leaves the browser or the phone. A recovery key or a link by email replaces a forgotten one
- With an email service, everyone confirms an email address before they can chat
- Logging in with Google, if you set it up
- Messages arrive once and in order, also after a lost connection or a crash of the server
- Online, shared only between people who have both written to each other. Writing and read, between them and within a group
- Several devices for one person

**Do not use it for sensitive conversations.** Blood is pre-alpha software and its cryptography has not been audited. Messages are not end-to-end encrypted: whoever runs the server can read them.

## Try it

You need Blood 0.0.23 and Clang 16 or later. Blood's own instructions are in its repository.

```sh
blood build
./blood_chat          # then open http://127.0.0.1:3000
```

## Settings

They are environment variables.

| Name | Default | |
|---|---|---|
| `PORT` | `3000` | The server listens on `127.0.0.1` only. `0` picks a free port |
| `DATABASE` | `chat.db` | The SQLite file. Created when missing, readable by its owner only |
| `WEB` | `web` | The folder with the page. Read once, at startup |
| `ORIGIN` | | The address people use, such as `https://chat.example.com`. Without it, only `http://127.0.0.1:PORT` and `http://localhost:PORT` work, and links shared elsewhere show no picture |
| `SMTP_PORT` | | The port on this machine that leads to an email service: see "Email". Without it, nobody needs an email address, which is meant for development |
| `SMTP_USER` | | The login at the email service. Without it, the server doesn't log in there |
| `SMTP_PASSWORD_FILE` | | A file with the password for it. Keep it readable by its owner only |
| `MAIL_FROM` | `SMTP_USER` | The address that emails come from |
| `GOOGLE_PORT` | | The port on this machine that leads to Google: see "Logging in with Google". Without it, the page doesn't offer that |
| `GOOGLE_ID` | | The client ID from Google |
| `GOOGLE_SECRET_FILE` | | A file with the client secret. Keep it readable by its owner only |
| `SIGNUPS` | `on` | `off` takes no new accounts. Everyone who has one goes on as before, and the page says that it isn't open to new people |
| `MAX_CONNECTIONS` | `10000` | Chat connections in all. Each needs a file descriptor, so `ulimit -n` has to be higher |
| `MAX_DATABASE_MB` | `10000` | When the database is this large, new messages are refused and the log says so. Everything else goes on. With the nightly backups below, the disk needs five times as much. `deploy/blood-chat.service` sets `2000`, for a disk of 25 GB |

## Putting it online

The server speaks plain HTTP to its own machine. A proxy in front of it does the TLS. `deploy/` has files for systemd and for two proxies, Caddy and nginx. The ones for systemd and Caddy have the address of our own server, `bloodchat.app`: put yours there instead. Try the machine first. This says whether its processor and system can run the program, and whether port 465 is open for email:

```sh
ssh root@ADDRESS sh -s < deploy/check-server.sh
```

This is the way with Caddy:

```sh
sudo install -D blood_chat /opt/blood-chat/blood_chat
sudo cp -r web /opt/blood-chat/
sudo cp deploy/blood-chat.service /etc/systemd/system/
sudo systemctl enable --now blood-chat
sudo cp deploy/Caddyfile /etc/caddy/Caddyfile && sudo systemctl reload caddy
```

- **Keep systemd's `Restart=always`, or something like it.** An error in the program stops all of it, by Blood's design. Clients reconnect by themselves and miss nothing.
- **The proxy has to add the client's address at the end of `X-Forwarded-For`.** Both files do this. The limits on logins and new accounts count by it. Without it, everyone shares one limit.
- **Logs** go to standard error, one line for each problem: `journalctl -u blood-chat`. Lines that start with `security:` tell of wrong passwords and recovery keys, limits that were reached, requests from other sites, new, changed and recovered accounts, used links, connected services, sessions ended from elsewhere, and deleted accounts. They hold usernames and addresses, never a password. More than 60 a minute are left out and counted. An ordinary login isn't logged.
- **Is it up?** `GET /healthz` answers `ok`.
- **To take no new accounts,** take the `#` away from `SIGNUPS=off` in the service file, then `sudo systemctl daemon-reload && sudo systemctl restart blood-chat`. Everyone who has an account goes on as before.

### Email

With an email service, everyone has to confirm an address before they can chat. They can log in with it and set a new password by a link. Accounts made before that are asked for an address the next time they are used. The server speaks plain SMTP, and only to its own machine. Another program makes the secure connection and checks the certificate, because Blood's TLS is unaudited. `deploy/stunnel.conf` does that with stunnel, for Gmail:

```sh
sudo apt install stunnel4
sudo cp deploy/stunnel.conf /etc/stunnel/blood-chat.conf
sudo systemctl enable --now stunnel@blood-chat
sudo install -d -m 700 /etc/blood-chat
sudo install -m 600 /dev/stdin /etc/blood-chat/smtp-password   # paste the password, then Ctrl+D
```

Then take the `#` away from the two lines for email in `blood-chat.service`, and restart. Gmail takes an app password here, never the ordinary one, and sends about 500 emails a day. Another service needs its name in `stunnel.conf`, and its own login.

Keep the port below 1024. While stunnel is down, any program on the machine could listen on a higher one, and would be given the password.

Emails wait in the database until they are sent, and are given up after a day. **While the email service is down, nobody new can start to chat.** Everyone else can. The log says when one has to wait, and why.

### Logging in with Google

1. At [console.cloud.google.com](https://console.cloud.google.com), make a project and set up its consent screen for "External" users. It can stay in testing: Google asks for no list of test users when a program only wants to know who someone is, as this one does.
2. Make an OAuth client of the type "Web application". Its redirect URI is your address with `/login/google/back` behind it, exactly: `https://chat.example.com/login/google/back`.
3. Save the client secret, and let Caddy lead to Google. For nginx, `deploy/nginx.conf` has that part at its end.

```sh
sudo install -m 600 /dev/stdin /etc/blood-chat/google-secret   # paste the client secret, then Ctrl+D
sudo cp deploy/google.Caddyfile /etc/caddy/
```

Then take the `#` away from the last line of the `Caddyfile` and from the two lines for Google in `blood-chat.service`, put your client ID there, and restart both.

The server only ever calls its own machine. Caddy or nginx makes the secure connection and refuses anything that can't prove to be Google.

- Someone new chooses a username and gets a recovery key, but needs no password. They can set one later with a link by email, and need it for the Android app, which has no Google login.
- An account that has the same address is never opened or connected by itself. Its owner logs in first and connects Google under "Your account".
- If Google can't be reached, every other way to log in still works. The log says why.

To try it on your own computer, use the redirect URI `http://127.0.0.1:3000/login/google/back`, open the page under `127.0.0.1` and not `localhost`, and run Caddy in Docker:

```sh
docker run --rm --network host -v "$PWD/deploy/google.Caddyfile:/etc/caddy/Caddyfile:ro" caddy:2
GOOGLE_PORT=83 GOOGLE_ID=... GOOGLE_SECRET_FILE=google-secret ./blood_chat   # in another terminal
```

**Backups.** Copying the file of a running server can give a broken copy. This gives a good one, without stopping anything:

```sh
sqlite3 /var/lib/blood-chat/chat.db ".backup 'chat-backup.db'"
```

`deploy/` has a timer that does this every night, checks the copy, and keeps the newest three in `/var/backups/blood-chat`:

```sh
sudo apt install sqlite3
sudo cp deploy/blood-chat-backup.* /etc/systemd/system/
sudo systemctl enable --now blood-chat-backup.timer
```

To go back to one, stop the server, put the copy in the place of `chat.db`, remove `chat.db-wal` and `chat.db-shm`, and start it again.

Those copies are on the same machine, and are lost with it. `deploy/` can also upload each one, encrypted, to a bucket at Cloudflare R2 or another service that speaks S3:

1. Make a bucket that isn't public. Add a lock rule that keeps everything for 30 days, so that nobody who breaks into the server can delete the backups, and a lifecycle rule that deletes after 31.
2. Make a token that can read and write objects in this bucket only.
3. On your own computer, make the key that opens the backups: `age-keygen -o backup-key.txt`. It prints the public key, which can only lock. Keep the file off the server and in more than one place. **Without it, nobody can open the backups.**
4. On the server, write `/etc/blood-chat/upload`, which only root may read (`chmod 600`):

```sh
BUCKET_URL=https://ACCOUNT_ID.r2.cloudflarestorage.com/BUCKET
ACCESS_KEY_ID=...
SECRET_ACCESS_KEY=...
RECIPIENT=age1...
```

5. Install the upload. It runs after each nightly copy, and tries again when it fails:

```sh
sudo apt install age
sudo install deploy/upload-backup.sh /usr/local/sbin/blood-chat-upload
sudo cp deploy/blood-chat-*.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl start blood-chat-backup.service
journalctl -u blood-chat-upload -n 5
```

6. To get an email when a copy or an upload fails, set up email as described above, install the warning, and write `/etc/blood-chat/warning`, again with `chmod 600`. An upload counts as failed after eight tries in two hours. When the whole machine is down, nothing is sent.

```sh
sudo install deploy/send-warning.sh /usr/local/sbin/blood-chat-warning
```

```sh
SMTP_PORT=465
SMTP_USER=chat@example.com
SMTP_PASSWORD_FILE=/etc/blood-chat/smtp-password
MAIL_FROM=chat@example.com
WARN=you@example.com
```

To open one, download it from the bucket and run `age -d -i backup-key.txt -o chat.db chat-….db.age`. Try it once before you rely on it. One upload can be 5 GB at most.

**When it is down.** A machine that is down can't say so. So it reports every five minutes to a service elsewhere, which sends you an email when the reports stop, or when one says that the page doesn't answer, or that the database or the disk is 80 % full. This is for [Healthchecks.io](https://healthchecks.io), which is free for this, or a copy of it that you run:

1. Make a check there with a period of 5 minutes and a grace time of 10, and copy its ping URL.
2. Write `/etc/blood-chat/health`, with `chmod 600`. `MAX_DATABASE_MB` is the one from `blood-chat.service`:

```sh
PING_URL=https://hc-ping.com/...
SITE=https://chat.example.com
DATABASE=/var/lib/private/blood-chat/chat.db
MAX_DATABASE_MB=2000
```

3. Install the report, and see it arrive:

```sh
sudo install deploy/check-health.sh /usr/local/sbin/blood-chat-health
sudo cp deploy/blood-chat-health.* /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now blood-chat-health.timer
sudo systemctl start blood-chat-health.service
```

The page is asked for from the machine itself, so a firewall that shuts everyone else out isn't noticed.

**Updates.** Replace the program and `web/`, then restart. The database is brought up to date at startup. There is no way back to an older version except a backup, so make one first. A database with accounts from before 24 December 2026 can't be brought up to date, because the server never had what the new accounts need. The server refuses to start with one and leaves it as it was.

## The Android app

**It doesn't work with this version of the server.** The app speaks version 1 of the protocol and the server version 2, since groups came. It gets its update after encryption. To try it, build the server and the app from commit `3e357cf`.

There it does nearly everything the page did, on Android 12 and later. Logging in with Google is missing. Messages stay on the phone and can be read without a connection, and what is written without one is sent later. There are no notifications yet: messages arrive when the app is opened. It is tested in emulators only, not on a real phone.

You need Java 17 or later, Rust with the targets `aarch64-linux-android`, `armv7-linux-androideabi` and `x86_64-linux-android`, and the Android SDK in `~/Android/Sdk` or where `ANDROID_HOME` says, with these packages:

```sh
sdkmanager "platform-tools" "emulator" "platforms;android-37.2" "ndk;28.2.13676358" "system-images;android-37.2;google_apis;x86_64" "system-images;android-31;google_apis;x86_64"
```

With `./blood_chat` running, this starts an emulator and opens the app in it:

```sh
cd android
./emulator.sh 37                                # without a window; prints its name
adb -s emulator-5556 reverse tcp:3000 tcp:3000  # the test build looks for the server on localhost:3000
./gradlew :app:installDebug
```

A build for other people needs a public address: `./gradlew :app:assembleRelease -Pserver=https://chat.example.com`. It isn't signed.

## Limits

| What | Limit |
|---|---|
| Message | 4 KiB |
| Everything one person has sent | 100 MB, about 170,000 short messages |
| Messages to someone who never answered, edits included | 5 |
| People in a group, invited ones included | 50 |
| Groups you can invite someone to who never wrote to you | 5 |
| The whole database | 10 GB, or 2 GB with the files in `deploy/`: see `MAX_DATABASE_MB` |
| Connections of one person | 20. Opening them: 120 at once, then one a second |
| Frames from one connection, pieces of messages included | 500 at once, then 20 a second. More are read later, not lost |
| Guesses at one name's password or recovery key | 5 a minute from one address. At the password also 30 from all, but a browser that was logged in as that person before has its own 5 |
| New accounts from one address, or one /48 of IPv6 | 10 at once, then 20 an hour |
| New passwords | At least 8 characters, and none of the common ones |
| A session | Ends when it isn't used for 30 days. One person has 100 at most, and one more ends the one unused for longest |
| An account whose address isn't confirmed | Deleted after 7 days, unless it has messages |
| Links by email to one address | 3 an hour of each kind. They work once and for 30 minutes |
| Addresses one person asks to confirm | 5 an hour, and 2 more links to the last one |
| Requests about accounts from one address | 40 at once, then 120 a minute. A login takes two |
| Silent connection | Pinged after 30 seconds, dropped after 60 |

## How it works

```
browser ──HTTP──> HTTP thread: page, accounts, WebSocket upgrade
                      │  hands over the socket
browser <──WS──>  hub thread: every open connection, who is online, all messages
                  mail thread ──SMTP──> stunnel ──TLS──> email service
                  caller thread ──HTTP──> Caddy ──TLS──> Google
```

Only the hub thread touches live connections, so nothing needs a lock. It collects everything that arrives at once, stores it in one transaction, and only then answers and delivers. An answer means the message is on disk.

| File | |
|---|---|
| `PROTOCOL.md` | The contract between server and client. Start here to write another client |
| `src/hub.blood` | Who gets what. Pure functions, no sockets and no database |
| `src/hub_loop.blood`, `src/ws_conn.blood` | Connections. They know nothing about chat, and suit other programs |
| `src/conversations.blood` | Conversations, members, events and invitations, with all their SQL |
| `src/rules.blood` | What a group is, and who may do what in it. Pure functions |
| `src/store.blood` | The migrations, and the SQL for accounts |
| `src/web.blood`, `src/auth.blood` | HTTP, accounts, limits |
| `src/mail.blood`, `src/smtp.blood` | What emails say and when they go out; how they are sent. The second knows nothing about chat |
| `src/openid.blood`, `src/visits.blood`, `src/outside.blood` | Logging in with Google: what is asked and believed; who is on the way there and back; the thread that makes the calls. The first and the last know nothing about chat |
| `src/main.blood` | Settings and startup |
| `web/app.js` | Where the page starts: who is logged in, and how people get in |
| `web/chat.js`, `web/talk.js` | The connection and its state; the conversations drawn from it |
| `web/message.js`, `web/group.js` | Answering, editing and deleting; making a group, its window, invitations |
| `web/settings.js`, `web/recovery-key.js` | The windows for the account and for a new recovery key |
| `web/look.js`, `web/words.js` | What the parts of the page draw with; what they say when something goes wrong |
| `web/front.js`, `web/front.css` | The front page, which visitors can try without a server or an account |
| `web/share.png` | What other sites show beside a link to the page. `browser/share.mjs` draws it from the front page |
| `web/keys.js`, `web/account.js` | What the browser makes of a password and a recovery key; signing up, logging in, recovering |
| `web/passwords.js`, `web/common-passwords.txt` | What a new password has to be. The Android app uses the same list |
| `client-crypto/` | The source of `web/argon2id.wasm` and `web/mls.wasm`, in Rust, and the script that builds them. Only needed to change them |
| `android/core/` | The Android app without its screens: keys, accounts, the connection, what is sent and when. Plain Kotlin, so its tests need no phone |
| `android/app/` | Its screens, its database and the key store |

## Working on it

```sh
./check.sh            # every check, in a minute or two once everything is built. Needs Node 22 and Chrome
```

The first run builds everything and takes a few minutes. Without Rust, it skips the tests of encrypted groups and the comparison of the `.wasm` files with their source, and says so.

There are seven kinds:

- **Unit tests** in `src/*_tests.blood`: `blood test`.
- **Models** in `src/*_model_tests.blood`. They describe the rules for delivery and for status, try every order of events in a small setup, and check that the real hub does the same. For groups, they take random walks through people coming and going.
- **`conformance/run.mjs`** talks to a running server and knows only `PROTOCOL.md`, so it can test a server in any language. `conformance/mailbox.mjs` stands in for the email service and `conformance/google.mjs` for Google. No test ever uses the real ones.
- **`conformance/autobahn/run.mjs`** runs the Autobahn test suite against the server's WebSocket code, in 20 seconds. It isn't part of `check.sh`, because it needs Docker and an image of 1 GB: `docker pull crossbario/autobahn-testsuite`.
- **`client-crypto/test.mjs`** checks `web/keys.js` against a second implementation. With the same Rust version, `client-crypto/build.sh --check` also makes sure that `web/argon2id.wasm`, `web/mls.wasm` and `web/mls.js` are what their source builds.
- **`client-crypto/mls/check.sh`** tests the encrypted groups, which the page doesn't use yet: attacks by members and by the server, a random world of people and devices, damaged bytes, and the official MLS test vectors. Needs Rust, and a network the first time.
- **`browser/run.mjs`** drives the page in Chrome: the front page as a visitor, the chat between two people and in groups, and everything about email and Google.

`bench/load.mjs` measures a running server, with people in pairs or, with the word `groups`, in groups of 50.

The Android app has a check of its own, so that work on the server needs no Android tools. It fails with this version of the server: see "The Android app".

```sh
android/check.sh      # on Android 17 and 12 side by side; android/check.sh 31 on Android 12 only
```

It starts the emulators that aren't running, and installs the app there from scratch. Each gets two servers: one without email, and `android/email-server.mjs`, which sends email and hands the links to the tests. Besides its own tests it runs `android/whole.mjs`, which uses the app from outside like a person: it kills the app five times and the server twice during 100 messages, and then looks for the password, the keys and the cookie in the app's files and in the log.

To add a kind of message: add it to `PROTOCOL.md`, then to the enums in `src/protocol.blood`. The compiler then points at the places in `src/hub.blood` that have to handle it. To change the database, add a migration to `src/store.blood` and never edit an old one. Before relying on a new SQL statement, time it on a large table, because Blood's SQLite plans some of them badly.

## License

[MIT](LICENSE). Some files in `web/` contain the work of others: the fonts, under the license in `web/fonts-license.txt`, and the two `.wasm` files, whose libraries and licenses are in `web/wasm-licenses.txt`. After changing a library, `node client-crypto/licenses.mjs` writes that file again.

## What comes next

In this order, and without dates:

1. End-to-end encryption, so that whoever runs the server can no longer read messages. Until then, this isn't meant for real use
2. Notifications, on the page and on Android
3. Sending files

Ideas that aren't planned in detail yet: voice and video calls between two people, and profiles with a display name and a picture.

## How it was made

This project was built with heavy use of AI-assisted coding tools: Claude Opus 5.6, a model by Anthropic, in Claude Code. It is also a way to find out what Blood can do. The people who make Blood have no part in it. Nobody outside the project has reviewed its security yet.
