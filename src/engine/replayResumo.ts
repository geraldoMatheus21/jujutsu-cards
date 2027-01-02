import type { SnapshotReplay } from './replaySnapshot';
export function resumoSnapshot(s: SnapshotReplay): string {
  return 'T' + s.turno + ' · alma ' + s.alma.p1 + '/' + s.alma.p2 + ' · mov ' + s.pontos_movimento;
}
