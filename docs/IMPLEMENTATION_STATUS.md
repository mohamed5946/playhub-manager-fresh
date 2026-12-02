# SRS v1.2 implementation checklist

Status reflects this source archive only. A database table or screen label is not treated as a completed workflow.

| SRS area | Current source status |
|---|---|
| First-run admin password and initial Partition count | Implemented; base price entered at setup |
| Employee username/password, forced first change, lockout | Implemented baseline |
| Dashboard and live Partition cards | Implemented baseline |
| Partition create/status controls and audit | Implemented baseline; edit/archive rules need full hardening |
| Products and four fixed categories | Implemented baseline |
| Menu order items and session checkout | Implemented baseline; deletion/receipt print details incomplete |
| PYP/VIP | Implemented baseline |
| Fixed Duration/Open/Package session pricing | Not complete |
| Invoice transaction and price snapshot | Implemented baseline; mixed tender validation needs test coverage |
| Cashbox, shifts, expense, cash reconciliation | Schema only / workflows incomplete |
| Customers, packages/prepaid, loyalty | Schema only / workflows incomplete |
| Inventory and stock movement | Schema only / workflows incomplete |
| Tournaments/challenges | Schema only / workflows incomplete |
| Device/controller maintenance | Schema only / workflows incomplete |
| Full reports, occupancy analysis, break-even, CSV/PDF | Daily report only / incomplete |
| Backup/restore, diagnostics, audit, DB version entry | Implemented baseline; retention/scheduled backup policy incomplete |
| Customer display and quick cashier mode | Not complete |
| Required full stagger animations/performance acceptance | Not complete |
| Windows installer and CI | Configuration supplied; CI not run from this session |
