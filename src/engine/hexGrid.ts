export interface Hex { q: number; r: number }
export const HEX_DIRS: readonly Hex[] = [
  { q: 1, r: 0 }, { q: 1, r: -1 }, { q: 0, r: -1 },
  { q: -1, r: 0 }, { q: -1, r: 1 }, { q: 0, r: 1 },
];
export const hexKey = (h: Hex): string => `${h.q},${h.r}`;
export const hexToCube = (h: Hex): { x: number; y: number; z: number } => ({ x: h.q, y: -h.q - h.r, z: h.r });
export function hexDistance(a: Hex, b: Hex): number {
  const dq = a.q - b.q, dr = a.r - b.r;
  return (Math.abs(dq) + Math.abs(dq + dr) + Math.abs(dr)) / 2;
}
export function hexNeighbors(h: Hex): Hex[] { return HEX_DIRS.map((d) => ({ q: h.q + d.q, r: h.r + d.r })); }
export function hexRing(center: Hex, radius: number): Hex[] {
  if (radius <= 0) return [{ ...center }];
  const out: Hex[] = [];
  let cur: Hex = { q: center.q + HEX_DIRS[4].q * radius, r: center.r + HEX_DIRS[4].r * radius };
  for (let i = 0; i < 6; i++) for (let j = 0; j < radius; j++) { out.push(cur); cur = { q: cur.q + HEX_DIRS[i].q, r: cur.r + HEX_DIRS[i].r }; }
  return out;
}
export function hexInRange(a: Hex, b: Hex, range: number): boolean { return hexDistance(a, b) <= range; }
function cubeRound(x: number, y: number, z: number): Hex {
  let rx = Math.round(x), ry = Math.round(y), rz = Math.round(z);
  const dx = Math.abs(rx - x), dy = Math.abs(ry - y), dz = Math.abs(rz - z);
  if (dx > dy && dx > dz) rx = -ry - rz; else if (dy > dz) ry = -rx - rz; else rz = -rx - ry;
  return { q: rx, r: rz };
}
export function hexLine(a: Hex, b: Hex): Hex[] {
  const n = hexDistance(a, b); const out: Hex[] = [];
  for (let i = 0; i <= n; i++) { const t = n === 0 ? 0 : i / n;
    out.push(cubeRound(a.q + (b.q - a.q) * t, (-a.q - a.r) + ((-b.q - b.r) - (-a.q - a.r)) * t, a.r + (b.r - a.r) * t)); }
  return out;
}
export function hexToPixel(h: Hex, size: number): { x: number; y: number } { return { x: size * Math.sqrt(3) * (h.q + h.r / 2), y: size * 1.5 * h.r }; }
export function hexClamp(h: Hex, radius: number): Hex {
  if (hexDistance(h, { q: 0, r: 0 }) <= radius) return h;
  const c = cubeRound(h.q, -h.q - h.r, h.r); let x = c.q, z = c.r, y = -x - z;
  const m = Math.max(Math.abs(x), Math.abs(y), Math.abs(z));
  if (m > radius) { x = Math.round((x * radius) / m); z = Math.round((z * radius) / m); }
  return { q: x, r: z };
}

export function barreiraBloqueia(nivel: number): boolean { return nivel >= 3; }
export function hexLoS(a: Hex, b: Hex, bloqueados: Set<string>): boolean {
  return hexLine(a, b).every((h) => hexKey(h) === hexKey(a) || hexKey(h) === hexKey(b) || !bloqueados.has(hexKey(h)));
}
export function deslocarHex(h: Hex, dir: Hex, casas: number, radius = 5): Hex { return hexClamp({ q: h.q + dir.q * casas, r: h.r + dir.r * casas }, radius); }

export function emAlcanceHex(a: Hex, b: Hex, alcance: string): boolean {
  const d = hexDistance(a, b);
  if (alcance === 'corpo-a-corpo') return d <= 1;
  if (alcance === 'curta') return d <= 2;
  if (alcance === 'media') return d <= 5;
  if (alcance === 'longa') return d <= 12;
  return false;
}

export function hexOcupavel(h: Hex, ocupados: Set<string>): boolean { return !ocupados.has(hexKey(h)); }
export function primeiroLivre(livre: Hex[], ocupados: Set<string>): Hex | null { return livre.find((h) => hexOcupavel(h, ocupados)) ?? null; }
export function bonusFlanco(alvo: Hex, atacantes: Hex[]): number { const adj = atacantes.filter((a) => hexDistance(a, alvo) === 1).length; return adj >= 2 ? 1 : 0; }
export type TerrenoHex = 'normal' | 'cobertura' | 'risco';
export function modificadorTerreno(t: TerrenoHex): number { return t === 'cobertura' ? -0.2 : t === 'risco' ? 0.2 : 0; }

export function hexFromPixel(x: number, y: number, size: number): Hex {
  const q = (Math.sqrt(3) / 3 * x - y / 3) / size;
  const r = (2 / 3 * y) / size;
  return cubeRound(q, -q - r, r);
}

// ============================================================
// Slots 24/26/28 — borda, POV, Cortina
// ============================================================
export function hexBorda(raio: number): Hex[] { return hexRing({ q: 0, r: 0 }, raio); }

export function hexBordaAleatorio(raio: number, rng: () => number = Math.random): Hex {
  const b = hexBorda(raio);
  return b[Math.floor(rng() * b.length)] ?? { q: 0, r: 0 };
}

export function dentroDoPov(observador: Hex, alvo: Hex, raio_visao: number, bloqueados: Set<string> = new Set()): boolean {
  return hexDistance(observador, alvo) <= raio_visao && hexLoS(observador, alvo, bloqueados);
}

export interface Cortina { centro: Hex; raio: number; ativa: boolean }
export function dentroDaCortina(c: Cortina, h: Hex): boolean { return c.ativa && hexDistance(c.centro, h) <= c.raio; }
export function cortinaOculta(c: Cortina | null | undefined, origem: Hex, destino: Hex): boolean {
  if (!c || !c.ativa) return false;
  return dentroDaCortina(c, origem) !== dentroDaCortina(c, destino);
}

export function assinaturaEaZero(nome: string): boolean { return nome.toLowerCase().includes('maki'); }
