// Luau -> Lua 5.2-ish preprocessing then parse. Usage: node check.js file...
const fs=require('fs'); const lp=require('luaparse');
function pre(src){
  // contenu des chaînes longues [=[ ... ]=] neutralisé (ne pas réécrire du texte)
  src=src.replace(/\[(=*)\[[\s\S]*?\]\1\]/g,'""');
  // compound assignment: lvalue op= expr  -> lvalue = lvalue op (expr) ; handle per line (statement until end of line)
  // inline compound after 'then'/'do'/';'
  src=src.replace(/\bcontinue\b(?=\s*(end|\n|;|$|else|elseif))/g,'do end');
  src=src.replace(/\/\//g,'/');
  src=src.replace(/\\u\{/g,'u{');
  // generic compound assignment anywhere (statement-level): ident-ish lvalue followed by op= ; stop at ';' or ' end' or newline
  src=src.replace(/([A-Za-z_][\w.]*(?:\[[^\]\n]*\])*)\s+(\+|-|\*|\/|\.\.|%)=\s+([^;\n]+?)(?=\s*(;|--|\breturn\b|\bend\b|\belse\b|\belseif\b|$))/gm,(m,lv,op,rest)=>`${lv} = ${lv} ${op} (${rest})`);
  return src;
}
let bad=0;
for(const f of process.argv.slice(2)){
  const s=pre(fs.readFileSync(f,'utf8'));
  try{ lp.parse(s,{luaVersion:'5.2',comments:false,locations:false}); console.log('OK  ',f);}
  catch(e){ bad++; console.log('FAIL',f,e.message); }
}
process.exit(bad?1:0);
