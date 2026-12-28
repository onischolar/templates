#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  set footnote.entry(separator:none) if mode in ("figures","tables",)
  let named = not meta.is_blind and mode in ("complete","title-page","cover","manuscript")
  let authors = if named {meta.authors} else {()}
  let units(a) = a.affiliation_list.map(u=>if has(u.at("name_en",default:"")) {u.name_en} else {u.name}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show figure:set block(above:15.6pt,below:15.6pt)
  set figure.caption(position:top)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:7.8pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,first-line-indent:0pt)
  let field(label,value,level:1) = {
    if has(value) {
      heading(level:level,numbering:none,label)
      value
      parbreak()
    }
  }
  let pair(label,value) = {
    if has(value) {
      [*#label:* #value]
      parbreak()
    }
  }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering:none)[References]
      if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
      else {s("bib_manual")}
    }
  }
  let titlepage() = {
    set par(first-line-indent:0pt)
    show heading: set block(above:27.6pt,below:15.6pt,sticky:true)
    if has(meta.title) {block(width:100%,sticky:true,below:12pt,align(center,text(size:12pt,weight:"bold",meta.title)))}
    for a in authors {
      a.name
      parbreak()
      for u in units(a) {u;parbreak()}
      if has(a.at("email",default:"")) {pair(if a.at("corresponding",default:false) {[Correspondence]}else{[Email]},a.email)}
      if has(a.at("orcid",default:"")) {pair([ORCID],a.orcid)}
    }
    if named {
      pair([Address],meta.at("correspondence_address",default:""))
      pair([Telephone],meta.at("correspondence_phone",default:""))
      pair([Present address],meta.at("present_address",default:""))
      field([Acknowledgments],s("acknowledgements"))
      field([Financial disclosure],s("conflict-of-interest"))
      field([Funding],s("funding"))
      field([Data availability],s("data-availability"))
      field([Ethics approval],s("ethics"))
      field([Informed consent],s("consent"))
      field([Consent for publication],if named{s("consent-publication")}else{s("anonymous-consent-publication")})
      field([AI disclosure],s("ai-disclosure"))
    }
  }
  let appendix() = context {
    if has(s("appendix")) {
      let hs=counter(heading).get()
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      let items=s("appendix").at("children",default:(s("appendix"),))
      if not items.any(it=>it.func()==heading and it.depth==1) {heading[Additional details]}
      s("appendix")
      counter(heading).update(hs)
    }
  }
  let supplement() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Supplementary material],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  let art-number(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let art-anchor(kind,n)=label("submission-art-" + (if kind==table {"table"} else {"figure"}) + "-" + str(n))
  let record-art(f,silent:false)=context {
    let p=oni-parts(f)
    if p==none { if not silent {return f};return }
    pdf.artifact([#metadata((kind:f.kind,n:art-number(f),numbering:f.numbering,supplement:f.supplement,origin:f.location(),body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if not silent and f.kind!=table and f.numbering!=none {
      block(width:100%,above:8pt,below:8pt,[Figure #numbering(f.numbering,art-number(f)) is submitted separately. Select Export mode → Separate figures.])
    }
  }
  let record-bare(t,silent:false) = pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],origin:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<submission-art>#if not silent {block(above:6pt,below:6pt,[Unnumbered table appears after References.])}])
  let capture-for-export(source) = {
    show figure: f=>if f.kind in (image,table) {record-art(f,silent:true)}
    show table: t=>record-bare(t,silent:true)
    show selector(text).or(raw).or(quote):none
    show heading:none
    show ref:none
    show math.equation:none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
    show list:none
    show enum:none
    show parbreak:none
    pdf.artifact(source)
  }
  let collect-body() = capture-for-export({
    for k in ("introduction","methods","body","results","discussion","conclusions") {s(k)}
    appendix()
  })
  show ref:r=>context {
    let f=r.element
    if f!=none and f.func()==figure and query(<submission-art>).any(m=>m.value.origin==f.location()) {
      let tag=if r.supplement==auto {f.supplement} else {r.supplement}
      let value=[#if tag!=none { [#tag ] }#numbering(f.numbering,art-number(f))]
      if mode=="complete" or f.kind==table and true {link(art-anchor(f.kind,art-number(f)),value)}else{value}
    } else {r}
  }
  let deferred-art(kind)=context {
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if mode in ("figures","tables") and i>0 {pagebreak(weak:true)}
      if kind==table and (mode!="tables" or i>0) {pagebreak(weak:true)}
      if item.n!=none {pdf.artifact([#metadata(none)#art-anchor(kind,item.n)])}
      let title=if item.n!=none {block(width:100%,above:8pt,below:5pt,sticky:kind==table,[
        #strong[#item.supplement #numbering(item.numbering,item.n)]#linebreak()#if item.title!=none {emph(item.title)}
      ])}
      if kind==table {title;item.body} else {title;align(center,item.body)}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
      item.footnotes
    }
  }
  let deferred-legends()=context {
    for item in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==image) {
      block(width:100%,[#strong[#item.supplement #numbering(item.numbering,item.n)]#linebreak()#if item.title!=none {emph(item.title)}])
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
      item.footnotes
    }
  }
  let contributions()={
    let vals=("author-contributions","credit").filter(k=>has(s(k)))
    if vals.len()>0 {
      heading(numbering:none)[Author contribution information for the submission system]
      for k in vals {field(if k=="credit"{[CRediT]}else{[Author contributions]},s(k),level:2)}
    }
  }
  if mode=="contributions" {contributions()}
  else if mode=="title-page" {titlepage()}
  else if mode=="figures" {
    show footnote.entry: entry=>context {if not query(<submission-source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
    collect-body()
    deferred-art(image)
    s("figures")
  }
  else if mode=="tables" {
    show footnote.entry: entry=>context {if not query(<submission-source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
    collect-body()
    deferred-art(table)
    s("tables")
  }
  else if mode=="cover" {field([Cover letter],s("cover-letter"))}
  else if mode=="supplement" {
    if has(meta.title) {strong(meta.title);parbreak()}
    supplement()
    if not has(s("supplementary")) and not has(s("supplementary-references")) { [No supplementary material has been entered.] }
  } else {
    if mode=="complete" or named {titlepage();if named and ("author-contributions","credit").any(k=>has(s(k))){pagebreak(weak:true);contributions()};pagebreak(weak:true)}
    if has(meta.title) {block(width:100%,sticky:true,below:12pt,align(center,text(size:12pt,weight:"bold",meta.title)))}
    let ab=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if ab.any(k=>has(s(k))) {
      heading(numbering:none)[Abstract]
      if has(s("abstract")) {set par(first-line-indent:0pt);s("abstract");parbreak()}
      let av=ab.filter(k=>k!="abstract" and has(s(k))).map(s)
      if av.len()>0 {av.join([ ]);parbreak()}
    }
    pair([Trial registration],meta.at("trial_registration",default:""))
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
    if ab.any(k=>has(s(k))) and ("body","introduction","methods","results","discussion").any(k=>has(s(k))){pagebreak(weak:true);if has(meta.title){block(width:100%,align(center,strong(meta.title)))}}
    if has(s("introduction")) {s("introduction");parbreak()}
    field([Materials and methods],s("methods"))
    field([Ethics approval],if named{s("ethics")}else{s("anonymous-ethics")},level:2)
    field([Informed consent],if named{s("consent")}else{s("anonymous-consent")},level:2)
    {
      show figure.where(kind:image):record-art
      show figure.where(kind:table):record-art
      show table:t=>record-bare(t)
      show heading.where(level:1):it=>if it.body in ([Introduction],[INTRODUCTION]){[]}else{it}
      if has(s("body")){oni-run-in-headings(s("body"))}
    }
    parbreak()
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Conclusions],s("conclusions"))
    field([Consent for publication],if named{s("consent-publication")}else{s("anonymous-consent-publication")})
    field([Application to school nursing practice],s("school-nursing-application"))
    field([Implications],s("implications"))
    {
      show figure.where(kind:image):record-art
      show figure.where(kind:table):record-art
      show table:t=>record-bare(t)
      appendix()
    }
    refs()
    deferred-art(table)
    if has(s("tables")) {
      show figure.where(kind:table):f=>{pagebreak(weak:true);f}
      field([Tables],s("tables"))
    }
    if mode=="complete" {deferred-art(image);field([Figures],s("figures"))}
    else {
      deferred-legends()
      if has(s("figures")) {[Submit figures as individual artwork files. Select Export mode → Separate figures.];parbreak()}
      context {if query(<submission-art>).any(m=>m.value.kind==image) {[Select Export mode → Separate figures to export body images.]}}
    }
    field([Figure legends],s("figure-legends"))
    if has(s("supplementary")) or has(s("supplementary-references")) {
      if mode=="complete" {pagebreak(weak:true);supplement()}
      else {[Submit supporting files separately. Select Export mode → Separate supplement.];parbreak()}
    }
    if named and has(s("cover-letter")) {field([Cover letter],s("cover-letter"))}
  }
}
