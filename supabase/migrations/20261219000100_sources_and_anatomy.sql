create table knowledge.knowledge_sources (
  id uuid primary key default gen_random_uuid(),
  code text not null,
  source_type text not null,
  title text not null,
  author text,
  publisher text,
  publication_year integer,
  edition text,
  language_code text,
  source_url text,
  license_name text,
  license_url text,
  rights_status text not null,
  access_level text not null,
  review_status text not null,
  citation text not null,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  archived_at timestamptz,
  constraint knowledge_sources_code_key unique (code),
  constraint knowledge_sources_public_url_check
    check (access_level <> 'public' or source_url is not null),
  constraint knowledge_sources_rights_status_check
    check (
      rights_status in (
        'public_domain',
        'open_license',
        'license_conflict',
        'restricted_copyright',
        'verification_only'
      )
    ),
  constraint knowledge_sources_access_level_check
    check (access_level in ('public', 'private_owned_copy', 'restricted')),
  constraint knowledge_sources_review_status_check
    check (review_status in ('verified', 'needs_review', 'rejected'))
);

comment on table knowledge.knowledge_sources is
  'Source, rights, access, and editorial-review metadata for governed knowledge.';
comment on column knowledge.knowledge_sources.source_url is
  'Canonical public locator when one exists; private owned copies may omit it.';
comment on column knowledge.knowledge_sources.rights_status is
  'Reuse classification; public accessibility alone does not imply reuse rights.';
comment on column knowledge.knowledge_sources.review_status is
  'Editorial status of the source record, not of every fact derived from it.';

create trigger set_knowledge_sources_updated_at
before update on knowledge.knowledge_sources
for each row
execute function public.set_updated_at();

create table knowledge.anatomy (
  id uuid primary key default gen_random_uuid(),
  code text not null,
  canonical_name text not null,
  latin_name text,
  anatomy_type text not null,
  parent_id uuid,
  description text,
  body_region text,
  status text not null,
  review_status text not null,
  version_number integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  approved_at timestamptz,
  published_at timestamptz,
  archived_at timestamptz,
  constraint anatomy_code_key unique (code),
  constraint anatomy_parent_id_fkey
    foreign key (parent_id) references knowledge.anatomy (id) on delete restrict,
  constraint anatomy_type_check
    check (
      anatomy_type in (
        'body_region',
        'bone',
        'joint',
        'joint_action',
        'muscle',
        'muscle_group',
        'connective_tissue',
        'anatomical_landmark'
      )
    ),
  constraint anatomy_status_check
    check (
      status in (
        'draft',
        'in_review',
        'approved',
        'published',
        'deprecated',
        'archived'
      )
    ),
  constraint anatomy_review_status_check
    check (review_status in ('unreviewed', 'source_checked', 'expert_reviewed')),
  constraint anatomy_version_number_check check (version_number > 0)
);

comment on table knowledge.anatomy is
  'Canonical anatomy entities used by Pilates knowledge, including muscles, groups, joints, and joint actions.';
comment on column knowledge.anatomy.review_status is
  'Human editorial review state kept separate from publication lifecycle status.';

create index anatomy_parent_id_idx on knowledge.anatomy (parent_id);
create index anatomy_type_status_idx on knowledge.anatomy (anatomy_type, status);

create trigger set_anatomy_updated_at
before update on knowledge.anatomy
for each row
execute function public.set_updated_at();

create table knowledge.anatomy_relationships (
  id uuid primary key default gen_random_uuid(),
  subject_anatomy_id uuid not null,
  object_anatomy_id uuid not null,
  relationship_type text not null,
  evidence_type text not null,
  review_status text not null,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint anatomy_relationships_unique
    unique (subject_anatomy_id, object_anatomy_id, relationship_type),
  constraint anatomy_relationships_subject_fkey
    foreign key (subject_anatomy_id)
    references knowledge.anatomy (id)
    on delete restrict,
  constraint anatomy_relationships_object_fkey
    foreign key (object_anatomy_id)
    references knowledge.anatomy (id)
    on delete restrict,
  constraint anatomy_relationships_distinct_check
    check (subject_anatomy_id <> object_anatomy_id),
  constraint anatomy_relationships_type_check
    check (
      relationship_type in (
        'contains',
        'performs',
        'occurs_at',
        'crosses',
        'opposes',
        'stabilizes',
        'part_of'
      )
    ),
  constraint anatomy_relationships_evidence_type_check
    check (evidence_type in ('direct_source', 'derived')),
  constraint anatomy_relationships_review_status_check
    check (review_status in ('unreviewed', 'source_checked', 'expert_reviewed'))
);

