#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  let named = not meta.is_blind and mode in ("complete","title-page","cover", "manuscript", "revision")
  let authors = if named {meta.authors} else {()}
  let units(a) = a.affiliation_list.map(u=>if has(u.at("name_en",default:"")) {u.name_en} else {u.name}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:20.7pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure:set block(above:8.7pt,below:8.7pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:4.35pt))
  show table.cell:set par(leading:8.7pt,spacing:8.7pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:5pt,first-line-indent:0pt)
  let field(label,value,level:1,numbered:false) = {
    if has(value) {
      heading(level:level,numbering:if numbered{"1.1"}else{none},label)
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
      if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}
      else {s("bib_manual")}
    }
  }
  let titlepage() = {
    show heading: set block(above:12pt,below:6pt,sticky:true)
    if has(meta.title) {block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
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
      pair([Running title],meta.at("running_title",default:""))
      pair([Trial registration],meta.at("trial_registration",default:""))
      pair([Present address],meta.at("present_address",default:""))
      field([Acknowledgments],("acknowledgements","funding","ai-disclosure").filter(k=>has(s(k))).map(s).join([#parbreak()]))
      field([Conflict of interest],s("conflict-of-interest"))
      field([Data availability],s("data-availability"))
      field([Ethics approval],s("ethics"))
      field([Informed consent],s("consent"))
      field([Consent for publication],if named{s("consent-publication")}else{s("anonymous-consent-publication")})
      field([Permission to reproduce],s("permission-to-reproduce"))
      field([Author contributions],s("author-contributions"))
      field([CRediT],s("credit"))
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
    if not silent and mode=="revision" {
      let kind=if f.kind==table {[Table]}else{[Figure]}
      block(width:100%,above:8pt,below:8pt,[#kind #if f.numbering!=none {numbering(f.numbering,art-number(f))} is submitted separately. Select Export mode → #if f.kind==table {[Separate tables]}else{[Separate figures]}.])
    }
  }
  let record-bare(t,silent:false) = pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],origin:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<submission-art>#if not silent {block(above:6pt,below:6pt,if mode=="revision" {[Unnumbered table is submitted separately. Select Export mode → Separate tables.]} else {[Unnumbered table appears after References.]})}])
  let capture-for-export(source) = {
    show figure: f=>if f.kind in (image,table) {record-art(f,silent:true)}
    show table: t=>record-bare(t,silent:true)
    show text:none
    show heading:none
    show ref:none
    show math.equation:none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
    show list:none
    show enum:none
    show parbreak:none
    source
  }
  let collect-body() = capture-for-export({
    for k in ("introduction","methods","body","results","discussion","conclusions") {s(k)}
    
  })
  show ref:r=>context {
    let f=r.element
    if f!=none and f.func()==figure and query(<submission-art>).any(m=>m.value.origin==f.location()) {
      let tag=if r.supplement==auto {f.supplement} else {r.supplement}
      let value=[#if tag!=none { [#tag ] }#numbering(f.numbering,art-number(f))]
      if mode=="complete" or f.kind==table and mode!="revision" {link(art-anchor(f.kind,art-number(f)),value)}else{value}
    } else {r}
  }
  let deferred-art(kind)=context {
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if item.n!=none {pdf.artifact([#metadata(none)#art-anchor(kind,item.n)])}
      let title=if item.n!=none {block(width:100%,above:8pt,below:5pt,sticky:kind==table,[
        #strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}
      ])}
      if kind==table {title;item.body} else {align(center,item.body);title}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
      item.footnotes
    }
  }
  let deferred-legends()=context {
    for item in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==image) {
      block(width:100%,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
      item.footnotes
    }
  }
  if mode=="title-page" {titlepage()}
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
    appendix()
    supplement()
    if not has(s("appendix")) and not has(s("supplementary")) and not has(s("supplementary-references")) { [No supplementary material has been entered.] }
  } else {
    if mode=="complete" or named {titlepage();pagebreak(weak:true)}
    if has(meta.title) {block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    let ab=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions","abstract-design","abstract-setting","abstract-participants","abstract-intervention","abstract-outcomes","abstract-discussion")
    if ab.any(k=>has(s(k))) {
      heading(numbering:none)[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      for (k,label) in (("abstract-background",[Background]),("abstract-objective",[Objective]),("abstract-design",[Design]),("abstract-setting",[Setting]),("abstract-participants",[Participants]),("abstract-intervention",[Intervention]),("abstract-outcomes",[Main outcome measures]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-discussion",[Discussion]),("abstract-conclusions",[Conclusions])) {
        if has(s(k)) {pair(label,s(k))}
      }
    }
    pair([Lived Experience or Public Contribution],s("lived-experience"))
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
    counter(heading).update(0)
    field([Introduction],s("introduction"),numbered:true)
    field([Materials and methods],s("methods"),numbered:true)
    field([Ethics approval],if named{s("ethics")}else{s("anonymous-ethics")},level:2,numbered:true)
    field([Informed consent],if named{s("consent")}else{s("anonymous-consent")},level:2,numbered:true)
    {
      show figure.where(kind:image):f=>if mode in ("revision","manuscript") {record-art(f)}else{f}
      show figure.where(kind:table):f=>if mode in ("revision","manuscript") {record-art(f)}else{f}
      show table:t=>if mode in ("revision","manuscript") {record-bare(t)}else{t}
      s("body")
    }
    parbreak()
    field([Results],s("results"),numbered:true)
    field([Discussion],s("discussion"),numbered:true)
    field([Conclusions],s("conclusions"),numbered:true)
    field([Consent for publication],if named{s("consent-publication")}else{s("anonymous-consent-publication")})
    field([Implications for nursing practice, research, policy and education],s("implications"),numbered:true)
    refs()
    if mode!="revision" {
      deferred-art(table)
      field([Tables],s("tables"))
    } else if has(s("tables")) {[Submit tables separately. Select Export mode → Separate tables.];parbreak()}
    if mode=="complete" {field([Figures],s("figures"))}
    else {
      deferred-legends()
      if has(s("figures")) {[Submit figures separately. Select Export mode → Separate figures.];parbreak()}
      context {if query(<submission-art>).any(m=>m.value.kind==image) {[Select Export mode → Separate figures to export body images.]}}
    }
    field([Figure legends],s("figure-legends"))
    if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-references")) {
      if mode=="complete" {pagebreak(weak:true);appendix();supplement()}
      else {[Submit the appendix and supporting files separately. Select Export mode → Separate supplement.];parbreak()}
    }
    if named and has(s("cover-letter")) {field([Cover letter],s("cover-letter"))}
  }
}
