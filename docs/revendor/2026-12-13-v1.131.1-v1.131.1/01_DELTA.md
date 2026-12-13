Delta: LibKa0s v1.131.1 -> v1.131.1 (span: v1.131.1)

# 01 — Delta (consolidated span)

One LibKa0s tag this addon vendored after its v1.131.0 bundle without a bundle of its own. It arrived
as the v1.131.1 hotfix sweep (the sim panel's close mark, LibKa0s `SimPanelRender.lua` minor 7), whose
reasoning is in that sweep's commit message.

| Tag | Commit here | Kit |
|---|---|---|
| v1.131.1 | `5cb04aa` (RV-1311: re-vendor LibKa0s v1.131.1) | 74 |

Found on 2026-12-13 (re-vendor run RV-QC, Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`) with
the listing of `/dev-copilot:wow-revendor-libka0s` Step 3h, run from the addon root before the
v1.132.0 copy:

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
v1.131.1
```
