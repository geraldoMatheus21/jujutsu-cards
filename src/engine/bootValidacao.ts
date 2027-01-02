import{validarTudo}from'../data/loader';
export function validarBoot(){const r=validarTudo();if(!r.ok)console.warn('[boot] erros:',r.erros);return r}
