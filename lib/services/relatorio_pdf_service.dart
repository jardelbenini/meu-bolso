import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/categoria.dart';
import '../models/resumo_mensal.dart';
import '../models/transacao.dart';
import '../utils/dados_graficos.dart';
import '../utils/formatadores.dart';

/// Gera o relatório mensal em PDF: resumo do mês, despesas por categoria
/// e a lista de lançamentos.
///
/// Observação: as fontes padrão do PDF (Helvetica) só aceitam caracteres
/// latinos (acentos e "ç" funcionam). Por isso o texto do relatório evita
/// símbolos como travessão e marcadores.
class RelatorioPdfService {
  static const _verde = PdfColor.fromInt(0xFF2E7D32);
  static const _vermelho = PdfColor.fromInt(0xFFC62828);
  static const _cinza = PdfColor.fromInt(0xFF757575);
  static const _fundoCabecalho = PdfColor.fromInt(0xFFE8F5E9);

  /// Monta o PDF do mês [mes] e devolve os bytes do arquivo.
  /// Não acessa armazenamento nem tela, por isso pode ser testado direto.
  Future<Uint8List> gerar({
    required DateTime mes,
    required List<Transacao> transacoes,
    required Map<String, Categoria> categoriasPorId,
    DateTime? geradoEm,
  }) {
    final resumo = ResumoMensal.calcular(
      transacoes,
      ano: mes.year,
      mes: mes.month,
    );
    // No relatório cabem todas as categorias, sem agrupar em "Demais".
    final fatias = DadosGraficos.fatiasDespesas(
      resumo,
      categoriasPorId,
      maximoFatias: categoriasPorId.length + 1,
    );
    final doMes =
        transacoes.where((t) => t.pertenceAoMes(mes.year, mes.month)).toList()
          ..sort((a, b) => a.data.compareTo(b.data));

    final documento = pw.Document(
      title: 'Relatório ${Formatadores.mesAno(mes)}',
      author: 'Meu Bolso',
    );

    documento.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (contexto) => _cabecalho(mes),
        footer: (contexto) => _rodape(contexto, geradoEm ?? DateTime.now()),
        build: (contexto) => [
          _resumo(resumo),
          pw.SizedBox(height: 24),
          _titulo('Despesas por categoria'),
          if (fatias.isEmpty)
            _semDados('Nenhuma despesa neste mês.')
          else
            _tabelaCategorias(fatias),
          pw.SizedBox(height: 24),
          _titulo('Lançamentos (${doMes.length})'),
          if (doMes.isEmpty)
            _semDados('Nenhum lançamento neste mês.')
          else
            _tabelaLancamentos(doMes, categoriasPorId),
        ],
      ),
    );

    return documento.save();
  }

  /// Gera o PDF e entrega ao usuário. No Flutter Web o arquivo é baixado
  /// pelo navegador; em outras plataformas abre o compartilhamento.
  Future<void> exportar({
    required DateTime mes,
    required List<Transacao> transacoes,
    required Map<String, Categoria> categoriasPorId,
  }) async {
    final bytes = await gerar(
      mes: mes,
      transacoes: transacoes,
      categoriasPorId: categoriasPorId,
    );
    await Printing.sharePdf(bytes: bytes, filename: nomeArquivo(mes));
  }

  /// DateTime(2026, 12) -> "meu-bolso-2026-12.pdf"
  static String nomeArquivo(DateTime mes) =>
      'meu-bolso-${DateFormat('yyyy-MM').format(mes)}.pdf';

  pw.Widget _cabecalho(DateTime mes) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 16),
      padding: const pw.EdgeInsets.only(bottom: 8),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: _verde, width: 2)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Text(
            'Meu Bolso',
            style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
              color: _verde,
            ),
          ),
          pw.Text(
            'Relatório de ${Formatadores.mesAno(mes)}',
            style: const pw.TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }

  pw.Widget _rodape(pw.Context contexto, DateTime geradoEm) {
    final quando = DateFormat('dd/MM/yyyy HH:mm').format(geradoEm);
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text('Gerado em $quando', style: _textoPequeno),
        pw.Text(
          'Página ${contexto.pageNumber} de ${contexto.pagesCount}',
          style: _textoPequeno,
        ),
      ],
    );
  }

  /// Três quadros lado a lado: receitas, despesas e saldo.
  pw.Widget _resumo(ResumoMensal resumo) {
    return pw.Row(
      children: [
        _quadro('Receitas', resumo.totalReceitas, _verde),
        pw.SizedBox(width: 12),
        _quadro('Despesas', resumo.totalDespesas, _vermelho),
        pw.SizedBox(width: 12),
        _quadro('Saldo', resumo.saldo, resumo.saldo < 0 ? _vermelho : _verde),
      ],
    );
  }

  pw.Widget _quadro(String rotulo, double valor, PdfColor cor) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: cor),
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(rotulo, style: _textoPequeno),
            pw.SizedBox(height: 4),
            pw.Text(
              Formatadores.moeda(valor),
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: cor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  pw.Widget _tabelaCategorias(List<FatiaCategoria> fatias) {
    return pw.TableHelper.fromTextArray(
      headers: ['Categoria', 'Valor', '%'],
      data: [
        for (final f in fatias)
          [
            f.nome,
            Formatadores.moeda(f.valor),
            '${(f.percentual * 100).toStringAsFixed(1).replaceAll('.', ',')}%',
          ],
      ],
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      headerDecoration: const pw.BoxDecoration(color: _fundoCabecalho),
      cellAlignments: {
        1: pw.Alignment.centerRight,
        2: pw.Alignment.centerRight,
      },
      columnWidths: {
        0: const pw.FlexColumnWidth(3),
        1: const pw.FlexColumnWidth(2),
        2: const pw.FlexColumnWidth(1),
      },
    );
  }

  pw.Widget _tabelaLancamentos(
    List<Transacao> transacoes,
    Map<String, Categoria> categoriasPorId,
  ) {
    return pw.TableHelper.fromTextArray(
      headers: ['Data', 'Descrição', 'Categoria', 'Valor'],
      data: [
        for (final t in transacoes)
          [
            Formatadores.data(t.data),
            t.descricao,
            categoriasPorId[t.categoriaId]?.nome ?? 'Sem categoria',
            // Despesas com sinal negativo, como no extrato bancário.
            Formatadores.moeda(t.valorComSinal),
          ],
      ],
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      headerDecoration: const pw.BoxDecoration(color: _fundoCabecalho),
      cellStyle: const pw.TextStyle(fontSize: 10),
      cellAlignments: {3: pw.Alignment.centerRight},
      columnWidths: {
        0: const pw.FlexColumnWidth(1.4),
        1: const pw.FlexColumnWidth(3),
        2: const pw.FlexColumnWidth(2),
        3: const pw.FlexColumnWidth(1.8),
      },
      // Pinta o valor de verde (receita) ou vermelho (despesa).
      // Despesas são as que começam com o sinal de menos.
      textStyleBuilder: (coluna, dado, linha) {
        if (coluna != 3) return null;
        final despesa = dado.toString().startsWith('-');
        return pw.TextStyle(fontSize: 10, color: despesa ? _vermelho : _verde);
      },
    );
  }

  pw.Widget _titulo(String texto) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Text(
        texto,
        style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
      ),
    );
  }

  pw.Widget _semDados(String texto) =>
      pw.Text(texto, style: const pw.TextStyle(color: _cinza));

  static const _textoPequeno = pw.TextStyle(fontSize: 9, color: _cinza);
}
