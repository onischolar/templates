#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(v) = v not in (none, "", [], [ ], ())
  let present(k) = has(s(k))
  let mode = g("document_part", d: "manuscript")
  set footnote.entry(separator:none) if mode=="figures"
  let named = not meta.is_blind and mode in ("manuscript", "title", "review-copy")
  let people = if named {meta.authors} else {()}
  let lead = if g("line_spacing", d: "double") == "double" {15.6pt} else {8.7pt}
  set document(title: meta.title, author: people.map(a=>a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + center)
  set text(font: latin-serif, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: .5in, all: true), leading: lead, spacing: lead, justify: false)
  set heading(numbering: "1.1")
  show heading: set par(first-line-indent: 0pt, leading: lead)
  show heading: set block(width: 100%, above: lead + 8pt, below: lead, sticky: true)
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level: 2): set text(style: "italic", weight: "bold")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4): set text(size: 12pt, style: "italic", weight: "regular")
  show heading.where(level: 5): set text(size: 12pt, style: "italic", weight: "regular")
  show heading.where(level: 6): set text(size: 12pt, style: "italic", weight: "regular")
  set math.equation(numbering: "(1)", number-align: right)
  set figure(gap: 6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show figure: set block(above: 10pt, below: 10pt)
  set table(align: left + top, inset: 4pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show: oni-figures
  let section(label, k) = if present(k) {
    heading(numbering: none, label)
    s(k)
    parbreak()
  }
  let title(t: meta.title) = if has(t) {
    block(width: 100%, below: lead, sticky: true, align(center, strong(t)))
  }
  let notice(en, zh, tw) = block(width: 100%, above: 6pt, below: 6pt,
    text(style: "italic", if g("lang") in ("zh-TW", "zh-HK", "zh-Hant") {tw} else if meta.lang_code == "zh" {zh} else {en}))
  let refs() = if present("bibliography") or present("bib_manual") {
    pagebreak(weak: true)
    heading(numbering: none)[References]
    if present("bibliography") {
      render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
    } else {s("bib_manual")}
  }
  let identity() = if named {
    set par(first-line-indent: 0pt)
    let uname(u) = if has(u.at("name_en", default: "")) {u.name_en} else {u.at("name", default: "")}
    let units = people.map(a=>a.at("affiliation_list", default: ()).map(uname)).flatten().filter(has).dedup()
    let mark(a) = a.at("affiliation_list",default:()).map(uname).filter(u=>u in units).dedup().map(u=>numbering("a",units.position(x=>x==u)+1)).join(",")
    for (i,a) in people.enumerate() {
      block(width: 100%, sticky: true, [*#a.name*#if has(mark(a)){super(mark(a))}#if i==0 and present("present-addresses"){footnote(s("present-addresses"))}])
      for v in (a.at("email",default:""), a.at("address",default:""), a.at("orcid",default:"")) {
        if has(v) {block(v)}
      }
      if a.at("corresponding",default:false) {block([Corresponding author])}
    }
    for (i,u) in units.enumerate() {
      block([#super(numbering("a",i+1)) #u])
    }
    section("Correspondence","contact-details")
    if people.len()==0 {section("Present addresses","present-addresses")}
    section("Author note","author-note")
  }
  let declarations() = {
    if present("acknowledgements") or present("funding") {
      heading(numbering:none)[Acknowledgments]
      if present("acknowledgements") {s("acknowledgements");parbreak()}
      if present("funding") {s("funding");parbreak()}
    }
    section("Permission to reproduce material","permissions")
    section("Conflict of interest","conflicts")
    section("Author contributions","author-contributions")
    section("Ethics approval","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Data availability","data-availability")
    section("Declaration of generative AI use","ai-declaration")
  }
  let main-body() = {
    section("Abstract","abstract")
    if meta.keywords_list.len()>0 {
      block(width: 100%, above: lead, below: lead, [*Keywords:* #meta.keywords_list.join("; ")])
    }
    s("body")
  }
  let appendix() = {
    let material = s("appendix")
    if not has(material) {return}
    let pieces = if material.has("children"){material.children}else{(material,)}
    let cuts = range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())) {
      pagebreak(weak: true)
      let letter = numbering("A",i+1)
      let start = if i==0{0}else{cuts.at(i)}
      let end = if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1): h => block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0 {heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let art-record(f)=context {
    let p=oni-parts(f)
    let n=if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}else{none}
    let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
    let body=if p==none{f.body}else{p.body}
    let label=if n==none{none}else{[#f.supplement #n]}
    let translated=if p==none{none}else{p.translated}
    let note=if p==none{none}else{p.note}
    let footnotes=if p==none{none}else{p.footnotes}
    pdf.artifact([#metadata((kind:f.kind,body:body,label:label,title:cap,translated:translated,note:note,footnotes:footnotes))<art-file>])
  }
  let raw-record(t)=pdf.artifact([#metadata((kind:table,body:t,label:none,title:none,translated:none,note:none,footnotes:none))<art-file>])
  let art-source(content,both:false)={
    show figure:f=>if f.kind==image or (both and f.kind==table){art-record(f)}
    show table:t=>if both{raw-record(t)}
    show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation):none
    show selector(list).or(enum).or(parbreak):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context{if not query(<source-note>).any(m=>m.value==f.note.location()){f}}
  let art-replay()=context {
    for (i,p) in query(<art-file>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      let caption=block(width:100%,sticky:p.kind==table,{
        set par(first-line-indent:0pt)
        if p.label!=none{[#p.label. ]}
        if p.title!=none{p.title}
        if p.translated!=none{parbreak();p.translated}
      })
      if p.kind==table{
        caption
        p.body
      }else{
        align(center,p.body)
        caption
      }
      if p.note!=none{block(width:100%,above:4pt,p.note)}
      p.footnotes
    }
  }
  if mode == "title" {title(); if has(g("short_title")){block([Running title: #g("short_title")])}; identity(); if named{declarations()}}
  else if mode == "supplement" {title(t:[Supplementary material]); title(); s("supplement"); appendix(); if present("supplement") or present("appendix"){refs()}}
  else if mode == "figures" {
    title(t:[Figures and tables])
    title()
    set footnote.entry(separator:none)
    art-source({main-body();s("figures");s("tables")},both:true)
    art-replay()
  }
  else {
    title()
    if has(g("short_title")) {block(width:100%,[Running title: #g("short_title")])}
    if named {identity()}
    main-body()
      if mode=="review-copy" {appendix()} else if present("appendix"){notice("Appendices are submitted separately. Select Separate supplementary material to view or export them.","附录需单独提交。请选择独立补充材料查看或导出。","附錄需獨立提交。請選擇獨立補充資料查看或匯出。")}
      if named {declarations()}
    else {section("Data availability (anonymized)","data-availability-blind"); section("AI use declaration (anonymized)","ai-declaration-blind")}
      refs()
      if mode=="review-copy" {section("Supplementary material","supplement")} else {if present("supplement") {notice("Separate supplementary material is not included in this manuscript. Select Separate supplementary material to view or export it.","本稿件不包含独立补充材料。请选择“独立补充材料”查看或导出。","本稿件不包含獨立補充材料。請選擇「獨立補充材料」查看或匯出。")}}
      if mode=="review-copy" {section("Figures","figures");section("Tables","tables")}
      else if present("figures") or present("tables"){notice("Figures and tables in the separate display fields can be exported using Figures and tables.","独立图表栏目请通过图表选项导出。","獨立圖表欄目請透過圖表選項匯出。")}
    }
    }
}
