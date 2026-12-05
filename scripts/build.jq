def mcpf: if type == "string" and test("^\\d{3}\\.\\d{3}\\.\\d{3}-\\d{2}$") then "***." + .[4:11] + "-**" else . end;
def mtxt: if type == "string" then gsub("\\d{3}\\.\\d{3}\\.\\d{3}-\\d{2}"; "***.***.***-**") else . end;
def mnome: if type == "string" then sub("^[*\\d.]+-[*\\d]+ - "; "") else . end;
def num: if . == null or . == "" then 0 else (tostring | gsub("\\."; "") | sub(","; ".") | tonumber) end;
def d10: if . == null or . == "" then null else .[0:10] end;
def refs: (.dados_referencia // []) | map("\(.mesref)/\(.anoref)") | join(", ");
$h[0] as $h | $r[0] as $r | $g[0] as $g | $i[0] as $i | $e[0] as $e | $fa[0] as $fa
| ($fa | map(select(.nota_cancelada != "Sim")) | sort_by(.emissao) | reverse) as $F
| $k | {
  id: .id, n: .numero, t: .tipo, p: .prorrogavel, f: .fornecedor.nome, doc: (.fornecedor.cnpj_cpf_idgener | mcpf),
  obj: (.objeto | mtxt), proc: .processo, mod: .modalidade, lic: .licitacao_numero, cat: .categoria,
  ass: .data_assinatura, ini: .vigencia_inicio, fim: .vigencia_fim,
  vg: (.valor_global|num), vp: (.valor_parcela|num), np: .num_parcelas,
  h: ($h | sort_by(.data_assinatura) | map({d: .data_assinatura, t: .tipo, n: .numero,
        q: ((.qualificacao_termo // []) | map(.descricao)), o: (.observacao | mtxt),
        i: .vigencia_inicio, f: .vigencia_fim, vp: (.valor_parcela|num), vg: (.valor_global|num)})),
  r: ($r | map({fn: .funcao_id, pt: .portaria, i: .data_inicio, s: .situacao})),
  g: ($g | map({t: .tipo, v: (.valor|num), fim: .vencimento})),
  it: ($i | map({d: (.descricao_complementar // .catmatseritem_id), q: .quantidade, vu: (.valorunitario|num), vt: (.valortotal|num)})),
  e: ($e | sort_by(.data_emissao) | reverse | map({n: .numero, d: .data_emissao, emp: (.empenhado|num),
        pago: ((.pago|num) + (.rppago|num)), aliq: (.aliquidar|num)})),
  fa: {
    qt: ($F | length),
    tot: ($F | map(.valor|num) | add // 0),
    ult: ($F | map(.dados_referencia[]? | "\(.anoref)-\(.mesref)") | max),
    l: ($F[0:12] | map({ref: refs, nr: .numero, em: .emissao, at: (.ateste|d10), ve: .vencimento,
          v: (.valor|num), gl: (.glosa|num), s: .situacao})),
    pend: ($F | map(select(.situacao | test("Pendente|Erro|Suspenso|Aguardando|Andamento|Parcial")))
          | map({ref: refs, nr: .numero, em: .emissao, v: (.valor|num), s: .situacao}))
  }
}
