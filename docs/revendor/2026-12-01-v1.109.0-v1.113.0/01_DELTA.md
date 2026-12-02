Delta: LibKa0s v1.109.0 -> v1.113.0 (span: v1.109.0 v1.111.0 v1.112.0 v1.113.0)

# 01 — Delta (consolidated span)

Four LibKa0s tags this addon vendored after its v1.108.0 bundle without a bundle of their own. Each arrived as an item of a cross-repo run, whose plan holds the reasoning. v1.110.0 was never vendored here: the addon went from v1.109.0 to v1.111.0 in one copy.

| Tag | Commit there | Commit here | Kit |
|---|---|---|---|
| v1.109.0 | `d5b62f35` | `efbefd7`, re-copy `632bb57` | 59 |
| v1.111.0 | `ee9b4c97` | `8e2d957` | 60 |
| v1.112.0 | `1f1904ee` | `0a9245a` | 60 |
| v1.113.0 | `557d7da5` | `08fc368`, re-cut `1e96715` | 60 |

Found on 2026-12-01 (re-vendor run RV124-QC) with the listing of `/dev-copilot:wow-revendor-libka0s` Step 3h, run from the addon root before the v1.124.0 copy:

```sh
horizon=$(ls -1 docs/revendor | sort | head -1 | cut -c1-10)   # 2026-10-22
{ git log --since="$horizon 00:00" --format=%H -- libs/LibKa0s tests/_kit
  git log --since="$horizon 00:00" --format=%H -- CLAUDE.md | while read -r c; do
    [ "$(rev=$c; tag_at)" != "$(rev="$c^"; tag_at)" ] && echo "$c"; done
} | while read -r rev; do tag_at; done | sed '/^$/d' | sort -uV > vendored.txt
# recorded.txt: the tags the docs/revendor/ folder names carry (span bundles by their line 1)
grep -vxF -f recorded.txt vendored.txt
```

Output:

```
v1.109.0
v1.111.0
v1.112.0
v1.113.0
```
