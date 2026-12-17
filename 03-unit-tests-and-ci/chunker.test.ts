import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  buildGroundedContext,
  chunkDocument,
  estimateTokens,
} from "../02-rag-document-chunker/chunker.ts";

describe("estimateTokens", () => {
  it("returns 0 for empty or whitespace-only text", () => {
    assert.equal(estimateTokens(""), 0);
    assert.equal(estimateTokens("   \n\t  "), 0);
  });

  it("estimates ~4 characters per token rounded up", () => {
    assert.equal(estimateTokens("abcd"), 1);
    assert.equal(estimateTokens("abcde"), 2);
    assert.equal(estimateTokens("Sonderurlaub"), 3);
  });
});

describe("chunkDocument", () => {
  it("returns an empty array for blank input", () => {
    assert.deepEqual(chunkDocument("   \r\n  "), []);
  });

  it("splits long text into bounded chunks with valid metadata", () => {
    const policy =
      "Abschnitt 1: Home-Office ist bis zu zwei Tage pro Woche moeglich. " +
      "Abschnitt 2: Bei einem Umzug innerhalb Oesterreichs gibt es zwei Tage Sonderurlaub. " +
      "Abschnitt 3: Weiterbildungen im Bereich Cloud und KI werden jaehrlich gefoerdert.";

    const chunks = chunkDocument(policy, {
      maxChunkChars: 110,
      overlapChars: 25,
      sourceTitle: "HR-Policy.pdf",
    });

    assert.ok(chunks.length >= 2, "expected multiple chunks");
    for (const [idx, chunk] of chunks.entries()) {
      assert.equal(chunk.index, idx);
      assert.equal(chunk.sourceTitle, "HR-Policy.pdf");
      assert.ok(
        chunk.charCount <= 110,
        `chunk ${idx} exceeded maxChunkChars (${chunk.charCount})`
      );
      assert.ok(chunk.estimatedTokens > 0);
    }
  });

  it("snaps overlapping chunk starts to whole words rather than mid-word", () => {
    const text =
      "Alpha Beta Gamma Delta Epsilon Zeta Eta Theta Iota Kappa Lambda Mu Nu Xi Omicron Pi.";
    const chunks = chunkDocument(text, {
      maxChunkChars: 42,
      overlapChars: 12,
    });

    assert.ok(chunks.length >= 2);
    const words = new Set(text.replace(".", "").split(" "));
    for (const chunk of chunks) {
      const firstWord = chunk.content.split(" ")[0]?.replace(".", "") ?? "";
      assert.ok(
        words.has(firstWord),
        `chunk started mid-word with "${firstWord}"`
      );
    }
  });

  it("throws descriptive errors for invalid chunk configuration", () => {
    assert.throws(
      () => chunkDocument("Hello world", { maxChunkChars: 0 }),
      /maxChunkChars/
    );
    assert.throws(
      () =>
        chunkDocument("Hello world", { maxChunkChars: 50, overlapChars: 50 }),
      /overlapChars/
    );
    assert.throws(
      () =>
        chunkDocument("Hello world", { maxChunkChars: 50, overlapChars: -5 }),
      /overlapChars/
    );
  });
});

describe("buildGroundedContext", () => {
  it("renders a safe fallback comment when no chunks are provided", () => {
    const xml = buildGroundedContext([]);
    assert.match(xml, /<context>/);
    assert.match(xml, /No matching context retrieved/);
  });

  it("wraps chunks into numbered XML excerpts with source and token attributes", () => {
    const chunks = chunkDocument("Zwei Tage Sonderurlaub beim Umzug.", {
      sourceTitle: "HR-Richtlinie_2026.pdf",
    });
    const xml = buildGroundedContext(chunks);

    assert.match(xml, /<excerpt id="1" source="HR-Richtlinie_2026\.pdf" tokens="\d+">/);
    assert.match(xml, /Zwei Tage Sonderurlaub beim Umzug\./);
    assert.match(xml, /<\/context>$/);
  });
});
