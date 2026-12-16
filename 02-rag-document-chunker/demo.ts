import {
  buildGroundedContext,
  chunkDocument,
  estimateTokens,
} from "./chunker.ts";

const sampleHrPolicy = `
Abschnitt 4.1 Arbeitszeit und Home-Office: Mitarbeitende können in Abstimmung mit ihrer Führungskraft bis zu zwei Tage pro Woche im Home-Office arbeiten. Die Kernarbeitszeit liegt zwischen 09:00 und 15:00 Uhr.

Abschnitt 4.2 Sonderurlaub beim Umzug: Bei einem Wohnsitzwechsel innerhalb Österreichs gewährt das Unternehmen zwei bezahlte Arbeitstage Sonderurlaub. Der Antrag muss mindestens 14 Tage im Voraus im internen HR-Portal eingereicht und mit einem Meldezettel nachgewiesen werden.

Abschnitt 4.3 Weiterbildung und Zertifizierungen: Für fachliche Weiterbildungen in den Bereichen Software Engineering, Cloud und Künstliche Intelligenz stehen jedem Teammitglied jährlich bis zu fünf bezahlte Bildungstage zur Verfügung.
`;

const chunks = chunkDocument(sampleHrPolicy, {
  maxChunkChars: 260,
  overlapChars: 45,
  sourceTitle: "HR-Richtlinie_2026.pdf",
});

console.log(`Source length: ${sampleHrPolicy.trim().length} chars (~${estimateTokens(sampleHrPolicy)} tokens)`);
console.log(`Generated ${chunks.length} overlapping RAG chunks:\n`);
console.log(buildGroundedContext(chunks));
