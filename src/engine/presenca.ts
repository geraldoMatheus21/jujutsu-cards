export function msgPresenca(nomeQuem: string, nomeAlvo: string): string { return nomeQuem + ' sentiu a presença de ' + nomeAlvo + '.'; }
export function mudouPresenca(antes: boolean, agora: boolean): boolean { return !antes && agora; }
