import { describe, expect, it } from "vitest";

import { validateKnowledge } from "../../../scripts/validate-knowledge/index.mjs";

describe("anatomy knowledge catalog", () => {
  it("keeps source, license, review, file, and relationship references valid", async () => {
    await expect(validateKnowledge()).resolves.toEqual({
      sourceCount: 8,
      entityCount: 4,
      relationshipCount: 4,
    });
  });
});