comment on table knowledge.anatomy_relationships is
  'Typed anatomy graph edges. Direct source facts and derived relationships are explicitly distinguished.';

create index anatomy_relationships_subject_idx
  on knowledge.anatomy_relationships (subject_anatomy_id);
create index anatomy_relationships_object_idx
  on knowledge.anatomy_relationships (object_anatomy_id);

create trigger set_anatomy_relationships_updated_at
before update on knowledge.anatomy_relationships
for each row
execute function public.set_updated_at();

create table knowledge.anatomy_source_references (
  id uuid primary key default gen_random_uuid(),
  anatomy_id uuid,
  anatomy_relationship_id uuid,
  knowledge_source_id uuid not null,
  field_name text not null,
  source_location text not null,
  evidence_type text not null,
  review_status text not null,
  notes text,
  created_at timestamptz not null default now(),
  constraint anatomy_source_references_anatomy_fkey
    foreign key (anatomy_id) references knowledge.anatomy (id) on delete restrict,
  constraint anatomy_source_references_relationship_fkey
    foreign key (anatomy_relationship_id)
    references knowledge.anatomy_relationships (id)
    on delete restrict,
  constraint anatomy_source_references_source_fkey
    foreign key (knowledge_source_id)
    references knowledge.knowledge_sources (id)
    on delete restrict,
  constraint anatomy_source_references_target_check
    check ((anatomy_id is null) <> (anatomy_relationship_id is null)),
  constraint anatomy_source_references_evidence_type_check
    check (evidence_type in ('direct_source', 'derived')),
  constraint anatomy_source_references_review_status_check
    check (review_status in ('unreviewed', 'source_checked', 'expert_reviewed'))
);

comment on table knowledge.anatomy_source_references is
  'Field-level citations for anatomy entities and graph relationships with native foreign keys.';

create index anatomy_source_references_anatomy_idx
  on knowledge.anatomy_source_references (anatomy_id);
create index anatomy_source_references_relationship_idx
  on knowledge.anatomy_source_references (anatomy_relationship_id);
create index anatomy_source_references_source_idx
  on knowledge.anatomy_source_references (knowledge_source_id);

create table knowledge.movement_anatomy (
  id uuid primary key default gen_random_uuid(),
  movement_variant_id uuid not null,
  anatomy_id uuid not null,
  movement_phase_id uuid,
  relationship_type text not null,
  evidence_type text not null,
  review_status text not null,
  priority integer,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint movement_anatomy_unique
    unique nulls not distinct
      (movement_variant_id, anatomy_id, movement_phase_id, relationship_type),
  constraint movement_anatomy_variant_fkey
    foreign key (movement_variant_id)
    references knowledge.movement_variants (id)
    on delete restrict,
  constraint movement_anatomy_anatomy_fkey
    foreign key (anatomy_id)
    references knowledge.anatomy (id)
    on delete restrict,
  constraint movement_anatomy_phase_fkey
    foreign key (movement_phase_id, movement_variant_id)
    references knowledge.movement_phases (id, movement_variant_id)
    on delete restrict,
  constraint movement_anatomy_relationship_type_check
    check (
      relationship_type in (
        'primary_mover',
        'secondary_mover',
        'stabilizer',
        'joint_action',
        'body_region',
        'load_bearing',
        'movement_focus',
        'recruits'
      )
    ),
  constraint movement_anatomy_evidence_type_check
    check (evidence_type in ('direct_source', 'derived')),
  constraint movement_anatomy_review_status_check
    check (review_status in ('unreviewed', 'source_checked', 'expert_reviewed')),
  constraint movement_anatomy_priority_check check (priority is null or priority >= 0)
);

comment on table knowledge.movement_anatomy is
  'Source-aware links from movement variants to anatomy entities and optional phases.';

create index movement_anatomy_variant_idx
  on knowledge.movement_anatomy (movement_variant_id);
create index movement_anatomy_anatomy_idx
  on knowledge.movement_anatomy (anatomy_id);

create trigger set_movement_anatomy_updated_at
before update on knowledge.movement_anatomy
for each row
execute function public.set_updated_at();
