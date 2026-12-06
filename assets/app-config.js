(function () {
  'use strict';

  const fallback = Object.freeze({ nome: 'Painel', subtitulo: 'Painel de Gestão' });
  const CACHE_KEY = 'finance_panel_config_v1';
  const CACHE_TTL_MS = 5 * 60 * 1000;
  const settingsFallback = Object.freeze({
    unidade: 'PRINCIPAL',
    unidadeCodigo: 'PRINCIPAL',
    alerta_cmv_vermelho: 38,
    alerta_pessoal_vermelho: 30,
    meta_proxima_perc: 90,
    meta_atingida_perc: 100,
    concentracao_fornecedor_ambar: 60,
    concentracao_fornecedor_vermelho: 66,
    vazamento_novo_valor: 3000,
    vazamento_aumento_perc: 35,
    vazamento_excesso_valor: 1500,
    vazamento_meses_base: 2,
    fornecedor_meses_historico: 6,
    fornecedor_recorrencia_presenca_perc: 60,
    fornecedor_recorrencia_min_meses: 2,
    caixa_saldo_minimo: 100000,
    caixa_dias_critico: 30,
    caixa_dias_atencao: 60,
    caixa_horizonte_dias: 90,
    carga_dias_em_dia: 2,
    carga_dias_atencao: 5,
    sangria_dias_recentes: 14,
    conta_recorrente_alerta_dias: 5,
    conciliacao_tolerancia_valor: 0.01,
    conciliacao_janela_dias: 5,
    estorno_forte_minutos: 60,
    dre_cmv_referencia_min: 28,
    dre_cmv_referencia_max: 35,
    dre_pessoal_referencia_min: 25,
    dre_pessoal_referencia_max: 35,
    dre_prime_cost_referencia_min: 55,
    dre_prime_cost_referencia_max: 65
  });
  let current = fallback;
  let settings = settingsFallback;
  let cachedAt = 0;
  // O nome so entra no cache depois de lido do servidor: o generico nunca e
  // guardado como se fosse o nome configurado.
  let empresaConfirmada = false;
  let geracao = 0;

  // Configuracao publica da empresa (sem dado financeiro): vale entre abas com
  // o mesmo TTL curto, para uma aba nova nao repetir as duas consultas.
  function cacheStore() {
    try { return window.localStorage; } catch (_error) { return null; }
  }

  function restoreCache() {
    try {
      const cached = JSON.parse(cacheStore()?.getItem(CACHE_KEY) || 'null');
      if (!cached || typeof cached !== 'object') return;
      const nome = String(cached.current?.nome || '').trim();
      const subtitulo = String(cached.current?.subtitulo || '').trim();
      if (nome && subtitulo) {
        current = Object.freeze({ nome, subtitulo });
        empresaConfirmada = true;
      }
      if (cached.settings && typeof cached.settings === 'object') {
        settings = Object.freeze(Object.assign({}, settingsFallback, cached.settings));
      }
      cachedAt = Number(cached.savedAt) || 0;
    } catch (_error) {
      // O armazenamento pode estar desabilitado; a configuracao remota segue normal.
    }
  }

  function saveCache() {
    try {
      cachedAt = Date.now();
      cacheStore()?.setItem(CACHE_KEY, JSON.stringify({
        savedAt: cachedAt,
        current: empresaConfirmada ? current : null,
        settings
      }));
    } catch (_error) {
      // Cache e apenas uma otimizacao.
    }
  }

  restoreCache();

  function normalized(row) {
    const nome = String(row?.nome || '').trim();
    const subtitulo = String(row?.subtitulo || '').trim();
    return Object.freeze({
      nome: nome || fallback.nome,
      subtitulo: subtitulo || fallback.subtitulo
    });
  }

  function monogram(value) {
    const parts = String(value || '').trim().split(/\s+/).filter(Boolean);
    if (!parts.length) return 'P';
    if (parts.length === 1) return parts[0].slice(0, 2).toUpperCase();
    return (parts[0][0] + parts[parts.length - 1][0]).toUpperCase();
  }

  function apply() {
    document.querySelectorAll('[data-app-nome], header .brand h1').forEach((element) => {
      element.textContent = current.nome;
    });
    document.querySelectorAll('[data-app-subtitulo]').forEach((element) => {
      element.textContent = current.subtitulo;
    });
    document.querySelectorAll('[data-app-unidade]').forEach((element) => {
      element.textContent = settings.unidade;
    });
    document.querySelectorAll('.brand .mark').forEach((element) => {
      element.textContent = monogram(current.nome);
      element.setAttribute('aria-hidden', 'true');
    });
    const separator = document.title.indexOf(' · ');
    document.title = current.nome + (separator >= 0 ? document.title.slice(separator) : '');
  }

  // Devolve o nome e os parametros lidos (null quando a consulta falha), sem
  // mexer no que a pagina ja esta usando.
  async function consultar(client) {
    const settled = await Promise.allSettled([
      client.rpc('app_configuracao_empresa'),
      client.rpc('app_configuracao_operacional')
    ]);
    const empresa = settled[0].status === 'fulfilled'
      ? settled[0].value
      : { data: null, error: settled[0].reason };
    const operacional = settled[1].status === 'fulfilled'
      ? settled[1].value
      : { data: null, error: settled[1].reason };
    const row = Array.isArray(empresa.data) ? empresa.data[0] : empresa.data;
    const op = Array.isArray(operacional.data) ? operacional.data[0] : operacional.data;
    let lidos = null;
    let unidade = null;
    if (!operacional.error && op) {
      const parametros = op.parametros && typeof op.parametros === 'object' ? op.parametros : {};
      unidade = Object.freeze({
        unidade: String(op.unidade_nome || settingsFallback.unidade).trim() || settingsFallback.unidade,
        unidadeCodigo: String(op.unidade_codigo || settingsFallback.unidadeCodigo).trim() || settingsFallback.unidadeCodigo
      });
      // Sem login com papel o servidor devolve parametros vazios
      // (20261206120100). Essa leitura vale so para o nome da unidade: os
      // valores padrao nunca sao guardados como se fossem os configurados.
      if (Object.keys(parametros).length) {
        lidos = Object.freeze(Object.assign({}, settingsFallback, parametros, unidade));
      }
    }
    return { empresa: !empresa.error && row ? normalized(row) : null, settings: lidos, unidade };
  }

  // Com o cache valido, a pagina segue com os valores guardados e a leitura
  // nova fica para a proxima pagina. Ela tambem abre cedo a conexao com o
  // Supabase, que costuma estar fria quando o painel fica alguns segundos
  // parado (logs da API, 21/10/2026).
  function revalidarParaProximaPagina(client) {
    const minhaGeracao = geracao;
    consultar(client).then((lido) => {
      // Uma recarga forcada (parametros salvos) vale mais que esta leitura.
      if (!lido.settings || minhaGeracao !== geracao) return;
      const empresa = lido.empresa || (empresaConfirmada ? current : null);
      try {
        cacheStore()?.setItem(CACHE_KEY, JSON.stringify({
          savedAt: Date.now(), current: empresa, settings: lido.settings
        }));
      } catch (_error) {
        // Cache e apenas uma otimizacao.
      }
    }).catch(() => {});
  }

  async function load(force) {
    const client = window.SirFisherSupabase;
    if (!force && cachedAt && Date.now() - cachedAt < CACHE_TTL_MS) {
      apply();
      if (client) revalidarParaProximaPagina(client);
      return current;
    }
    if (force) {
      geracao += 1;
      cachedAt = 0;
      try { cacheStore()?.removeItem(CACHE_KEY); } catch (_error) {}
    }
    if (client) {
      const lido = await consultar(client);
      if (lido.empresa) {
        current = lido.empresa;
        empresaConfirmada = true;
      }
      // Os parametros sao o que as paginas calculam; sem eles nada e guardado.
      // Uma falha so do nome nao pode mais obrigar toda pagina a repetir as
      // duas consultas (era o efeito do 403 corrigido em 20261021100000).
      if (lido.settings) {
        settings = lido.settings;
        saveCache();
      } else if (lido.unidade) {
        settings = Object.freeze(Object.assign({}, settings, lido.unidade));
      }
    }
    apply();
    return current;
  }

  const ready = load();
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', apply, { once: true });
  } else {
    apply();
  }

  window.SirFisherApp = Object.freeze({
    ready,
    current: () => current,
    settings: () => settings,
    monogram,
    number: (key, fallbackValue) => {
      const value = Number(settings[key]);
      return Number.isFinite(value) ? value : fallbackValue;
    },
    reload: () => load(true)
  });
})();
