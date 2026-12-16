export interface ChunkOptions {
  /** Maximum character length per chunk (default: 500). */
  maxChunkChars?: number;
  /** Overlapping characters carried into the next chunk to preserve context (default: 100). */
  overlapChars?: number;
  /** Optional document title stored in metadata for grounded RAG citations. */
  sourceTitle?: string;
}

export interface DocumentChunk {
  index: number;
  sourceTitle: string;
  content: string;
  charCount: number;
  estimatedTokens: number;
}

/**
 * Rough token estimator (~4 characters per token for English/German prose).
 * Useful for staying safely within LLM context windows and daily token budgets.
 */
export function estimateTokens(text: string): number {
  const normalized = text.trim();
  if (!normalized) return 0;
  return Math.ceil(normalized.length / 4);
}

/**
 * Splits a long document into overlapping, sentence-aware chunks suitable for
 * Retrieval-Augmented Generation (RAG) indexing and LLM context pipelines.
 */
export function chunkDocument(
  rawText: string,
  options: ChunkOptions = {}
): DocumentChunk[] {
  const maxChunkChars = options.maxChunkChars ?? 500;
  const overlapChars = options.overlapChars ?? 100;
  const sourceTitle = options.sourceTitle ?? "Untitled Document";

  if (maxChunkChars <= 0) {
    throw new Error("maxChunkChars must be greater than 0.");
  }
  if (overlapChars < 0 || overlapChars >= maxChunkChars) {
    throw new Error("overlapChars must be >= 0 and smaller than maxChunkChars.");
  }

  const normalized = rawText.replace(/\r\n/g, "\n").replace(/\s+/g, " ").trim();
  if (!normalized) {
    return [];
  }

  const chunks: DocumentChunk[] = [];
  let start = 0;
  let index = 0;

  while (start < normalized.length) {
    let end = Math.min(start + maxChunkChars, normalized.length);

    // Prefer splitting cleanly at a sentence or word boundary when not at EOF.
    if (end < normalized.length) {
      const slice = normalized.slice(start, end);
      const lastSentenceEnd = Math.max(
        slice.lastIndexOf(". "),
        slice.lastIndexOf("! "),
        slice.lastIndexOf("? ")
      );

      if (lastSentenceEnd > Math.floor(maxChunkChars * 0.5)) {
        end = start + lastSentenceEnd + 1;
      } else {
        const lastSpace = slice.lastIndexOf(" ");
        if (lastSpace > Math.floor(maxChunkChars * 0.5)) {
          end = start + lastSpace;
        }
      }
    }

    const content = normalized.slice(start, end).trim();
    if (content) {
      chunks.push({
        index,
        sourceTitle,
        content,
        charCount: content.length,
        estimatedTokens: estimateTokens(content),
      });
      index += 1;
    }

    if (end >= normalized.length) {
      break;
    }

    // Advance with overlap snapped cleanly to the next word boundary so chunks never begin mid-word.
    let nextStart = Math.max(end - overlapChars, start + 1);
    if (nextStart < normalized.length && normalized[nextStart - 1] !== " ") {
      const nextSpace = normalized.indexOf(" ", nextStart);
      if (nextSpace !== -1 && nextSpace < end) {
        nextStart = nextSpace + 1;
      }
    }
    start = nextStart;
  }

  return chunks;
}

/**
 * Formats retrieved chunks into a grounded XML <context> block with explicit
 * source citations for anti-hallucination prompting (Claude / OpenAI / Copilot).
 */
export function buildGroundedContext(chunks: DocumentChunk[]): string {
  if (chunks.length === 0) {
    return "<context>\n  <!-- No matching context retrieved -->\n</context>";
  }

  const formatted = chunks.map(
    (chunk) =>
      `  <excerpt id="${chunk.index + 1}" source="${chunk.sourceTitle}" tokens="${chunk.estimatedTokens}">\n    ${chunk.content}\n  </excerpt>`
  );

  return `<context>\n${formatted.join("\n")}\n</context>`;
}
