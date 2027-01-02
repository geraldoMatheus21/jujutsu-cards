export function probKokusenDe(atributo: number): number { return Math.max(0, Math.min(1, atributo / 20)); }
export function rolarKokusen(prob: number, rng: () => number = Math.random): boolean { return rng() < prob; }
