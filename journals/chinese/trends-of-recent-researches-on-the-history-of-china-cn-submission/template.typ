#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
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
  let bibliography-targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:it=>if it.dest in bibliography-targets{it.body}else{it}
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>[（#f.body）]
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x:31.75mm,y:25.4mm), numbering: "1", number-align: center + bottom)
  let lead = 5.1pt
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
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
  line-row(meta.title,fs:18pt,font:zh-serif,weight:"bold",edge:center,gap:10pt)
  if named{line-row(byline(),font:zh-serif,edge:center)}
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
  chinese-abstract
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1{numbering("一",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  },supplement:[节])
  show heading:it=>context{
    let n=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
    block(sticky:true,above:lead,below:lead,{
      set text(font:zh-serif,size:if it.depth==1{12pt}else{10.5pt},weight:if it.depth==1{"bold"}else{"regular"})
      set par(first-line-indent:0pt,justify:false)
      if n!=[]{n;if it.depth==1{h(1em)}}
      it.body
    })
  }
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
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  slots.body
  if has(s("appendix")) {
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if named and has(s("acknowledgements")) { field([致谢：], s("acknowledgements")) }
  if named{field([基金项目：],g("funding"))}
  english-byline
  english-abstract
  if named and (has(g("author_bio")) or has(addresses()) or has(g("contact_address")) or has(g("telephone")) or has(g("correspondence"))){
    pagebreak(weak:true)
    line-row([作者信息],fs:14pt,font:zh-strong,weight:"bold",edge:center)
    field([篇名：],meta.title)
    field([作者：],byline())
    field([工作单位：],addresses())
    field([作者简介：],g("author_bio"))
    field([通信作者：],g("correspondence"))
    field([通讯地址：],g("contact_address"))
    field([联系电话：],g("telephone"))
    field([电子邮箱：],g("correspondence_en"))
  }
  let bib-mode=meta.at("submission_part",default:"auto")
  if bib-mode=="with-references" or (bib-mode=="auto" and (meta.at("reference_sheet",default:false) or has(s("bib_manual")))) {
    let manual=s("bib_manual")
    if has(manual) or has(s("bibliography")) {
      pagebreak(weak:true)
      line-row([文献资料页],fs:14pt,font:zh-strong,weight:"bold",edge:center)
      let references=if has(s("bibliography")){s("bibliography")}else{manual}
      render-bib(references,size:10.5pt,leading:5.1pt,entry-spacing:5.1pt,hanging-indent:21pt)
    }
  }
  if meta.at("submission_part", default: "auto") in ("submission",) and slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) {
    let lang = meta.at("lang", default: "zh-CN")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "手錄文獻資料未列入此匯出稿，請在匯出選項中選擇「附文獻资料頁」查看。" }
      else if code == "zh" { "手录文献资料不包含在本导出件中，请在导出选项中选择“附文献资料页”查看。" }
      else if code == "fr" { "La liste des références ne figure pas dans cet export. Sélectionnez « With reference records » dans les options d’export." }
      else if code == "ja" { "この出力には参考文献一覧がありません。出力設定から「With reference records」を選択してください。" }
      else { "The reference records are not included in this export. Select “With reference records” in the export options to review them." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
