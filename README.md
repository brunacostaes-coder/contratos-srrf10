# Contratos da SRRF10

Painel de prazos e fichas dos contratos da UASG 170177 (Superintendência Regional da RFB na 10ª RF), com dados públicos da API do [Contratos.gov.br](https://contratos.comprasnet.gov.br).

**Site:** https://brunacostaes-coder.github.io/contratos-srrf10

## Como funciona

- Todo dia às 6h (horário de Brasília), o GitHub Actions roda `scripts/atualizar.sh`, que consulta a API pública e gera `dados.json`.
- A página `index.html` lê `dados.json` e mostra a lista de contratos, os filtros e a ficha de cada contrato.
- Se a API falhar, o site mantém os dados do dia anterior.
- Para atualizar na hora: aba **Actions** → **Atualizar contratos** → **Run workflow**.

## Dados pessoais

CPFs de pessoas físicas são mascarados (`***.123.456-**`), e os nomes de servidores não são publicados, só a função.
