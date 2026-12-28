#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ])
  let named = not meta.is_blind and g("submission_part") == "author"
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let names = all-units.map(u => u.name).dedup()
  let byline(en: false) = {
    let key = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(key, default: ""))).map(a => {
      let ids = units(a).map(u => str(names.position(v => v == u.name) + 1)).dedup()
      [#a.at(key)#if names.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = names.enumerate().map(((i, n)) => {
    let match = all-units.find(u => u.name == n and has(u.at("name_en", default: "")))
    let val = if en { if match != none { match.name_en } } else { n }
    if has(val) { [#if names.len() > 1 { [#(i + 1). ] }#val] }
  }).filter(has).join(if en { [; ] } else { [；] })
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: center + bottom)
  let lead = 8pt
  set text(font: zh-serif, size: 12pt, lang: "zh", region: "TW", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  let bibliography-targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:it=>if it.dest in bibliography-targets {it.body}else{it}
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 7pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  let line-row(value, fs: 10.5pt, font: zh-serif, en: false, weight: "regular", edge: left, gap: 5pt) = if has(value) {
    block(width: 100%, below: gap, {
      set text(font: font, size: fs, lang: if en { "en" } else { "zh" }, region: if en { none } else { "TW" }, weight: weight)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: edge == left)
      align(edge, value)
    })
  }
  let field(tag, value, en: false) = if has(value) {
    line-row([#strong(tag)#value], font: if en { latin-serif } else { zh-serif }, en: en)
  }
  if named{
    line-row([作者資料],fs:16pt,font:zh-strong,weight:"bold",edge:center,gap:12pt)
    field([題目：],meta.title)
    field([姓名：],authors.map(a=>a.name).join("，"))
    field([出生年月：],g("birth"))
    field([工作單位：],addresses())
    field([職稱：],g("author_bio"))
    field([稿件字數：],g("word_count"))
    field([聯絡方式：],g("contact"))
    field([資助項目：],g("funding"))
    field([相關說明：],s("acknowledgements"))
  }else{
  line-row(meta.title,fs:16pt,font:zh-strong,weight:"bold",edge:center,gap:10pt)
  field([内容提要：],s("abstract"))
  if meta.keywords_list.len()>0{field([關鍵詞：],meta.keywords_list.join("、"))}
  set heading(numbering:(..args)=>{
    let n=args.pos()
    numbering(("一、","（一）","1.","（1）").at(calc.min(n.len()-1,3)),n.last())
  },supplement:[節])
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:8pt,below:8pt)
  show: oni-figures.with(translated: (image: [Figure], table: [Table]), layout: p => {
    let caption = block(width: 100%, sticky: p.above, below: if p.above { 5pt } else { 0pt }, align(center, p.captions))
    if p.above { p.words; caption }
    p.body
    if not p.above { v(4pt); caption }
    if p.note != none { block(width: 100%, above: 4pt, align(left, text(size: 9pt, p.note))) }
    p.footnotes
  })
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [圖])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  slots.body
  if has(s("appendix")) {
    let app-label = [附錄]
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  line-row(g("title_en"),fs:14pt,font:latin-serif,en:true,weight:"bold",edge:center,gap:8pt)
  field([Abstract: ],s("abstract-en"),en:true)
  if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join(", "),en:true)}
  if (meta.at("submission_part",default:"auto")=="with-references" or (meta.at("submission_part",default:"auto")=="auto" and has(s("bib_manual")))) and (has(s("bib_manual")) or has(s("bibliography"))){
    pagebreak(weak:true)
    line-row([文獻資料頁],fs:14pt,font:zh-strong,weight:"bold",edge:center)
    let references=if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
    render-bib(references,size:12pt,leading:8pt,entry-spacing:8pt,hanging-indent:2em)
  }
  }
  if meta.at("submission_part", default: "auto") in ("manuscript", "author",) and slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) {
    let lang = meta.at("lang", default: "zh-TW")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "手錄文獻資料未列入此匯出稿，請在匯出選項中選擇「附文獻資料頁」查看。" }
      else if code == "zh" { "手录文献资料不包含在本导出件中，请在导出选项中选择“附文獻資料頁”查看。" }
      else if code == "fr" { "La liste des références ne figure pas dans cet export. Sélectionnez « Include reference records » dans les options d’export." }
      else if code == "ja" { "この出力には参考文献一覧がありません。出力設定から「Include reference records」を選択してください。" }
      else { "The reference records are not included in this export. Select “Include reference records” in the export options to review them." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
