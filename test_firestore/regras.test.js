// Verifica firestore.rules no emulador local. O prefixo "demo-" garante que
// nenhum dado saia desta máquina, mesmo com o Firebase CLI logado.
const { test, before, after, beforeEach } = require('node:test');
const assert = require('node:assert');
const { readFileSync } = require('node:fs');
const {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} = require('@firebase/rules-unit-testing');
const {
  doc,
  getDoc,
  setDoc,
  deleteDoc,
  collection,
  getDocs,
} = require('firebase/firestore');

let ambiente;

const ANA = 'ana';
const BIA = 'bia';

const caminhos = {
  usuario: (uid) => `usuarios/${uid}`,
  perfil: (uid) => `usuarios/${uid}/perfis/p1`,
  categoria: (uid) => `usuarios/${uid}/perfis/p1/categorias/Comida`,
};

before(async () => {
  ambiente = await initializeTestEnvironment({
    projectId: 'demo-falatea',
    firestore: {
      rules: readFileSync('../firestore.rules', 'utf8'),
      host: '127.0.0.1',
      port: 8181,
    },
  });
});

after(() => ambiente.cleanup());

beforeEach(async () => {
  await ambiente.clearFirestore();
  await ambiente.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    for (const uid of [ANA, BIA]) {
      for (const caminho of Object.values(caminhos)) {
        await setDoc(doc(db, caminho(uid)), { dono: uid });
      }
    }
    await setDoc(doc(db, 'publico/qualquer'), { x: 1 });
  });
});

const dbDe = (uid) => ambiente.authenticatedContext(uid).firestore();
const dbAnonimo = () => ambiente.unauthenticatedContext().firestore();

for (const [nome, caminho] of Object.entries(caminhos)) {
  test(`${nome}: o dono pode ler`, async () => {
    await assertSucceeds(getDoc(doc(dbDe(ANA), caminho(ANA))));
  });

  test(`${nome}: o dono pode criar e alterar`, async () => {
    await assertSucceeds(setDoc(doc(dbDe(ANA), caminho(ANA)), { novo: true }));
  });

  test(`${nome}: o dono pode apagar`, async () => {
    await assertSucceeds(deleteDoc(doc(dbDe(ANA), caminho(ANA))));
  });

  test(`${nome}: outra conta não pode ler`, async () => {
    await assertFails(getDoc(doc(dbDe(BIA), caminho(ANA))));
  });

  test(`${nome}: outra conta não pode alterar`, async () => {
    await assertFails(setDoc(doc(dbDe(BIA), caminho(ANA)), { invasao: true }));
  });

  test(`${nome}: outra conta não pode apagar`, async () => {
    await assertFails(deleteDoc(doc(dbDe(BIA), caminho(ANA))));
  });

  test(`${nome}: sem login não pode ler`, async () => {
    await assertFails(getDoc(doc(dbAnonimo(), caminho(ANA))));
  });

  test(`${nome}: sem login não pode alterar`, async () => {
    await assertFails(setDoc(doc(dbAnonimo(), caminho(ANA)), { invasao: true }));
  });
}

test('listar os perfis da própria conta é permitido', async () => {
  await assertSucceeds(
    getDocs(collection(dbDe(ANA), `usuarios/${ANA}/perfis`)),
  );
});

test('listar os perfis de outra conta é negado', async () => {
  await assertFails(getDocs(collection(dbDe(BIA), `usuarios/${ANA}/perfis`)));
});

test('listar todos os usuários é negado', async () => {
  await assertFails(getDocs(collection(dbDe(ANA), 'usuarios')));
});

test('coleção não prevista é negada, mesmo com login', async () => {
  await assertFails(getDoc(doc(dbDe(ANA), 'publico/qualquer')));
  await assertFails(setDoc(doc(dbDe(ANA), 'publico/novo'), { x: 1 }));
});

test('subcoleção não prevista é negada, mesmo para o dono', async () => {
  await assertFails(
    setDoc(doc(dbDe(ANA), `usuarios/${ANA}/segredos/x`), { x: 1 }),
  );
});

test('SDK recusa categoria com barra no nome (caminho inválido)', () => {
  // Reproduz o caminho montado por PerfilService para "Comida/Bebida"
  assert.throws(
    () =>
      doc(dbDe(ANA), `usuarios/${ANA}/perfis/p1/categorias/Comida/Bebida`),
    /even number of segments|Invalid document reference/,
  );
});
