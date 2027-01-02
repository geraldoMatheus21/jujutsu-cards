import{getTodasFichas,validarTudo,validarAtributosDasFichas}from'../data/loader';
export function auditarTudo(){const b=validarTudo();const erros=[...b.erros,...validarAtributosDasFichas()];if(getTodasFichas().length<22)erros.push('fichas<22');return{ok:erros.length===0,erros}}
