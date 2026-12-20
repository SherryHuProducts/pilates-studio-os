# 09 Implementation Status

Last updated: 2026-12-19

Status: Active tracking document

## Purpose

This document distinguishes architecture that is documented from architecture that is implemented and tested. A checked design document is not evidence that the corresponding database, authorization, or product workflow exists.

## Current repository baseline

| Area | Documented | Implemented | Verified |
|---|---:|---:|---:|
| Repository and Next.js foundation | Yes | Yes | Unit tests, lint, typecheck, and build |
| Organization core | Yes | Partial | Tables exist; RLS and database tests are missing |
| Knowledge governance | Yes | Partial | Core tables exist; source governance added; publishing protection is missing |
| Movement core | Yes | Partial | Core movement/equipment/cue tables exist; controlled import is missing |
| Anatomy foundation | Yes | First vertical slice | Source registry, four entities, graph relationships, and licensed media validation |
| Localization | Yes | No | Translation tables and import workflow are missing |
| Student and assessment | Yes | No | No migrations or RLS tests |
| Teaching delivery | Yes | No | No migrations or approval workflow |
| AI traceability | Yes | No | No migrations, retrieval service, or instructor-decision workflow |
| Instructor UI | Yes | Placeholder only | No authenticated workflows |

## Completed anatomy vertical slice

```text
REF-ESS-001-V03 Heels on Bar
        ↓ recruits (manual claim remains unreviewed)
ANAT-MG-001 Ankle Dorsiflexors
        ↓ contains (source checked)
ANAT-MUS-001 Tibialis Anterior
        ↓ performs (source checked)
ANAT-ACT-001 Ankle Dorsiflexion
        ↓ occurs_at (source checked)
ANAT-JNT-001 Talocrural Joint
```

The movement-to-muscle-group edge remains unreviewed until a qualified reviewer records the exact STOTT manual edition/ISBN and verifies page 27. The anatomy edges are source checked but not expert reviewed, so no entity is marked published.

## Architecture gaps in priority order

1. Add knowledge publishing protection, RLS policies, and database tests before exposing draft knowledge.
2. Implement taxonomy and shared translation tables required by the localization standard.
3. Add controlled import/seed tooling that writes the source registry, anatomy entities, edges, and field-level citations into Supabase.
4. Complete the remaining Phase 1 safety tables before student lesson recommendations are built.
5. Implement student and assessment schemas with studio isolation and RLS tests.
6. Implement teaching records and approval workflows before any AI generation feature.
7. Implement AI traceability only after the underlying structured knowledge and permissions are queryable.

## Knowledge and rights gaps

- The OpenStax first-edition page contains conflicting license statements. It is verification-only until written clarification is obtained.
- The STOTT manual is a restricted, user-owned source. No scans, images, videos, or substantial excerpts may enter the public repository.
- Existing Footwork files cite the manual repeatedly but do not record ISBN/printing, reviewer identity, or field-level review status.
- Public Merrithew videos confirm exercise identity and demonstrate movement; they are not licensed for redistribution and do not automatically verify anatomy claims.
- Public-domain Gray's Anatomy plates are safe media inputs in the United States but are historical; current anatomy facts need modern sources.

## Next acceptance gate

The next architecture PR should be limited to Phase 1 database safety: knowledge RLS, publishing protection, taxonomy/translations, and database tests. Anatomy expansion should proceed only with catalog entries that pass `npm run validate:knowledge` and remain `in_review` until expert approval.
