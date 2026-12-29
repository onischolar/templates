#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  let named = not meta.is_blind and mode in ("complete","manuscript","cover")
  let authors = if named {meta.authors} else {()}
  let units(a) = a.affiliation_list.map(u=>if has(u.at("name_en",default:"")) {u.name_en} else {u.name}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  let lead = 15.6pt
  set par(justify:false,first-line-indent:0pt,leading:lead,spacing:lead)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:12pt+lead,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3).or(heading.where(level:4)):set text(weight:"regular",style:"italic")
  show figure:set block(above:lead,below:lead)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set footnote(numbering:n=>("*","†","‡","§","‖").at(calc.rem(n - 1,5))*(calc.floor((n - 1)/5)+1))
  set table(align:left+top,inset:(x:5pt,y:lead/2))
  show table.cell:set par(leading:lead,spacing:lead)
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:12pt,weight:"regular")
  show footnote.entry:set par(leading:15.6pt,first-line-indent:0pt)
  show footnote.entry:e=>context {
    if not query(<inline-body-note>).any(m=>m.value==e.note.location()) {e}
  }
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
      if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
      else {s("bib_manual")}
    }
  }
  let heading-title() = if has(meta.title) {
    block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))
  }
  let title-authors() = {
    heading-title()
    let degrees=meta.at("author_degrees",default:"").replace("; ",";").split(";")
    let positions=meta.at("author_titles",default:"").replace("; ",";").split(";")
    for (i,a) in authors.enumerate() {
      [#a.name#if has(degrees.at(i,default:"")) { [, #degrees.at(i)] } #if has(positions.at(i,default:"")) { [, #positions.at(i)] }]
      parbreak()
      for u in units(a) {u;parbreak()}
      if has(a.at("email",default:"")) {pair(if a.at("corresponding",default:false) {[Correspondence]}else{[Email]},a.email)}
      if has(a.at("orcid",default:"")) {pair([ORCID],a.orcid)}
    }
    if named {
      pair([Address],meta.at("correspondence_address",default:""))
      pair([Telephone],meta.at("correspondence_phone",default:""))
    }
  }
  let append() = context {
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
  let supplementary() = {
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
    if not silent and mode!="complete" {
      let kind=if f.kind==table {[Table]}else{[Figure]}
      let destination=if f.kind==table {[Separate tables]}else{[Separate figures]}
      block(width:100%,above:8pt,below:8pt,[
        #kind #if f.numbering!=none {numbering(f.numbering,art-number(f))} is submitted separately.
        Select Export mode → #destination to export it.
      ])
    }
  }
  let record-bare(t,silent:false) = pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],origin:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<submission-art>#if not silent {block(above:6pt,below:6pt,[Unnumbered table is submitted separately. Select Export mode → Separate tables.])}])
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
      if mode=="complete" or f.kind==table and false {link(art-anchor(f.kind,art-number(f)),value)}else{value}
    } else {r}
  }
  let deferred-art(kind)=context {
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if mode in ("figures","tables") and i>0 {pagebreak(weak:true)}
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
  let title-page() = {
    title-authors()
    if named {
      for (k,label) in (("acknowledgements",[Acknowledgments]),("disclaimer",[Credits and disclaimers]),("ai-disclosure",[AI use]),("author-justification",[Author justification])) {field(label,s(k))}
      let cois=("conflict-of-interest","funding","source-of-funding").filter(k=>has(s(k))).map(s)
      if cois.len()>0 {field([Conflicts of Interest and Source of Funding],cois.join([#parbreak()]))}
      for (k,label) in (("data-availability",[Data Availability Statement]),("author-contributions",[Author contributions]),("credit",[CRediT])) {field(label,s(k))}
    }
  }
  let abstract-part() = {
    heading(numbering:none)[Abstract]
    if has(s("abstract")) {s("abstract");parbreak()}
    for (label,k) in (([Context],"abstract-background"),([Objective],"abstract-objective"),([Design],"abstract-design"),([Setting],"abstract-setting"),([Participants],"abstract-participants"),([Intervention],"abstract-intervention"),([Main Outcome Measure(s)],"abstract-outcomes"),([Results],"abstract-results"),([Conclusions],"abstract-conclusions")) {
      if k=="abstract-design" {
        let design=("abstract-design","abstract-methods").filter(k=>has(s(k))).map(s)
        if design.len()>0 {pair(label,design.join([ ]))}
      }else{pair(label,s(k))}
    }
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
  }
  let method-note(level:2) = {
    let values=("ethics","consent","consent-publication").filter(k=>has(s(k))).map(s)
    if values.len()>0 {field([Human Participant Compliance Statement],values.join([#parbreak()]),level:level)}
  }
  let body() = {
    show figure.where(kind:image): record-art
    show figure.where(kind:table): record-art
    show table:t=>record-bare(t)
    show footnote:f=>context {
      pdf.artifact([#metadata(f.location())<inline-body-note>])
      [(#f.body)]
    }
    show table.cell:it=>{
      show footnote:f=>f
      it
    }
    field([Introduction],s("introduction"))
    field([Methods],s("methods"))
    let contents=s("body")
    let methods=([Methods],[METHODS],[Materials and Methods],[Materials and methods],[Method])
    let inserted=false
    let level=none
    if has(s("methods")) {method-note();inserted=true}
    if has(contents) {
      for el in contents.at("children",default:(contents,)) {
        if level!=none and el.func()==heading and el.depth<=level and not inserted {method-note(level:level+1);inserted=true}
        el
        if el.func()==heading and el.at("body",default:none) in methods and level==none {level=el.depth}
      }
    }
    if not inserted {method-note(level:if level==none{1}else{level+1})}
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Conclusions],s("conclusions"))
    field([Implications for Policy & Practice],s("implications"))
  }
  if mode=="cover" {
    field([Cover letter],s("cover-letter"))
    field([Publication history],s("publication-history"))
  } else if mode=="tables" {
    show footnote.entry: entry=>context {if not query(<submission-source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
    collect-body()
    deferred-art(table)
    s("tables")
  } else if mode=="figures" {
    show footnote.entry: entry=>context {if not query(<submission-source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
    collect-body()
    deferred-art(image)
    s("figures")
  } else if mode=="legends" {
    show footnote.entry:entry=>context {if not query(<submission-source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
    collect-body()
    capture-for-export(s("figures"))
    heading(numbering:none)[Figure legends]
    deferred-legends()
    if has(s("figure-legends")) {parbreak();s("figure-legends")}
  }
  else if mode=="supplement" {heading-title();append();supplementary()}
  else {
    title-page()
    if has(s("abstract")) or has(s("body")) {pagebreak(weak:true)}
    if ("abstract","abstract-background","abstract-objective","abstract-methods","abstract-design","abstract-setting","abstract-participants","abstract-intervention","abstract-outcomes","abstract-results","abstract-conclusions").any(k=>has(s(k))) {abstract-part()}
    body()
    if mode!="complete" and has(s("tables")){capture-for-export(s("tables"))}
    if has(s("bibliography")) or has(s("bib_manual")) {pagebreak(weak:true);refs()}
    if mode=="complete" {
      deferred-art(table)
      field([Tables],s("tables"))
      deferred-art(image)
      field([Figures],s("figures"))
      field([Figure legends],s("figure-legends"))
    } else {
      deferred-legends()
      field([Figure legends],s("figure-legends"))
      if has(s("tables")) {[Submit tables individually. Select Export mode → Separate tables.];parbreak()}
      if has(s("figures")) {[Submit figures individually. Select Export mode → Separate figures.];parbreak()}
    }
    field([Supplemental Digital Content],s("supplementary-description"))
    if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-references")) {
      if mode=="complete" {pagebreak(weak:true);append();supplementary()}
      else {[Upload Supplemental Digital Content separately. Select Export mode → Separate supplement.];parbreak()}
    }
    if mode=="complete" and named {field([Cover letter],s("cover-letter"));field([Publication history],s("publication-history"))}
  }
}
