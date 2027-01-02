/** Amplificação de Domínio — carta única, neutralização por nível (Cadastro). */
export interface AmplificacaoEstado { ativa: boolean; usada: boolean; grau: number }

export function podeAtivarAmplificacao(estado: AmplificacaoEstado): boolean { return !estado.usada && !estado.ativa; }

export function amplificacaoNeutraliza(grauUsuario: number, grauInimigo: number): boolean { return grauInimigo <= grauUsuario; }

export function bloqueiaTecnicaInata(e: AmplificacaoEstado): boolean { return e.ativa; }

export function permiteAtaqueFisico(_e: AmplificacaoEstado): boolean { return true; }
