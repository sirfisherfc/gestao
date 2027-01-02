import test from 'node:test';
import assert from 'node:assert/strict';
import { createTeknisa } from './teknisa.mjs';

const target = { organization: 1, branch: '0009', store: '0003' };
const tool = createTeknisa({ target, request: () => assert.fail('A conferência deve ser local.') });
const sale = '0000000007', closedAt = '01/03/2026 00:45:22', table = '0008';
const line = {
  LABELFILIAL: '0009 - Teste', LABELLOJA: '0003 - Loja', NRMESA: table + ' - Venda: ' + sale,
  DTVENDA: closedAt, NMPRODUTO: '123 - Água', QTPRODVEND: 1, VRUNITVEND: 5, VRTOTALITVENDA: 5,
  STATUS: 'Finalizado',
};
const payment = {
  CDFILIAL: target.branch, CDCAIXA: '001', NRSEQVENDA: sale, DTVENDA: closedAt,
  NMPRODUTO: 'Água', QTDEPROD: 1, VRUNITVEND: 5, VRACRITVEND: 0.5, VRDESITVEND: 0, VRTOTAL: 5.5,
  LABELVENDARECEBIMENTO: 'Cliente privado | Modalidade: Mesa | MASTER DEBITO TEF: R$11,00',
};
const audit = [line, line, { ...line, STATUS: 'Cancelado' }, { ...line, DTVENDA: '01/03/2026 14:00:00' }];
const run = (sales, overrides) => tool.run('vendas.mesa.conferir', { table, sale, closedAt, audit, sales, ...overrides });

test('confere uma venda sem duplicar o pagamento ou incluir itens cancelados e outras visitas', async () => {
  const result = await run([payment, payment]);
  assert.equal(result.total, 1100);
  assert.equal(result.subtotal, 1000);
  assert.equal(result.surcharge, 100);
  assert.equal(result.cancelledLines, 1);
  assert.equal(result.paymentMethod, 'MASTER DEBITO TEF');
  assert.doesNotMatch(JSON.stringify(result), /privado/);
  const pix = await run([{ ...payment, QTDEPROD: 2, VRTOTAL: 11, VRACRITVEND: 1,
    LABELVENDARECEBIMENTO: 'Modalidade: Mesa | PIX: R$11,00' }]);
  assert.equal(pix.paymentMethod, 'PIX');
});

test('interrompe a conferência ao encontrar divergências, outro caixa ou pagamento dividido', async () => {
  await assert.rejects(run([payment]), /divergem/);
  await assert.rejects(run([payment, payment], { table: '0007' }), /Confira a venda/);
  await assert.rejects(run([payment, { ...payment, CDCAIXA: '003' }]), /caixa/);
  await assert.rejects(run([payment, { ...payment, VRACRITVEND: null }]), /monetários/);
  for (const label of ['Modalidade: Mesa | PIX: R$1,00', 'Modalidade: Mesa | PIX: R$5,00 | PIX: R$6,00']) {
    const row = { ...payment, LABELVENDARECEBIMENTO: label };
    await assert.rejects(run([row, row]), /recebimentos/);
  }
});
