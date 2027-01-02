import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {test} from 'node:test';
import vm from 'node:vm';

// Exercita o mesmo modelo da página, sem iniciar autenticação nem ler a escala real.
const html=readFileSync(new URL('../../escalas.html',import.meta.url),'utf8');
const codigo=html.match(/<script>([\s\S]*?)<\/script>/)[1].split('(async()=>{AUTH=')[0];
const tela=vm.createContext({SirFisherDOM:{escapeHTML:String},SirFisherSupabase:{}});
vm.runInContext(codigo,tela);
const antigo={entrada_min:500,saida_min:1088,intervalo_inicio_min:755,intervalo_fim_min:815};

test('Um turno legado passa a 8h24 uma única vez',()=>{
  const t=tela.ajustaTurno(antigo);
  assert.equal(t.entrada_min,508);
  assert.equal(t.saida_min,1080);
  assert.equal(t.intervalo_inicio_min,755);
  assert.equal(t.intervalo_fim_min,823);
  assert.equal(t.horas_trabalhadas*5,42);
  assert.deepEqual(tela.ajustaTurno(t),t);
  assert.equal(tela.presente(t,822),false);
  assert.equal(tela.presente(t,823),true);
});

test('A pausa respeita a margem nas duas pontas e a virada da meia-noite',()=>{
  const cedo=tela.ajustaTurno({...antigo,intervalo_inicio_min:590,intervalo_fim_min:650});
  assert.equal(cedo.intervalo_inicio_min-cedo.entrada_min,90);
  const tarde=tela.ajustaTurno({...antigo,intervalo_inicio_min:938,intervalo_fim_min:998});
  assert.equal(tarde.saida_min-tarde.intervalo_fim_min,90);
  const noite=tela.ajustaTurno({entrada_min:930,saida_min:1518,intervalo_inicio_min:1170,intervalo_fim_min:1230});
  assert.equal(tela.hhmm(noite.saida_min),'01:10');
  assert.equal(noite.horas_trabalhadas*5,42);
});

test('Folga, turno sem pausa e intervalo diferente de uma hora conservam o cadastro',()=>{
  assert.equal(tela.ajustaTurno({folga:true}).horas_trabalhadas,0);
  assert.equal(tela.ajustaTurno({entrada_min:600,saida_min:840}).horas_trabalhadas,4);
  const especial=tela.ajustaTurno({...antigo,intervalo_fim_min:845});
  assert.equal(especial.entrada_min,antigo.entrada_min);
  assert.equal(especial.intervalo_fim_min,845);
});

test('O limite de 42h na tela não altera a carga anterior ao salvar outros campos',()=>{
  const p={carga_semanal_horas:'44.00'};
  assert.equal(tela.cargaDe(p),42);
  assert.equal(tela.cargaParaSalvar(p,42),44);
  assert.equal(tela.cargaParaSalvar(p,40),40);
  assert.equal(tela.cargaParaSalvar(null,42),42);
  assert.equal(tela.cargaDe({carga_semanal_horas:36}),36);
  assert.equal(tela.horas(41.999), '42h');
});
