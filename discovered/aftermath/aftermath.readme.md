# aftermath

See what a relaunch or deploy broke. `aftermath` takes a snapshot of your website before and after, then lists what changed for the worse.

```
BROKEN   1x page gone, no redirect
           /offers
BROKEN   1x tracking missing: GTM-DEMO123
           /contact
BROKEN   1x now set to noindex
           /imprint
warning  1x title changed
           /rooms
```

It also writes a single HTML file with before and after values that you can send to someone.

<img src="demo/report.png" alt="HTML report of the demo site: 3 broken, 3 warnings, 1 page unchanged, 2 new pages, with a before and after table for each finding" width="720">

Written in [Blood](https://github.com/anomalyco/blood), which is pre-alpha. Its TLS code is unaudited, so don't send secrets through this tool. The compiler version is pinned to 0.0.23.

## Use it

```sh
blood build -o aftermath

./aftermath snap https://example.com    # before
./aftermath snap https://example.com    # after
./aftermath compare
```

The second snapshot also checks every path from the first one, even if nothing links to it any more.

To compare staging with live:

```sh
./aftermath snap https://example.com
./aftermath snap https://staging.example.com --from .aftermath/example.com/SNAPSHOT.json
./aftermath compare .aftermath/example.com/SNAPSHOT.json .aftermath/staging.example.com/SNAPSHOT.json
```

`compare` exits with 1 if something is broken, so it can fail a CI job.

## What it checks

| Level | Checks |
|---|---|
| Broken | page gone, server error, lost redirect, redirect to a dead page, new `noindex`, missing tracking snippet, `robots.txt` that blocks the whole site |
| Warning | changed title, description, h1 or canonical, page lost over half its text, redirect to the homepage, page no longer linked, new broken links, pages that could not be checked |
| Info | working redirects |

## What it doesn't do

- It doesn't run JavaScript. Content and tracking that a script adds later, including everything inside a tag manager, are invisible to it.
- It doesn't read `robots.txt` rules for itself. Use it on sites you are responsible for. It sends at most 4 requests at a time.
- It skips images, PDFs and other files.
- It expects UTF-8 pages.

## Try the demo

```sh
python3 demo/serve.py before    # then, in another terminal:
./aftermath snap http://127.0.0.1:8099 --private
```

Stop the server, start it again with `after`, take another snapshot and run `./aftermath compare`.

## License

[MIT](LICENSE)
