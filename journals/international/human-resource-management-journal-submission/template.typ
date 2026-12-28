#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots={
    let out=slots
    for (k,safe) in (("consent-participate","consent-participate-blind"), ("ethics","ethics-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(v) = v not in (none, "", [], [ ], ())
  let present(k) = has(s(k))
  let selected-file=g("document_part", d: "manuscript")
  let mode=selected-file
  let named = not meta.is_blind and mode in ("title","review-copy","manuscript")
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
    if present("conflicts"){section("Conflict of interest","conflicts")}else if meta.at("conflict_status",default:"unspecified")=="none"{heading(numbering:none)[Conflict of interest];[The authors declare no competing interests.]}
    section("Author contributions","author-contributions")
    section("Ethics approval","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Data availability","data-availability")
    section("Declaration of generative AI use","ai-declaration")
  }
  let art-counter(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let art-num(f)=numbering(f.numbering,art-counter(f))
  let art-id(k,n)=label("journal-art-"+(if k==table{"table"}else{"figure"})+"-"+str(n))
  let image-alts(c)={
    if c.func()==image {return if has(c.at("alt",default:none)){(c.alt,)}else{()}}
    let xs=c.at("children",default:())
    if c.has("body"){xs.push(c.body)}
    xs.map(image-alts).flatten()
  }
  let record(f)=context{
    let parts=oni-parts(f)
    if parts==none{return f}
    let alt=parts.body
    let desc=image-alts(alt).dedup().join("; ")
    let accessible=if has(f.at("alt",default:none)){f.alt}else if has(desc){desc}else{(if f.kind==table{"Table "}else{"Figure "})+str(art-num(f))}
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,raw:false,n:art-num(f),supplement:f.supplement,body:parts.body,title:parts.title,translated:parts.translated,note:parts.note,footnotes:parts.footnotes,alt:accessible))<journal-art>])
    if mode=="manuscript" {
      if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[Table #art-num(f) near here — see tables after References.]))}
      else{block(width:100%,above:6pt,below:6pt,align(center,[Figure #art-num(f) near here — select Figures and tables for the separate artwork.]))}
    }
  }
  let record-table(t)={
    pdf.artifact([
      #metadata((kind:table,raw:true,body:t))<journal-art>
      #if mode=="manuscript" {block(width:100%,above:6pt,below:6pt,align(center,[Table near here — see tables after References.]))}
    ])
  }
  show ref:r=>context{
    let f=r.element
    if f!=none and f.func()==figure and f.kind in (image,table) and query(<journal-art>).any(m=>m.value.at("origin",default:none)==f.location()){
      let lab=if r.supplement==auto{f.supplement}else{r.supplement}
      link(art-id(f.kind,art-num(f)),[#if lab!=none{[#lab ]}#art-num(f)])
    }else{r}
  }
  let deferred(k,artwork:false)=context{
    let rows=query(<journal-art>).map(m=>m.value).filter(r=>r.kind==k)
    if k==image and not artwork and (rows.len()>0 or present("figure-legends")){
      if query(<journal-art>).any(m=>m.value.kind==table){pagebreak(weak:true)}
      heading(numbering:none)[Figure legends]
    }
    for (i,r) in rows.enumerate(){
      if (artwork and i>0) or (k==table and (not artwork or query(<journal-art>).any(m=>m.value.kind==image))){pagebreak(weak:true)}
      if r.raw {r.body;continue}
      pdf.artifact([#metadata(none)#art-id(k,r.n)])
      if k==table or artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if artwork and k==image{none}else{r.alt})
          oni-figure(r.body,kind:r.kind,caption:r.title)
        }
      }else{
        block(width:100%,above:6pt,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])
      }
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let main-body() = {
    if ("abstract","abstract-background","abstract-methods","abstract-results","abstract-conclusions").any(present){
      heading(numbering:none)[Abstract]
      s("abstract")
      for (k,label) in (("abstract-background","Background"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusions","Conclusions")){
        if present(k){block([#strong[#label:] #s(k)])}
      }
    }
    if meta.keywords_list.len()>0 {
      block(width: 100%, above: lead, below: lead, [*Keywords:* #meta.keywords_list.join("; ")])
    }
    if ("practitioner-known","practitioner-adds","practitioner-implications").any(present){
      heading(numbering:none)[Practitioner Notes]
      for (k,label) in (("practitioner-known","What is currently known?"),("practitioner-adds","What this paper adds?"),("practitioner-implications","The implications for practitioners")){
        if present(k){heading(level:2,numbering:none,label);s(k)}
      }
    }
    if mode=="manuscript"{
      show figure.where(kind:image):record
      show figure.where(kind:table):record
      show table:record-table
      s("body")
    }else{s("body")}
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
  if mode == "title" {title(); if has(g("short_title")){block([Running title: #g("short_title")])}; identity(); if named{declarations()}}
  else if mode == "supplement" {title(t:[Supplementary material]); title(); s("supplement"); appendix(); if present("supplement") or present("appendix"){refs()}}
  else if mode == "figures" {
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    title(t:[Figures and tables]); title()
    {
      show text:_=>[]
      show raw:none
      show quote:q=>q.body
      show line:none
      show heading:_=>[]
      show math.equation:_=>[]
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
      show ref:_=>[]
      show table:record-table
      show figure.where(kind:image):record
      show figure.where(kind:table):record
      show table:record-table
      pdf.artifact({
        s("body")
        s("figures")
        s("tables")
      })
    }
    deferred(image,artwork:true)
    deferred(table,artwork:true)
  }
  else {
    title()
    if has(g("short_title")) {block(width:100%,[Running title: #g("short_title")])}
    if named {identity()}
    main-body()
      if mode=="review-copy" {appendix()} else if present("appendix"){notice("Appendices are submitted separately. Select Separate supplementary material to view or export them.","附录需单独提交。请选择独立补充材料查看或导出。","附錄需獨立提交。請選擇獨立補充資料查看或匯出。")}
      if named {declarations()}
    else {
      section("Ethics approval","ethics")
      section("Consent to participate","consent-participate")
      section("Data availability (anonymized)","data-availability-blind")
      section("AI use declaration",if present("ai-declaration-blind"){"ai-declaration-blind"}else{"ai-declaration"})
    }
      if mode=="manuscript"{
        show figure.where(kind:image):record
        show figure.where(kind:table):record
        show table:record-table
        s("figures")
        s("tables")
      }
      refs()
      if mode=="manuscript"{
        deferred(table)
        deferred(image)
        section("Figure captions","figure-legends")
      }
      if mode=="review-copy" {section("Supplementary material","supplement")} else {if present("supplement") {notice("Separate supplementary material is not included in this manuscript. Select Separate supplementary material to view or export it.","本稿件不包含独立补充材料。请选择“独立补充材料”查看或导出。","本稿件不包含獨立補充材料。請選擇「獨立補充材料」查看或匯出。")}}
      if mode=="review-copy" {section("Figures","figures");section("Tables","tables");section("Figure captions","figure-legends")}
    }
    }
}