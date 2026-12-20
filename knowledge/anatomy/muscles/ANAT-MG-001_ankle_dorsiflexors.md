# ANAT-MG-001 — Ankle Dorsiflexors（踝背屈肌群）

Version: 1.1.0

Status: In Review

Review status: Source Checked

Expert reviewer: Required before publication

Last updated: 2026-12-19

## Identity

- Canonical name: Ankle Dorsiflexors
- Chinese name: 踝背屈肌群
- Type: Functional muscle group
- Region: Anterior leg and ankle
- Stable code: `ANAT-MG-001`

## Verified definition

The ankle dorsiflexors are the anterior-compartment muscles that contribute to lifting the front of the foot toward the leg at the talocrural joint. This is a functional grouping; it is not a separate anatomical structure.

Source checked against:

- `SRC-ANAT-VT-001`, Applied Human Anatomy, Hip Girdle and Lower Limb chapter.
- `SRC-ANAT-OS-2013`, Anatomy and Physiology, §11.6 and §9.5. The OpenStax license conflict recorded in the source registry applies; this wording is an original summary, not copied text.

## Members

| Entity | Role in this group | Evidence | Review |
|---|---|---|---|
| `ANAT-MUS-001` Tibialis anterior（胫骨前肌） | Member; contributes to dorsiflexion | Direct source | Source checked |
| Extensor hallucis longus（拇长伸肌） | Member; contributes to raising the forefoot | Direct source | Source checked; entity not yet created |
| Extensor digitorum longus（趾长伸肌） | Member; contributes to raising the forefoot | Direct source | Source checked; entity not yet created |
| Fibularis tertius（第三腓骨肌） | Variable member of the anterior compartment | Direct source | Source checked; entity not yet created |

The source specifically notes that fibularis tertius is not present in every person. The catalog therefore must not present it as universally present.

## Anatomy graph

```text
ANAT-MG-001 Ankle Dorsiflexors
  └─ contains → ANAT-MUS-001 Tibialis Anterior
                    └─ performs → ANAT-ACT-001 Ankle Dorsiflexion
                                          └─ occurs_at → ANAT-JNT-001 Talocrural Joint
```

Only the first muscle entity has been completed in this verified slice. The other named members remain explicit gaps rather than inferred records.

## Pilates relationship

The existing movement record links `REF-ESS-001-V03` Heels on Bar to this muscle group and cites page 27 of a user-owned Chinese STOTT Reformer Essential manual.

That link remains `unreviewed` because the repository does not yet record the manual's ISBN/printing or a qualified reviewer. It must not be expanded into a direct STOTT claim about tibialis anterior. The official Merrithew page `SRC-STOTT-WEB-HEEL-BAR-2017` confirms the exercise name and demonstration only; it does not verify the manual's muscle-recruitment statement.

## Image

![Public-domain Gray's Anatomy plate highlighting tibialis anterior](../../../public/images/anatomy/tibialis-anterior-gray-public-domain.png)

Image source: `SRC-MEDIA-GRAY-TA-002`. Public-domain historical plate; used for orientation, not as the sole evidence for modern terminology or function.

## Source locations

- `SRC-ANAT-VT-001`: Lower Limb chapter; anterior leg compartment review and answer key.
- `SRC-ANAT-OS-2013`: §11.6, “Muscles That Move the Feet and Toes”; §9.5, “Dorsiflexion and Plantar Flexion.”
- `SRC-STOTT-MANUAL-REF-ESS-ZH`: page 27 claim awaiting edition and expert verification.
- `SRC-STOTT-WEB-HEEL-BAR-2017`: official public page confirming the exercise identity only.

## Editorial boundary

- Direct anatomy fact: the listed anterior-compartment muscles contribute to raising the forefoot.
- Direct Pilates fact pending human review: V03 recruits the ankle dorsiflexor group.
- Derived relationship, not a STOTT claim: V03 may involve tibialis anterior because the group contains that muscle.
