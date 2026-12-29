<p align="center"><img src="docs/demo.gif" alt="One command starts Redis, S3, mail and webhooks. The dashboard shows a caught mail, then one world is forked for each test." width="800"></p>

# Body Double

**One 1 MB program that stands in for Redis, S3, a mail server and a webhook catcher while you build and test.**

Your app keeps its normal clients. You only change the addresses.

```bash
bodydouble
```

```
Dashboard  http://localhost:4000
Redis      redis://:WORLD@localhost:4000
S3         http://localhost:4000          access key WORLD, any secret
Webhooks   http://localhost:4000/_/hook/WORLD
Mail       smtp://WORLD:x@localhost:4025
```

`WORLD` is any name you like. Each world is a separate, empty backend.

## A clean backend for every test

Fill one world with test data, then copy it for each test. Tests can run at the same time and never see each other's data.

```bash
curl -X POST 'localhost:4000/_/worlds/seed/fork?to=test-1'
```

```js
import Redis from "ioredis";

test("checkout sends a receipt", async () => {
  const world = `test-${crypto.randomUUID()}`;
  await fetch(`http://localhost:4000/_/worlds/seed/fork?to=${world}`, { method: "POST" });

  const redis = new Redis(`redis://:${world}@localhost:4000`);
  // ... run your code with this world's name as the Redis password,
  //     the S3 access key and the mail user name ...

  const mail = await (await fetch(`http://localhost:4000/_/worlds/${world}/mail`)).json();
  assert.equal(mail[0].subject, "Your receipt");
});
```

A fork copies the keys, files, mail and webhooks. With 1,000 keys it takes about 0.2 ms.

## Install

**Download** for macOS (Apple silicon) or Linux (x86-64) from [Releases](https://github.com/DhanushNehru/bodydouble/releases):

```bash
curl -fsSL https://github.com/DhanushNehru/bodydouble/releases/latest/download/bodydouble-macos-arm64.tar.gz | tar -xz bodydouble
./bodydouble
```

On Linux, use `bodydouble-linux-x86_64.tar.gz`.

**Or build it** with [Blood](https://blood-lang.org) 0.0.23:

```bash
git clone https://github.com/DhanushNehru/bodydouble && cd bodydouble
blood build -o bodydouble
```

## Connect your app

| Service | Setting |
|---|---|
| Redis | `REDIS_URL=redis://:shop@localhost:4000` |
| S3 | `AWS_ENDPOINT_URL_S3=http://localhost:4000`, `AWS_ACCESS_KEY_ID=shop`, `AWS_SECRET_ACCESS_KEY=any`, and path-style addresses |
| Mail | `SMTP_URL=smtp://shop:x@localhost:4025` |
| Webhooks | Send to `http://localhost:4000/_/hook/shop/anything` |

Without a password or key you get the world called `default`.

## Look inside from a test

| Request | What it does |
|---|---|
| `GET /_/worlds` | Lists the worlds |
| `GET /_/worlds/NAME` | Everything in one world, as JSON |
| `GET /_/worlds/NAME/mail` | Caught mail with subject, text, HTML and attachments. Also `/keys`, `/objects`, `/hooks` |
| `GET /_/worlds/NAME/mail/ID` | One mail exactly as it was sent |
| `POST /_/worlds/NAME/fork?to=OTHER` | Copies a world, replacing `OTHER` if it exists |
| `POST /_/worlds/NAME/reset` | Empties a world |
| `DELETE /_/worlds/NAME` | Removes a world. `/mail` or `/hooks` after the name clears only those |

## Numbers

On an Apple silicon Mac, from `python3 tests/measure.py ./bodydouble`:

| | |
|---|---|
| Program size | 0.95 MB |
| From launch to the first Redis reply | 3.2 ms |
| Memory when idle | 2.4 MB |
| Copying a world with 1,000 keys | 0.19 ms |

With `redis-benchmark`, `SET`, `GET` and `INCR` run at about the speed of Redis itself (170,000 to 185,000 a second with 50 clients). `LPUSH` on very long lists is much slower: about 8,000 a second against 183,000.

## What works

**Redis**, RESP2 and RESP3: strings, lists, hashes, sets, sorted sets, expiry, `SCAN`, transactions with `WATCH`, blocking pops, publish and subscribe, 16 databases.

**S3**: buckets, objects, metadata, ranges, copies, multipart uploads, presigned links, listing with prefixes and pages, conditional writes, CORS.

**Mail**: plain and HTML messages, attachments, `PLAIN` and `LOGIN` sign-in.

Every change is tested with ioredis, node-redis, the AWS SDK and nodemailer.

## What does not

- **Lua scripts and streams.** Libraries built on them, such as BullMQ, do not work yet.
- **Saving to disk.** Everything is in memory and gone when you stop.
- **Security.** Passwords and signatures are not checked. It only listens on your own computer unless you pass `--host`. Never use it in production.
- **S3 extras** such as versions, tags, policies and form uploads. They answer "not implemented".
- **TLS**, on any port.

## How it works

One thread, one event loop, no dependencies. Redis, S3 and HTTP share a port: the first bytes a client sends show which one it speaks. Mail needs its own port because there the server speaks first.

`src/server.blood` is the only file that touches sockets. Everything else takes bytes and returns bytes, which is how the tests drive it.

```bash
blood test                                                  # the core, with random input
blood build -o bodydouble && (cd tests/clients && npm ci && npm test)   # real client libraries
```

## License

[MIT](LICENSE)
