# Execution plan

1. **SB-QC-01.** Both payloads whole, the Forever files and the undeclared voice packs pruned, the provenance line, and
   the two blockers of `01_DELTA.md` with their case.
2. **SB-QC-02.** Cases first (`tests/test_save_boxes.lua` over `tests/save_box_bench.lua`, 24 of 29 red before the
   change), then `O.SaveBox` on the two key-level boxes, `draftKey` on the Name and offset rows, the callout editor's
   Name as a plain box, the tooltips' words, the docs and six smoke rows.
