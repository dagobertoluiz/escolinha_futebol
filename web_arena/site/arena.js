/* Páginas públicas da Arena em HTML leve.
 * Os dados que o professor edita no painel (preços, horários, WhatsApp,
 * Instagram, bio, depoimentos publicados) vêm do Supabase pela API REST,
 * com a mesma regra de leitura pública do app. Sem internet, usa a última
 * cópia salva no aparelho.
 * Analogia: o HTML é a vitrine pronta; este script só troca as etiquetas
 * de preço e de horário quando chegam os dados do painel. */
(function () {
  'use strict';
  var IC = /*ICONES*/ {};
  var A = window.ARENA || {};
  var corpo = document.body;
  var pagina = corpo.getAttribute('data-pagina'); // inicio | jiu_jitsu | funcional
  var ROTULO = { jiu_jitsu: 'Jiu-Jitsu', funcional: 'Funcional' };
  var nomePagina = pagina === 'inicio' ? 'Início' : ROTULO[pagina];
  var DIAS = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
  var CACHE = 'arena_publico_cache_v1';
  var PADRAO = {
    nome_professor: 'Prof. Fábio Peixoto',
    whatsapp_professor: '',
    instagram: '',
    facebook: '',
    youtube: '',
    local: 'Arena coberta — Condomínio Flor do Ananin, Ananindeua/PA',
    sobre: 'Aulas de Jiu-Jitsu e Treinamento Funcional dentro do condomínio, para crianças e adultos, com acompanhamento de perto do professor.',
    bio_professor: 'Professor de Jiu-Jitsu e de treinamento funcional, dá aulas na arena coberta do condomínio para crianças e adultos. Cada aluno é acompanhado de perto: presença, evolução e graduação ficam registradas.',
    preco_jiu_jitsu: 0, preco_funcional: 0, preco_combo: 0
  };

  function track(nome, p) {
    try { if (window.arenaTrack) window.arenaTrack(nome, p || {}); } catch (e) { /* sem analytics */ }
  }
  function $$(sel, raiz) { return Array.prototype.slice.call((raiz || document).querySelectorAll(sel)); }
  function icone(nome, cls) {
    var s = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
    s.setAttribute('viewBox', '0 0 24 24');
    s.setAttribute('class', 'ic' + (cls ? ' ' + cls : ''));
    s.setAttribute('aria-hidden', 'true');
    s.innerHTML = IC[nome] || ''; // caminhos fixos deste arquivo, nunca dados do banco
    return s;
  }
  function el(tag, cls, texto) {
    var e = document.createElement(tag);
    if (cls) e.className = cls;
    if (texto != null) e.textContent = texto;
    return e;
  }
  function texto(sel, valor) { $$(sel).forEach(function (e) { e.textContent = valor; }); }

  // ------------------------------------------------------------ formatos
  function digitos(s) { return String(s || '').replace(/\D/g, ''); }
  function telefoneVisivel(bruto) {
    var d = digitos(bruto);
    if (d.indexOf('55') === 0 && d.length >= 12) d = d.slice(2);
    if (d.length === 11) return '(' + d.slice(0, 2) + ') ' + d.slice(2, 3) + ' ' + d.slice(3, 7) + '-' + d.slice(7);
    if (d.length === 10) return '(' + d.slice(0, 2) + ') ' + d.slice(2, 6) + '-' + d.slice(6);
    return bruto;
  }
  function moeda(v) {
    var inteiro = Math.trunc(v);
    var cent = String(Math.round((v - inteiro) * 100)).padStart(2, '0');
    return 'R$ ' + String(inteiro).replace(/\B(?=(\d{3})+(?!\d))/g, '.') + ',' + cent;
  }
  function localCompleto(local) {
    return local.indexOf('Ananindeua') >= 0 ? local : local.trim() + ', Ananindeua/PA';
  }
  function linkWhats(fone, modalidade) {
    var assunto = modalidade ? 'a aula experimental de ' + ROTULO[modalidade] : 'as aulas de Jiu-Jitsu e Funcional';
    return 'https://wa.me/' + digitos(fone) + '?text=' + encodeURIComponent('Olá, prof. Fábio! Quero saber sobre ' + assunto + '.');
  }

  // ------------------------------------------------------------ dados
  function lerCache() {
    try {
      var v = localStorage.getItem(CACHE);
      if (v) return JSON.parse(v);
    } catch (e) { /* sem cache */ }
    return null;
  }
  /** Sem Supabase configurado (teste local): usa os dados do app no aparelho. */
  function lerDadosDoApp() {
    try {
      var v = localStorage.getItem('flutter.arena_fabio_registros_v1');
      if (!v) return null;
      var o = JSON.parse(v);
      if (typeof o === 'string') o = JSON.parse(o);
      return Object.keys(o).map(function (k) { return o[k]; });
    } catch (e) { return null; }
  }

  function turma(t) {
    var r = {
      nome: t.nome || '', modalidade: t.modalidade === 'funcional' ? 'funcional' : 'jiu_jitsu',
      dias: (t.dias_semana || []).map(Number).sort(function (a, b) { return a - b; }),
      inicio: t.hora_inicio || '19:00', fim: t.hora_fim || '20:00',
      publico: t.publico || '', vagas: t.padrao ? null : (t.vagas == null ? 20 : t.vagas),
      ativa: t.ativa !== false, padrao: !!t.padrao
    };
    r.kids = (r.nome + ' ' + r.publico).toLowerCase().indexOf('kids') >= 0;
    r.idadePainel = t.padrao ? '' : r.publico.trim();
    // Jiu-Jitsu sem idade no painel: mostra a faixa da graduação (Kids 4 a 15, Adulto 16+).
    if (r.modalidade === 'jiu_jitsu' && !r.publico.trim()) r.publico = r.kids ? (A.idadeKids || '') : (A.idadeAdulto || '');
    r.diasTexto = r.dias.map(function (d) { return DIAS[d - 1]; }).join(' · ');
    var m = function (h) { var p = h.split(':'); return p.length === 2 ? (+p[0]) * 60 + (+p[1]) : NaN; };
    var dur = m(r.fim) - m(r.inicio);
    r.horario = r.inicio + ' às ' + r.fim + (dur > 0 ? ' (' + dur + ' min)' : '');
    r.vezes = r.dias.length ? r.dias.length + (r.dias.length === 1 ? ' vez' : ' vezes') + ' por semana' : '';
    return r;
  }

  function montar(linhas) {
    var vivos = (linhas || []).filter(function (l) { return l && !l.excluido && l.dados; });
    var ordem = { jiu_jitsu: 0, funcional: 1 };
    var turmas = vivos.filter(function (l) { return l.tipo === 'turma'; })
      .map(function (l) { return turma(l.dados); })
      .filter(function (t) { return t.ativa; })
      .sort(function (a, b) { return (ordem[a.modalidade] - ordem[b.modalidade]) || a.inicio.localeCompare(b.inicio); });
    // Turma ainda não cadastrada no painel usa a grade informada (window.ARENA.grade).
    // Jiu-Jitsu: Kids e Adulto contam separado; Funcional: qualquer turma do painel substitui.
    var doPainel = turmas.slice();
    (A.grade || []).forEach(function (g) {
      var p = turma(g);
      var tem = doPainel.some(function (t) {
        return t.modalidade === p.modalidade && (p.modalidade !== 'jiu_jitsu' || t.kids === p.kids);
      });
      if (!tem) turmas.push(p);
    });
    turmas.sort(function (a, b) { return (ordem[a.modalidade] - ordem[b.modalidade]) || a.inicio.localeCompare(b.inicio); });
    var cfg = {};
    var linhaCfg = vivos.filter(function (l) { return l.tipo === 'config'; })[0];
    Object.keys(PADRAO).forEach(function (k) {
      var v = linhaCfg && linhaCfg.dados[k];
      cfg[k] = v == null ? PADRAO[k] : v;
    });
    var depos = vivos.filter(function (l) { return l.tipo === 'depoimento' && l.dados.publicado === true; })
      .map(function (l) { return l.dados; })
      .sort(function (a, b) { return String(b.criado_em || '').localeCompare(String(a.criado_em || '')); });
    return { turmas: turmas, cfg: cfg, depos: depos };
  }

  // Aceita link completo (https://...), endereço sem https ou só o usuário.
  function urlRede(v, base) {
    v = String(v || '').trim();
    if (!v) return '';
    if (/^https?:\/\//i.test(v)) return v;
    if (/\.(com|be)\b/i.test(v)) return 'https://' + v.replace(/^\/+/, '');
    return base + v.replace(/^@/, '');
  }

  // ------------------------------------------------------------ desenho
  function aplicar(d) {
    var c = d.cfg;
    var fone = String(c.whatsapp_professor || '').trim();
    var local = String(c.local || PADRAO.local);
    var completo = localCompleto(local);
    texto('[data-cfg="nome"]', c.nome_professor);
    texto('[data-cfg="sobre"]', c.sobre);
    texto('[data-cfg="bio"]', c.bio_professor);
    texto('[data-cfg="local-curto"]', local.split('—').pop().trim());
    texto('[data-cfg="local"]', completo);
    var partes = c.nome_professor.replace(/^Prof\.?\s*/i, '').split(' ');
    texto('[data-cfg="nome-1"]', partes[0]);
    texto('[data-cfg="nome-2"]', partes.slice(1).join(' ') || partes[0]);
    $$('[data-mapa]').forEach(function (a) {
      a.href = 'https://www.google.com/maps/search/?api=1&query=' +
        encodeURIComponent(completo.replace('Arena coberta — ', ''));
    });
    $$('[data-so-fone]').forEach(function (e) { e.hidden = !fone; });
    if (fone) {
      texto('[data-fone]', telefoneVisivel(fone));
      $$('[data-ligar]').forEach(function (a) { a.href = 'tel:' + String(fone).replace(/[^0-9+]/g, ''); });
      $$('[data-wpp]').forEach(function (a) {
        a.href = linkWhats(fone, a.getAttribute('data-wpp-mod') || (pagina === 'inicio' ? '' : pagina));
      });
    }
    var insta = String(c.instagram || '').trim().replace(/^@/, '');
    $$('[data-insta]').forEach(function (a) {
      a.hidden = !insta;
      if (insta) { a.href = 'https://instagram.com/' + insta; a.textContent = '@' + insta; }
    });
    // Redes sociais: cada ícone só aparece se o professor preencheu o link no painel.
    var redes = {
      instagram: insta ? 'https://instagram.com/' + insta : '',
      facebook: urlRede(c.facebook, 'https://www.facebook.com/'),
      youtube: urlRede(c.youtube, 'https://www.youtube.com/@')
    };
    $$('[data-rede]').forEach(function (a) {
      var u = redes[a.getAttribute('data-rede')];
      a.hidden = !u;
      if (u) a.href = u;
    });
    $$('[data-redes]').forEach(function (box) { box.hidden = !box.querySelector('a:not([hidden])'); });
    var precos = { jiu_jitsu: c.preco_jiu_jitsu, funcional: c.preco_funcional, combo: c.preco_combo };
    $$('[data-preco]').forEach(function (e) {
      // A.precos === false: o professor prefere informar o valor no contato.
      var v = A.precos === false ? 0 : (Number(precos[e.getAttribute('data-preco')]) || 0);
      e.textContent = v > 0 ? moeda(v) : 'Consulte';
      var mes = e.nextElementSibling;
      if (mes && mes.hasAttribute('data-mes')) mes.hidden = !(v > 0);
    });
    horarios(d.turmas);
    programas(d.turmas);
    opcoesHorario(d.turmas);
    depoimentos(d.depos);
  }

  function cartaoTurma(t) {
    var card = el('li', 'cartao turma');
    var chip = el('span', 'chip' + (t.modalidade === 'funcional' ? ' fun' : ''));
    chip.appendChild(icone(t.modalidade === 'funcional' ? 'fitness_center' : 'sports_martial_arts'));
    chip.appendChild(document.createTextNode(ROTULO[t.modalidade]));
    card.appendChild(chip);
    card.appendChild(el('h3', 't', t.nome));
    card.appendChild(el('p', 'dias', t.diasTexto));
    card.appendChild(el('p', null, t.horario));
    if (t.publico) card.appendChild(el('p', 'p', t.publico));
    card.appendChild(el('p', 'v', t.vezes + (t.vagas != null ? ' · até ' + t.vagas + ' alunos' : '')));
    return card;
  }

  function horarios(turmas) {
    $$('[data-horarios]').forEach(function (lista) {
      var mod = lista.getAttribute('data-horarios');
      var ts = turmas.filter(function (t) { return mod === 'todas' || t.modalidade === mod; });
      lista.textContent = '';
      ts.forEach(function (t) { lista.appendChild(cartaoTurma(t)); });
      var vazio = lista.parentNode.querySelector('[data-vazio]');
      if (vazio) vazio.hidden = ts.length > 0;
    });
  }

  function programas(turmas) {
    var jj = turmas.filter(function (t) { return t.modalidade === 'jiu_jitsu'; });
    var idadesKids = [];
    $$('[data-prog]').forEach(function (bloco) {
      var kids = bloco.getAttribute('data-prog') === 'kids';
      var ts = jj.filter(function (t) { return t.kids === kids; });
      var idade = ts.map(function (t) { return t.publico.trim(); }).filter(Boolean);
      var eIdade = bloco.querySelector('[data-idade]');
      eIdade.hidden = !idade.length;
      eIdade.textContent = idade.join(' / ');
      var hs = bloco.querySelector('[data-hors]');
      hs.textContent = '';
      ts.forEach(function (t) { hs.appendChild(el('li', 'hor-jj', t.diasTexto + ' · ' + t.inicio)); });
    });
    jj.forEach(function (t) {
      if (t.kids && t.idadePainel && idadesKids.indexOf(t.idadePainel) < 0) idadesKids.push(t.idadePainel);
    });
    $$('[data-faq-idade]').forEach(function (p) {
      if (!p.hasAttribute('data-original')) p.setAttribute('data-original', p.textContent);
      p.textContent = idadesKids.length
        ? 'A turma Kids é para ' + idadesKids.join(' / ') + '. Na dúvida, chame o professor pelo formulário.'
        : p.getAttribute('data-original');
    });
  }

  /** Dia e horário da aula experimental: uma opção por turma e dia da modalidade escolhida. */
  var turmasForm = [];
  function opcoesHorario(turmas) {
    turmasForm = turmas;
    var f = document.getElementById('form-aula');
    if (!f) return;
    var mod = f.elements.modalidade.value;
    var sel = f.elements.horario;
    var antes = sel.value;
    while (sel.options.length > 1) sel.remove(1);
    turmas.filter(function (t) { return t.modalidade === mod; }).forEach(function (t) {
      t.dias.forEach(function (d) {
        var v = t.nome + ' — ' + DIAS[d - 1] + ', ' + t.inicio + ' às ' + t.fim;
        sel.add(new Option(v, v, false, v === antes));
      });
    });
    f.querySelector('[data-campo-horario]').hidden = sel.options.length < 2;
  }

  function depoimentos(depos) {
    $$('[data-depos]').forEach(function (sec) {
      var jj = sec.getAttribute('data-depos') === 'jj';
      var mod = pagina === 'inicio' ? null : pagina;
      var lista = depos.filter(function (d) { return !mod || !d.modalidade || d.modalidade === mod; })
        .slice(0, jj ? 4 : 6);
      sec.hidden = !lista.length;
      var alvo = sec.querySelector('[data-depos-lista]');
      alvo.textContent = '';
      lista.forEach(function (d) {
        var a = el(jj ? 'article' : 'li', jj ? null : 'cartao depo');
        a.appendChild(icone('format_quote'));
        a.appendChild(el('p', null, d.texto || ''));
        a.appendChild(el('b', null, d.nome || ''));
        if (d.descricao) a.appendChild(el('small', null, d.descricao));
        alvo.appendChild(a);
      });
    });
  }

  function carregar() {
    if (A.url && A.key) {
      aplicar(montar(lerCache() || [])); // sem cache: só a grade padrão e os textos fixos
      fetch(A.url + '/rest/v1/arena_registros?select=id,tipo,dados,excluido&tipo=in.(turma,config,depoimento)&excluido=eq.false', {
        headers: { apikey: A.key, Authorization: 'Bearer ' + A.key }
      }).then(function (r) { if (!r.ok) throw new Error(r.status); return r.json(); })
        .then(function (linhas) {
          try { localStorage.setItem(CACHE, JSON.stringify(linhas)); } catch (e) { /* cheio */ }
          aplicar(montar(linhas));
        })
        .catch(function () { /* sem internet: fica o que já está na tela */ });
    } else {
      aplicar(montar(lerDadosDoApp() || []));
    }
  }

  // ------------------------------------------------------------ cliques medidos
  document.addEventListener('click', function (e) {
    var a = e.target.closest && e.target.closest('[data-agendar],[data-plano],[data-wpp],[data-ligar],[data-mapa],[data-rede]');
    if (!a) return;
    if (a.hasAttribute('data-agendar')) track('agendar_aula_click', { pagina: nomePagina });
    else if (a.hasAttribute('data-plano')) { track('plano_click', { plano: a.getAttribute('data-plano'), pagina: nomePagina }); escolherPlano(a.getAttribute('data-plano')); }
    else if (a.hasAttribute('data-wpp')) track('whatsapp_click', { origem: a.getAttribute('data-wpp'), pagina: nomePagina });
    else if (a.hasAttribute('data-ligar')) track('ligar_click');
    else if (a.hasAttribute('data-mapa')) track('mapa_click');
    else if (a.hasAttribute('data-rede')) track('rede_social_click', { rede: a.getAttribute('data-rede'), pagina: nomePagina });
  });

  // ------------------------------------------------------------ formulário
  var form = document.getElementById('form-aula');
  /** "Quero este plano": deixa plano e modalidade já marcados no formulário. */
  function escolherPlano(plano) {
    if (!form) return;
    var mod = { 'Jiu-Jitsu': 'jiu_jitsu', 'Funcional': 'funcional' }[plano];
    if (mod) $$('input[name="modalidade"]', form).forEach(function (r) { r.checked = r.value === mod; });
    form.elements.plano.value = plano;
    var nota = form.querySelector('[data-plano-esc]');
    nota.querySelector('b').textContent = plano;
    nota.hidden = false;
    opcoesHorario(turmasForm);
  }
  if (form) {
    $$('input[name="modalidade"]', form).forEach(function (r) {
      r.addEventListener('change', function () { opcoesHorario(turmasForm); });
    });
    var erroCampo = function (nome, msg) {
      var input = form.elements[nome];
      var em = form.querySelector('[data-erro="' + nome + '"]');
      input.setAttribute('aria-invalid', msg ? 'true' : 'false');
      em.textContent = msg || '';
      em.hidden = !msg;
      return !msg;
    };
    form.addEventListener('submit', function (e) {
      e.preventDefault();
      var nome = form.elements.nome.value.trim();
      var whats = form.elements.whatsapp.value.trim();
      // Os campos extras vão juntos no texto do interessado, como o painel já mostra.
      var idade = form.elements.idade.value.trim();
      var obs = [
        form.elements.plano.value ? 'Plano: ' + form.elements.plano.value : '',
        idade ? 'Idade: ' + idade + ' anos' : '',
        form.elements.horario.value ? 'Experimental: ' + form.elements.horario.value : '',
        form.elements.obs.value.trim()
      ].filter(Boolean).join(' · ');
      var mod = form.elements.modalidade.value || 'jiu_jitsu';
      var ok1 = erroCampo('nome', nome.length < 2 ? 'Informe seu nome' : '');
      var ok2 = erroCampo('whatsapp', digitos(whats).length < 10 ? 'Informe um WhatsApp com DDD' : '');
      if (!ok1) { form.elements.nome.focus(); return; }
      if (!ok2) { form.elements.whatsapp.focus(); return; }
      var botao = form.querySelector('.enviar');
      var aviso = form.querySelector('.erro');
      aviso.hidden = true;
      botao.disabled = true;
      botao.textContent = 'Enviando...';
      var agora = new Date();
      var id = 'lead_' + (agora.getTime() * 1000) + '_' + Math.floor(Math.random() * 9999);
      var p2 = function (n, t) { return String(n).padStart(t || 2, '0'); };
      var criado = agora.getFullYear() + '-' + p2(agora.getMonth() + 1) + '-' + p2(agora.getDate()) + 'T' +
        p2(agora.getHours()) + ':' + p2(agora.getMinutes()) + ':' + p2(agora.getSeconds()) + '.' + p2(agora.getMilliseconds(), 3);
      var linha = {
        id: id, tipo: 'lead', excluido: false, atualizado_em: agora.toISOString(),
        dados: { id: id, nome: nome, whatsapp: whats, modalidade: mod, idade_ou_obs: obs, criado_em: criado, status: 'novo' }
      };
      var envio = A.url && A.key
        ? fetch(A.url + '/rest/v1/arena_registros', {
          method: 'POST',
          headers: { apikey: A.key, Authorization: 'Bearer ' + A.key, 'Content-Type': 'application/json', Prefer: 'return=minimal' },
          body: JSON.stringify(linha)
        }).then(function (r) { if (!r.ok) throw new Error(r.status); })
        : Promise.resolve(); // teste local sem nuvem
      envio.then(function () {
        track('generate_lead', { modalidade: ROTULO[mod] });
        var ok = document.getElementById('form-ok');
        form.hidden = true;
        ok.hidden = false;
        ok.focus();
      }).catch(function () {
        aviso.hidden = false;
        botao.disabled = false;
        botao.textContent = 'Quero minha aula experimental';
      });
    });
  }

  // ------------------------------------------------------------ carrossel do topo
  var car = document.querySelector('.car');
  if (car) {
    var figs = $$('figure', car);
    var barras = $$('.barras button', car);
    var pausa = car.querySelector('.pausa');
    var setas = $$('.seta:not(.pausa)', car);
    var parado = false;
    var leg = car.querySelector('.leg');
    var total = figs.length;
    var atual = 0;
    var relogio = null;
    var TEMPO = 7000; // 7 s por foto (o mesmo tempo das animações no CSS)
    // Ordem aleatória sem repetir: embaralha as fotos e só repete depois de mostrar todas.
    var fila = [];
    var sortear = function () {
      if (!fila.length) {
        for (var k = 0; k < total; k++) if (k !== atual) fila.push(k);
        for (var j = fila.length - 1; j > 0; j--) {
          var r = Math.floor(Math.random() * (j + 1));
          var t = fila[j]; fila[j] = fila[r]; fila[r] = t;
        }
      }
      return fila.shift();
    };
    var carregarFoto = function (f) {
      var img = f.querySelector('img');
      if (img.getAttribute('data-srcset')) {
        img.setAttribute('sizes', img.getAttribute('data-sizes'));
        img.setAttribute('srcset', img.getAttribute('data-srcset'));
        img.removeAttribute('data-srcset');
      }
    };
    // O tempo nunca para (nem com o mouse em cima): troca sozinha a cada 7 s, em ordem
    // aleatória; setas e barrinhas continuam indo para a foto anterior/seguinte/escolhida.
    var ir = function (n) {
      n = (n + total) % total;
      carregarFoto(figs[n]);
      figs[atual].classList.remove('on');
      figs[n].classList.add('on');
      barras.forEach(function (b, i) {
        b.classList.remove('on');
        b.classList.toggle('feita', i < n);
        b.setAttribute('aria-current', i === n ? 'true' : 'false');
      });
      void barras[n].offsetWidth; // reinicia a animação da barrinha
      barras[n].classList.add('on');
      var f = figs[n];
      leg.querySelector('small').textContent = 'POSIÇÃO ' + (n + 1) + '/' + total;
      leg.querySelector('strong').textContent = f.getAttribute('data-nome');
      leg.querySelector('span').textContent = f.getAttribute('data-desc');
      atual = n;
      clearTimeout(relogio);
      if (!parado) relogio = setTimeout(function () { ir(sortear()); }, TEMPO);
    };
    // Pausa só quando a pessoa pede (botão); o mouse em cima não para a troca.
    pausa.addEventListener('click', function () {
      parado = !parado;
      car.classList.toggle('parado', parado);
      pausa.setAttribute('aria-pressed', String(parado));
      pausa.setAttribute('aria-label', parado ? 'Continuar apresentação' : 'Pausar apresentação');
      if (parado) clearTimeout(relogio); else ir(atual);
    });
    setas[0].addEventListener('click', function () { ir(atual - 1); });
    setas[1].addEventListener('click', function () { ir(atual + 1); });
    barras.forEach(function (b, i) { b.addEventListener('click', function () { ir(i); }); });
    relogio = setTimeout(function () { ir(sortear()); }, TEMPO);
    // Depois que a página carregou, busca as outras fotos sem pressa.
    window.addEventListener('load', function () {
      setTimeout(function () { figs.slice(1).forEach(carregarFoto); }, 3000);
    });
  }

  // ------------------------------------------------------------ Google Analytics (depois de carregar)
  if (A.ga) {
    window.addEventListener('load', function () {
      setTimeout(function () {
        var s = document.createElement('script');
        s.async = true;
        s.src = 'https://www.googletagmanager.com/gtag/js?id=' + encodeURIComponent(A.ga);
        document.head.appendChild(s);
      }, 1500);
    });
  }

  carregar();
})();
