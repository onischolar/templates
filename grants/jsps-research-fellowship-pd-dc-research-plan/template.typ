#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let pd = meta.at("fellowship", default: "DC1") == "PD"
  let applicant = meta.at("registered_name", default: "")
  let lang = meta.at("lang_code", default: "ja")
  let ja(body, kind: "serif") = oni-passage("ja", body, kind: kind)
  let section(title, rule, details: none, gray: false) = {
    block(width: 100%, stroke: if gray { 0.4pt } else { 1.3pt }, fill: if gray { luma(242) } else { none }, inset: (x: 4.5pt, y: 3pt), sticky: true, {
      set par(leading: 4pt, spacing: 1pt, first-line-indent: 0pt, justify: false)
      text(size: 10.5pt, weight: "bold", ja(title, kind: "sans"))
      h(5pt)
      text(size: 8pt, ja(rule))
      if details != none {
        linebreak()
        text(size: 8pt, top-edge: 0.9em, bottom-edge: 0.2em, ja(details, kind: "sans"))
      }
    })
  }
  let instructions = [適宜概念図を用いるなどして、わかりやすく記入してください。様式の変更・追加は不可です。]
  let research(continued: false) = section(if continued { [【２】研究計画（続き）] } else { [【２】研究計画] }, instructions)
  let continue-title(body) = block(width: 100%, above: 0pt, below: 9pt, sticky: true, text(size: 8pt, ja(body)))
  let s(key) = slots.at(key, default: none)
  let content-part(key) = if s(key) != none { s(key) }
  set document(title: meta.title, author: if applicant == "" { () } else { (applicant,) })
  set page(paper: "a4", margin: (top: 53.9pt, bottom: 56.7pt, x: 42.5pt), footer-descent: if pd { 32% } else { 54.5% }, footer: context {
    set text(size: 10.5pt)
    set par(leading: 2pt, spacing: 0pt)
    let footer-data = grid(columns: (1fr, 43pt, if pd { 200pt } else { 228pt }, if pd { 16pt } else { 0pt }), align: center + bottom,
      [],
      ja([－#counter(page).display("1")－]),
      block(width: 100%, stroke: (bottom: 0.5pt), inset: (bottom: 1pt), align(left, [#ja[申請者登録名] #applicant])),
      [],
    )
    let excess = calc.max(0pt, measure(footer-data, width: 510pt).height - 13pt)
    move(dy: -excess, footer-data)
  })
  counter(page).update(3)
  set text(font: if lang == "ja" { zh-serif } else { latin-serif }, size: 10.5pt, top-edge: 0.8em, bottom-edge: 0.2em, lang: lang)
  set par(leading: 5.5pt, spacing: 8pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: "1.1")
  show heading: set text(size: 10.5pt, weight: "bold")
  show heading: set block(above: 10pt, below: 6pt, sticky: true)
  set figure(gap: 5pt)
  show figure: set block(above: 7pt, below: 7pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10pt)
  set table(align: left + top, inset: 4pt)
  show table.cell: set text(size: 10pt)
  show table.cell: set par(leading: 4.5pt, spacing: 4.5pt)
  show footnote.entry: set text(size: 10pt)
  place(top + right, dy: -18pt, text(size: 10pt, ja(if pd {[（PD 申請内容ファイル）]} else {[（DC 申請内容ファイル）]})))
  research()
  v(4pt)
  section([(1) 研究の概要及び研究の位置づけ], [本項目は1頁に収めてください。], gray: true, details: [
    ・まず、研究課題名及び研究の概要を全角500字（半角1,000字）程度で記入してください。#linebreak()
    ・続けて、特別研究員として取り組む研究の位置づけについて、当該分野の状況や課題等の背景、並びに本研究計画の着想に至った経緯も含めて記入してください。
  ])
  v(5pt)
  block(width: 100%, above: 5pt, below: 8pt, sticky: true, underline([#ja([研究課題名：], kind: "sans")#meta.title]))
  content-part("abstract")
  content-part("research-background")
  pagebreak()
  research(continued: true)
  v(4pt)
  let fourth = if pd { [④ 研究計画が受入研究室としての研究活動や共同研究の一部と位置づけられる場合は申請者が担当する部分を明らかにしてください。] } else { [④ 研究計画が所属研究室としての研究活動の一部と位置づけられる場合は申請者が担当する部分を明らかにしてください。] }
  let budget = if pd {
    [（※）特別研究員奨励費の研究期間が3年の場合の応募総額は（A区分）が300万円以下、（B区分）が300万円超450万円以下。2年の場合は（A区分）が200万円以下、（B区分）が200万円超300万円以下。1年の場合は（A区分）が100万円以下、（B区分）が100万円超150万円以下。（B区分については研究計画上必要な場合のみ記入）]
  } else {
    [（※）特別研究員奨励費の研究期間が3年の場合の応募総額は（A区分）が240万円以下、（B区分）が240万円超450万円以下（DC1のみ）。2年の場合は（A区分）が160万円以下、（B区分）が160万円超300万円以下。1年の場合は（A区分）が80万円以下、（B区分）が80万円超150万円以下。（B区分については研究計画上必要な場合のみ記入）]
  }
  section([(2) 研究目的・内容等], [本項目は２頁に収めてください。], gray: true, details: [
    ① 特別研究員として取り組む研究計画における研究目的、研究方法、研究内容について記入してください。#linebreak()
    ② どのような計画で、何を、どこまで明らかにしようとするのか、特別研究員奨励費の応募区分（下記（※）参照）に応じて、年次計画を示し、具体的に記入してください。研究計画が想定通り進まなかった場合の対応方法があれば、あわせて記入してください。#linebreak()
    ③ 研究の特色・独創的な点にも触れて記入してください。（研究の特色・独創的な点の例：先行研究等との比較、本研究の完成時に予想されるインパクト、総合知への貢献、将来の見通し）#linebreak()
    #fourth#linebreak()
    ⑤ 研究計画の期間中に受入研究機関と異なる研究機関（外国の研究機関等を含む。）において研究に従事することも計画している場合は、具体的に記入してください。#linebreak()
    #budget
  ])
  content-part("body")
  pagebreak()
  continue-title([【２】研究計画（２）研究目的・内容等の続き])
  content-part("research-cont")
  if slots.bibliography != none {
    heading(numbering: none, if lang == "ja" {[参考文献]} else {[References]})
    render-bib(slots.bibliography, size: 10pt, leading: 5pt, entry-spacing: 5pt)
  }
  if pd {
    pagebreak()
    research(continued: true)
    v(4pt)
    section([(3) 受入研究室の選定理由], [本項目は１頁に収めてください。], gray: true, details: [
      採用後の受入研究室を選定した理由について、次の項目を含めて記入してください。#linebreak()
      ① 受入研究室を知ることとなったきっかけ、及び、採用後の研究実施についての打合せ状況#linebreak()
      ② 申請の研究課題を遂行するうえで、当該受入研究室で研究することのメリット、新たな発展・展開#linebreak()
      ※ 個人的に行う研究で、指導的研究者を中心とするグループが想定されない分野では、「研究室」を「研究者」と読み替えて記入してください。
    ])
    content-part("host-laboratory")
  }
  pagebreak()
  section([【３】人権の保護及び法令等の遵守への対応], [本項目は１頁に収めてください。様式の変更・追加は不可です。], details: [
    ・本欄には、「【２】研究計画」を遂行するにあたって、相手方の同意・協力を必要とする研究、個人情報の取り扱いの配慮を必要とする研究、生命倫理・安全対策に対する取組を必要とする研究や安全保障貿易管理を必要とする研究など指針・法令等（国際共同研究を行う国・地域の指針・法令等を含む）に基づく手続が必要な研究が含まれている場合、講じる対策と措置を記入してください。#linebreak()
    ・例えば、個人情報を伴うアンケート調査・インタビュー調査・行動調査（個人履歴・映像を含む）、国内外の文化遺産の調査等、提供を受けた試料の使用、侵襲性を伴う研究、インフォームド・コンセントが必要な研究、ヒト遺伝子解析研究、遺伝子組換え実験、動物実験、機微技術に関わる研究など、研究機関内外の情報委員会や倫理委員会等における承認手続が必要となる調査・研究・実験などが対象となりますので手続の状況も具体的に記入してください。#linebreak()
    ・なお、該当しない場合には、その旨記入してください。
  ])
  content-part("ethics")
  pagebreak()
  section([【４】研究遂行力の自己分析], [本項目は２頁に収めてください。様式の変更・追加は不可です。], details: [
    ・日本学術振興会特別研究員制度は、我が国の学術研究の将来を担う創造性に富んだ研究者の養成・確保に資することを目的としています。この目的に鑑み、これまで携わった研究活動における経験などを踏まえ、研究遂行力について分析してください。
  ])
  content-part("self-analysis")
  pagebreak()
  continue-title([【４】研究遂行力の自己分析の続き])
  content-part("self-analysis-cont")
  if (not pd) and ("host-laboratory",).any(key=>slots.at(key,default:none) not in (none, "", [], [ ], ())) {
    let language=meta.at("lang",default:"en")
    let code=meta.at("lang_code",default:"en")
    let notice=if language in ("zh-TW","zh-HK","zh-Hant") { "接收研究室選擇理由屬於PD申請，請選擇PD檢視。" }
      else if code=="zh" { "接收研究室选择理由属于PD申请，请选择PD查看。" }
      else if code=="ja" { "受入研究室の選定理由はPD申請の項目です。申請種別でPDを選択して確認してください。" }
      else if code=="de" { "The host laboratory selection statement belongs to the PD application. Select PD to include it." }
      else { "The host laboratory selection statement belongs to the PD application. Select PD to include it." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
