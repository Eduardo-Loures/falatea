// Menu mobile
const menuBtn = document.querySelector('.menu-btn');
const menu = document.getElementById('menu');

menuBtn.addEventListener('click', () => {
  const aberto = menu.classList.toggle('aberto');
  menuBtn.setAttribute('aria-expanded', aberto);
});
menu.addEventListener('click', (e) => {
  if (e.target.tagName === 'A') {
    menu.classList.remove('aberto');
    menuBtn.setAttribute('aria-expanded', false);
  }
});

// Prancha de demonstração (mesmas 6 categorias e os mesmos 38 botões do app).
// Os tons são mais escuros que os do app para o texto branco ter contraste.
const CATEGORIAS = {
  'Núcleo': { cor: '#f9a825', texto: '#000', itens: ['eu', 'voce', 'quero', 'mais', 'nao', 'sim', 'ajuda', 'pare', 'acabou', 'gosto', 'isso', 'ir'] },
  'Pessoas': { cor: '#ef6c00', itens: ['mamae', 'papai', 'vovo', 'professor', 'amigo'] },
  'Necessidades': { cor: '#2e7d32', itens: ['comer', 'beber', 'dormir', 'banheiro', 'dor', 'cansado'] },
  'Sentimentos': { cor: '#d81b60', itens: ['feliz', 'triste', 'nervoso', 'medo'] },
  'Coisas e lugares': { cor: '#1e88e5', itens: ['agua', 'leite', 'brinquedo', 'bola', 'casa', 'escola'] },
  'Social': { cor: '#8e24aa', itens: ['oi', 'tchau', 'obrigado', 'porfavor', 'desculpa'] },
};

// Nome exibido de cada pictograma (o arquivo não tem acento nem espaço)
const ROTULOS = {
  voce: 'você', pare: 'parar', mamae: 'mamãe', vovo: 'vovó', nervoso: 'com raiva',
  medo: 'com medo', agua: 'água', nao: 'não', porfavor: 'por favor',
};

const MAX_FRASE = 8;

const abas = document.querySelector('.abas');
const grade = document.querySelector('.grade');
const fraseItens = document.querySelector('.frase-itens');
const frase = [];

const temVoz = 'speechSynthesis' in window;
let vozPtBr = null;

if (temVoz) {
  const escolherVoz = () => {
    const vozes = speechSynthesis.getVoices();
    vozPtBr = vozes.find((v) => v.lang === 'pt-BR') ||
      vozes.find((v) => v.lang.startsWith('pt')) || null;
  };
  escolherVoz();
  speechSynthesis.addEventListener('voiceschanged', escolherVoz);
} else {
  document.querySelector('.aviso-voz').hidden = false;
}

function falar(texto) {
  if (!temVoz) return;
  speechSynthesis.cancel();
  const fala = new SpeechSynthesisUtterance(texto);
  fala.lang = 'pt-BR';
  if (vozPtBr) fala.voice = vozPtBr;
  fala.rate = 0.9;
  speechSynthesis.speak(fala);
}

const rotulo = (id) => ROTULOS[id] || id;

function renderAbas(ativa) {
  abas.innerHTML = '';
  for (const [nome, { cor, texto }] of Object.entries(CATEGORIAS)) {
    const aba = document.createElement('button');
    aba.className = 'aba';
    aba.role = 'tab';
    aba.textContent = nome;
    aba.style.setProperty('--c', cor);
    if (texto) aba.style.setProperty('--t', texto);
    aba.setAttribute('aria-selected', nome === ativa);
    aba.addEventListener('click', () => {
      renderAbas(nome);
      renderGrade(nome);
    });
    abas.appendChild(aba);
  }
}

function renderGrade(categoria) {
  const { cor, texto, itens } = CATEGORIAS[categoria];
  grade.innerHTML = '';
  for (const id of itens) {
    const botao = document.createElement('button');
    botao.className = 'picto';
    botao.style.setProperty('--c', cor);
    if (texto) botao.style.setProperty('--t', texto);
    botao.innerHTML = `<img src="img/picto/${id}.webp" alt="" width="200" height="200"><span>${rotulo(id)}</span>`;
    botao.addEventListener('click', () => adicionar(id, cor, texto));
    grade.appendChild(botao);
  }
}

function renderFrase() {
  fraseItens.innerHTML = '';
  if (frase.length === 0) {
    fraseItens.innerHTML = '<span class="frase-vazia">Toque nos pictogramas abaixo…</span>';
    return;
  }
  for (const { id, cor, texto } of frase) {
    const item = document.createElement('div');
    item.className = 'frase-item';
    item.style.setProperty('--c', cor);
    if (texto) item.style.setProperty('--t', texto);
    item.innerHTML = `<img src="img/picto/${id}.webp" alt=""><span>${rotulo(id)}</span>`;
    fraseItens.appendChild(item);
  }
  fraseItens.scrollLeft = fraseItens.scrollWidth;
}

function adicionar(id, cor, texto) {
  falar(rotulo(id));
  if (frase.length >= MAX_FRASE) return;
  frase.push({ id, cor, texto });
  renderFrase();
}

document.querySelector('.frase-acoes').addEventListener('click', (e) => {
  const acao = e.target.closest('[data-acao]')?.dataset.acao;
  if (acao === 'apagar') frase.pop();
  if (acao === 'limpar') frase.length = 0;
  if (acao === 'falar' && frase.length) {
    falar(frase.map((p) => rotulo(p.id)).join(' '));
    fraseItens.querySelectorAll('.frase-item').forEach((el, i) => {
      el.classList.remove('falando');
      setTimeout(() => el.classList.add('falando'), i * 120);
    });
    return;
  }
  renderFrase();
});

renderAbas('Ações');
renderGrade('Ações');
