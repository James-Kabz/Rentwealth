from pathlib import Path
OUT=Path(__file__).parent
parts=[(OUT/name).read_text().rstrip() for name in ['financial_invariants.sql','revision_invariants.sql','workspace_bootstrap.sql']]
(OUT/'02_invariants.sql').write_text('\n\n'.join(parts)+'\nCOMMIT;\n')
