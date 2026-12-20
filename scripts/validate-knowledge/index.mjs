import { access, readFile } from "node:fs/promises";
import { createHash } from "node:crypto";
import { resolve } from "node:path";
import process from "node:process";

const repositoryRoot = resolve(import.meta.dirname, "../..");
const sourceRegistryPath = resolve(repositoryRoot, "knowledge/sources/registry.json");
const anatomyCatalogPath = resolve(repositoryRoot, "knowledge/anatomy/catalog.json");

const allowedRightsStatuses = new Set([
  "public_domain",
  "open_license",
  "license_conflict",
  "restricted_copyright",
  "verification_only",
]);
const allowedReviewStatuses = new Set(["verified", "needs_review"]);
const allowedEntityReviewStatuses = new Set([
  "unreviewed",
  "source_checked",
  "expert_reviewed",
]);

function assert(condition, message) {
  if (!condition) {
    throw new Error(message);
  }
}

function assertUnique(values, label) {
  const duplicates = values.filter((value, index) => values.indexOf(value) !== index);
  assert(duplicates.length === 0, `${label} contains duplicate values: ${[...new Set(duplicates)].join(", ")}`);
}

function assertUrl(value, label) {
  if (value === null) return;
  const parsed = new URL(value);
  assert(parsed.protocol === "https:", `${label} must use HTTPS`);
}

export async function validateKnowledge() {
  const [sourceRegistry, anatomyCatalog] = await Promise.all([
    readFile(sourceRegistryPath, "utf8").then(JSON.parse),
    readFile(anatomyCatalogPath, "utf8").then(JSON.parse),
  ]);

  assert(Array.isArray(sourceRegistry.sources), "Source registry must contain a sources array");
  assert(Array.isArray(anatomyCatalog.entities), "Anatomy catalog must contain an entities array");
  assert(Array.isArray(anatomyCatalog.relationships), "Anatomy catalog must contain a relationships array");

  const sourceCodes = sourceRegistry.sources.map((source) => source.code);
  assertUnique(sourceCodes, "Source registry");
  const sourceCodeSet = new Set(sourceCodes);

  for (const source of sourceRegistry.sources) {
    assert(typeof source.title === "string" && source.title.length > 0, `${source.code} needs a title`);
    assert(allowedRightsStatuses.has(source.rights_status), `${source.code} has an invalid rights_status`);
    assert(allowedReviewStatuses.has(source.review_status), `${source.code} has an invalid review_status`);
    assert(typeof source.license === "string" && source.license.length > 0, `${source.code} needs license text`);
    assertUrl(source.url, `${source.code}.url`);
    assertUrl(source.license_url, `${source.code}.license_url`);
    if (source.access_level === "public") {
      assert(source.url !== null, `${source.code} is public and needs a URL`);
    }
    if (source.source_type === "anatomy_image") {
      assert(typeof source.local_file === "string", `${source.code} needs a local_file`);
      assert(/^[a-f0-9]{64}$/.test(source.sha256), `${source.code} needs a SHA-256 checksum`);
      const file = await readFile(resolve(repositoryRoot, source.local_file));
      const checksum = createHash("sha256").update(file).digest("hex");
      assert(checksum === source.sha256, `${source.code} media checksum does not match`);
    }
  }

  const entityCodes = anatomyCatalog.entities.map((entity) => entity.code);
  assertUnique(entityCodes, "Anatomy catalog");
  const entityCodeSet = new Set(entityCodes);

  for (const entity of anatomyCatalog.entities) {
    assert(allowedEntityReviewStatuses.has(entity.review_status), `${entity.code} has an invalid review_status`);
    assert(entity.status !== "published" || entity.review_status === "expert_reviewed", `${entity.code} cannot be published before expert review`);
    assert(entity.localized_names?.en && entity.localized_names?.["zh-CN"], `${entity.code} needs English and zh-CN names`);
    await access(resolve(repositoryRoot, entity.file));
    for (const sourceId of [...entity.source_ids, ...entity.media]) {
      assert(sourceCodeSet.has(sourceId), `${entity.code} references unknown source ${sourceId}`);
    }
  }

  const relationships = [
    ...anatomyCatalog.relationships,
    ...(anatomyCatalog.movement_relationships ?? []),
  ];
  for (const relationship of relationships) {
    assert(allowedEntityReviewStatuses.has(relationship.review_status), "Relationship has an invalid review_status");
    for (const sourceId of relationship.source_ids) {
      assert(sourceCodeSet.has(sourceId), `Relationship references unknown source ${sourceId}`);
    }
    if (relationship.subject) assert(entityCodeSet.has(relationship.subject), `Unknown relationship subject ${relationship.subject}`);
    if (relationship.object) assert(entityCodeSet.has(relationship.object), `Unknown relationship object ${relationship.object}`);
    if (relationship.anatomy_code) assert(entityCodeSet.has(relationship.anatomy_code), `Unknown anatomy code ${relationship.anatomy_code}`);
  }

  return {
    sourceCount: sourceRegistry.sources.length,
    entityCount: anatomyCatalog.entities.length,
    relationshipCount: relationships.length,
  };
}

if (process.argv[1] === import.meta.filename) {
  try {
    const result = await validateKnowledge();
    console.log(`Knowledge validation passed: ${result.sourceCount} sources, ${result.entityCount} anatomy entities, ${result.relationshipCount} relationships.`);
  } catch (error) {
    console.error(error instanceof Error ? error.message : error);
    process.exitCode = 1;
  }
}
