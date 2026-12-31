"""Bookkeeping for building the scout's finds ("checked by machine").

builds.json (kept in the permanent `found-builds` release) records every attempt:
  {"builds": [{"id", "commit", "platform", "status", "file", "sha256", "size", "error"}]}
An app is built again only when its commit changes.

  found.py plan    <apps-dir> <builds.json> <lists.json> <watch.json> <platform> <n>   ids to build, best first
  found.py record  <todo-apps-dir> <out-dir> <platform> <upload-dir> <records.json>   after drip-cat build
  found.py merge   <builds.json> <records.json>...                                    add records (newest wins)
  found.py results <builds.json> <apps-dir> <out-dir>                                 result.json per current build
"""
import json
import os
import shutil
import sys
import tomllib


MAX_LINES = 300_000


def urls(index_path, old_assets_path, base):
    """Points each build at the release that holds its archive."""
    old = set(open(old_assets_path).read().split())
    ix = load(index_path, {"apps": []})
    moved = 0
    for app in ix.get("apps", []):
        for b in app.get("builds", []):
            if b.get("file") and b["file"] not in old:
                b["url"] = f"{base}/found-builds-{b['platform']}/{b['file']}"
                moved += 1
    with open(index_path, "w") as f:
        json.dump(ix, f)
    print(f"{moved} builds in per-system releases")


def readme_urls(index_path, base):
    """Points found apps' READMEs at the found-readmes release."""
    ix = load(index_path, {"apps": []})
    for app in ix.get("apps", []):
        r = app.get("readme") or {}
        if r.get("file"):
            r["url"] = f"{base}/{r['file']}"
    with open(index_path, "w") as f:
        json.dump(ix, f)


def load(path, default):
    try:
        with open(path) as f:
            return json.load(f)
    except (OSError, ValueError):
        return default


def entries(apps_dir):
    out = {}
    for name in sorted(os.listdir(apps_dir)):
        if name.endswith(".toml"):
            with open(os.path.join(apps_dir, name), "rb") as f:
                e = tomllib.load(f)
            out[e["id"]] = e
    return out


def slug(repo):
    return repo.replace("https://github.com/", "").lower()


def plan(apps_dir, builds, lists, watch, platform, n):
    done = {(b["id"], b["commit"], b["platform"]) for b in load(builds, {"builds": []})["builds"]}
    listed = {h["repo"]: len(h["lists"]) for h in load(lists, {"hits": []})["hits"]}
    repos = load(watch, {"repos": []}).get("repos", [])
    stars = {r["name"].lower(): r.get("stars", 0) for r in repos}
    # Huge projects (a 2.5-million-line port took a runner down) are left to people.
    lines = {r["name"].lower(): r.get("codeLines", 0) for r in repos}
    todo = []
    for id_, e in entries(apps_dir).items():
        if platform not in e.get("platforms", []) or (id_, e["commit"], platform) in done:
            continue
        s = slug(e["repo"])
        if lines.get(s, 0) > MAX_LINES:
            continue
        # Repos in curated lists first, then by stars.
        todo.append((-(1 if s in listed else 0), -stars.get(s, 0), id_))
    todo.sort()
    for _, _, id_ in todo[: int(n)]:
        print(id_)


def record(todo_dir, out, platform, upload, records):
    os.makedirs(upload, exist_ok=True)
    recs = []
    for id_, e in entries(todo_dir).items():
        res = os.path.join(out, id_, platform, "result.json")
        if not os.path.exists(res):
            recs.append({"id": id_, "commit": e["commit"], "platform": platform, "status": "fail", "error": "no result"})
            continue
        b = load(res, {})
        r = {"id": id_, "commit": e["commit"], "platform": platform, "status": b.get("status", "fail"),
             "error": b.get("error", "")[-2000:]}
        acc = load(os.path.join(out, id_, f"{id_}.access.json"), None)
        if acc:
            r["access"] = acc
        if r["status"] == "ok":
            name = f"{id_}-{e['commit'][:12]}-{platform}.tar.gz"
            shutil.copy(os.path.join(out, id_, platform, b["file"]), os.path.join(upload, name))
            r.update(file=name, sha256=b["sha256"], size=b["size"])
        recs.append(r)
    with open(records, "w") as f:
        json.dump(recs, f)
    ok = sum(r["status"] == "ok" for r in recs)
    print(f"{platform}: {ok} built, {len(recs) - ok} failed")


def merge(builds, *records):
    data = load(builds, {"builds": []})
    by_key = {(b["id"], b["commit"], b["platform"]): b for b in data["builds"]}
    for r in records:
        for b in load(r, []):
            by_key[(b["id"], b["commit"], b["platform"])] = b
    data["builds"] = sorted(by_key.values(), key=lambda b: (b["id"], b["platform"], b["commit"]))
    with open(builds, "w") as f:
        json.dump(data, f)
    ok = sum(b["status"] == "ok" for b in data["builds"])
    print(f"builds.json: {len(data['builds'])} attempts, {ok} ok")


def results(builds, apps_dir, out):
    cur = {id_: e["commit"] for id_, e in entries(apps_dir).items()}
    n = 0
    for b in load(builds, {"builds": []})["builds"]:
        if cur.get(b["id"]) != b["commit"]:
            continue
        d = os.path.join(out, b["id"], b["platform"])
        os.makedirs(d, exist_ok=True)
        with open(os.path.join(d, "result.json"), "w") as f:
            json.dump({"platform": b["platform"], "status": b["status"], "file": b.get("file", ""),
                       "sha256": b.get("sha256", ""), "size": b.get("size", 0), "error": b.get("error", "")}, f)
        n += b["status"] == "ok"
        # What it may do, read from its sources by the build (better than the scout's guess).
        if b.get("access"):
            with open(os.path.join(out, b["id"], f"{b['id']}.access.json"), "w") as f:
                json.dump(b["access"], f)
    print(f"{n} builds for current commits")


if __name__ == "__main__":
    cmd, args = sys.argv[1], sys.argv[2:]
    {"plan": plan, "record": record, "merge": merge, "results": results, "urls": urls, "readme-urls": readme_urls}[cmd](*args)
