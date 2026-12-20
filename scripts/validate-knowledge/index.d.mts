export interface KnowledgeValidationResult {
  sourceCount: number;
  entityCount: number;
  relationshipCount: number;
}

export function validateKnowledge(): Promise<KnowledgeValidationResult>;
