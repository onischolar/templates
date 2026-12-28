#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ])
  let named = not meta.is_blind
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
  set text(font: zh-serif, size:12pt,lang:"zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount:24pt, all: true), leading: lead, spacing: lead, justify: true)
  let has-title-notes = false
  
  let bibliography-targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:it=>if it.dest in bibliography-targets{it.body}else{it}
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 7pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  let line-row(value, fs: 10.5pt, font: zh-serif, en: false, weight: "regular", edge: left, gap: 5pt) = if has(value) {
    block(width: 100%, below: gap, {
      set text(font: font, size: fs, lang: if en { "en" } else { "zh" }, weight: weight)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: edge == left)
      align(edge, value)
    })
  }
  let field(tag, value, en: false) = if has(value) {
    line-row([#strong(tag)#value], font: if en { latin-serif } else { zh-serif }, en: en)
  }
  line-row(meta.title,fs:18pt,font:zh-strong,weight:"bold",edge:center,gap:8pt)
  line-row(byline(), font: zh-kai, edge: center)
  if has(addresses()) { line-row([（#addresses()）], fs: 10.5pt, edge: center) }
  let english-byline = {
    line-row(g("title_en"), fs: 14pt, font: latin-serif, en: true, weight: "bold", edge: center, gap: 7pt)
    line-row(byline(en: true), font: latin-serif, en: true, edge: center)
    if has(addresses(en: true)) { line-row([(#addresses(en: true))], font: latin-serif, en: true, edge: center) }
  }
  let chinese-abstract = {
    field([摘要：], s("abstract"))
    if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  }
  let english-abstract = {
    field([Abstract: ], s("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { field([Keywords: ], meta.keywords_en_list.join("; "), en: true) }
  }
  field([内容提要：],s("abstract"))
  if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"))}
  let body = slots.body
  set heading(numbering: (..args)=> {
    let n=args.pos()
    if n.len()==1 {[]} else {numbering(("（一）","1.","（1）").at(calc.min(n.len()-2,2)),n.last())}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:lead,below:lead)
  show heading.where(level:1):set align(center)
  show: oni-figures.with(translated: (image: [Figure], table: [Table]), layout: p => {
    let caption = block(width: 100%, sticky: p.above, below: if p.above { 4pt } else { 0pt }, align(center, p.captions))
    if p.above { p.words; caption }
    p.body
    if not p.above { v(4pt); caption }
    if p.note != none { block(width: 100%, above: 4pt, align(left, text(size: 9pt, p.note))) }
    p.footnotes
  })
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [图], numbering: "一")
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  body
  if has(s("appendix")) { heading(numbering: none)[附录]; s("appendix") }
  if named and has(s("acknowledgements")) { field([致谢：], s("acknowledgements")) }
  if named { field([利益冲突：], g("conflict")); field([作者贡献：], g("contributions")) }
  if named{field([基金项目：],g("funding"));field([作者简介：],g("author_bio"));field([通信资料：],g("correspondence"))}
  let en-tail=[#line-row(g("title_en"),fs:14pt,font:latin-serif,en:true,weight:"bold",edge:center)#line-row(byline(en:true),font:latin-serif,en:true,edge:center)#english-abstract]
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    context{
      if measure(en-tail,width:159mm).height < 80mm {block(width:100%,breakable:false,en-tail)}
      else {block(width:100%,sticky:true,[#line-row(g("title_en"),fs:14pt,font:latin-serif,en:true,weight:"bold",edge:center)#line-row(byline(en:true),font:latin-serif,en:true,edge:center)]);english-abstract}
    }
  }
  if (meta.at("submission_part",default:"auto")=="with-references" or (meta.at("submission_part",default:"auto")=="auto" and has(s("bib_manual")))) and (has(s("bib_manual")) or has(s("bibliography"))){
    pagebreak(weak:true)
    line-row([文献资料页],fs:14pt,font:zh-strong,weight:"bold",edge:center)
    let references=if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
    render-bib(references,size:12pt,leading:8pt,entry-spacing:8pt,hanging-indent:2em)
  }
  if meta.at("submission_part", default: "auto") in ("submission",) and slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) {
    let lang = meta.at("lang", default: "zh-CN")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "手錄文獻資料未列入此匯出稿，請在匯出選項中選擇「附文獻资料」查看。" }
      else if code == "zh" { "手录文献资料不包含在本导出件中，请在导出选项中选择“附文献资料”查看。" }
      else if code == "fr" { "La liste des références ne figure pas dans cet export. Sélectionnez « With reference notes » dans les options d’export." }
      else if code == "ja" { "この出力には参考文献一覧がありません。出力設定から「With reference notes」を選択してください。" }
      else { "The reference records are not included in this export. Select “With reference notes” in the export options to review them." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
