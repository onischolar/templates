#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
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
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: center + bottom)
  let lead = 6pt
  let english=meta.lang.starts-with("en")
  set text(font: if english { latin-serif } else { zh-serif }, size: 12pt, lang: if english{"en"}else{"zh"}, region: if english{none}else{"TW"}, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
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
  line-row(meta.title,fs:16pt,font:if english{latin-serif}else{zh-strong},weight:"bold",edge:center,en:english,gap:10pt)
  if named{
    line-row(if english{authors.map(a=>if has(a.at("name_en",default:"")){a.name_en}else{a.name}).join(", ")}else{byline()},fs:12pt,font:if english{latin-serif}else{zh-serif},en:english,edge:center)
    line-row(if english and has(addresses(en:true)){addresses(en:true)}else{addresses()},font:if english{latin-serif}else{zh-serif},en:english,fs:12pt,edge:center)
  }
  if english{
    field([Abstract: ],s("abstract"),en:true)
    if meta.keywords_list.len()>0{field([Keywords: ],meta.keywords_list.join(", "),en:true)}
    line-row(g("title_zh"),fs:14pt,font:zh-strong,weight:"bold",edge:center)
    field([摘要：],g("abstract_zh"))
    field([關鍵詞：],g("keywords_zh"))
  }else{
    field([摘要：],s("abstract"))
    if meta.keywords_list.len()>0{field([關鍵詞：],meta.keywords_list.join("、"))}
    line-row(g("title_en"),fs:14pt,font:latin-serif,en:true,weight:"bold",edge:center)
    field([Abstract: ],s("abstract-en"),en:true)
    if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join(", "),en:true)}
  }
  set heading(numbering:"1.1",supplement:if english{[Section]}else{[節]})
  show heading:set text(font:if english{latin-serif}else{zh-strong},size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:8pt,below:6pt)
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
  show figure.where(kind: image): set figure(supplement: if english{[Figure]}else{[圖]})
  show figure.where(kind: table): set figure(supplement: if english{[Table]}else{[表]})
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  slots.body
  if named{
    if has(s("acknowledgements")){field(if english{[Acknowledgements: ]}else{[致謝：]},s("acknowledgements"),en:english)}
    field(if english{[Funding: ]}else{[資助項目：]},g("funding"),en:english)
  }
  if has(s("extended-summary")){
    pagebreak(weak:true)
    line-row(if english{[中文長摘要]}else{[English Summary]},fs:14pt,font:if english{zh-strong}else{latin-serif},en:not english,weight:"bold",edge:center)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    {
      set text(font:if english{zh-serif}else{latin-serif},lang:if english{"zh"}else{"en"},region:if english{"TW"}else{none})
      {
        show figure.where(kind:image):set figure(supplement:if english{[圖]}else{[Figure]})
        show figure.where(kind:table):set figure(supplement:if english{[表]}else{[Table]})
        s("extended-summary")
      }
    }
  }
  let manual=s("bib_manual")
  let entries=slots.bib_entries
  if has(manual) or entries.len()>0{
    heading(numbering:none,if english{[References]}else{[參考文獻]})
    if has(manual){render-bib(manual,size:12pt,leading:6pt,entry-spacing:6pt,hanging-indent:2em)}
    let ordered=entries.filter(e=>e.lang=="zh").sorted(key:e=>e.order)+entries.filter(e=>e.lang!="zh").sorted(key:e=>e.order)
    let numbered=if entries.any(e=>e.label!=none){entries}else{ordered.enumerate().map(((i,e))=>e+(label:[#(i+1).],))}
    if ordered.len()>0{oni-bib-default(mode:"hanging",entries:numbered,hanging-indent:2em,leading:6pt,entry-spacing:6pt)}
  }
  if has(s("appendix")){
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
          if ns.len() == 1 { "附錄 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附錄])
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
          heading(numbering:none)[附錄 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
}
