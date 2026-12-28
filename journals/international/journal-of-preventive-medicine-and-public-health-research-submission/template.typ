#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  let named = not meta.is_blind and mode in ("complete","title-page","cover","manuscript")
  let authors = if named {meta.authors} else {()}
  let units(a) = a.affiliation_list.map(u=>if has(u.at("name_en",default:"")) {u.name_en} else {u.name}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  let lead = 8.7pt
  set par(justify:false,first-line-indent:0pt,leading:lead,spacing:lead)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:12pt+lead,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure:set block(above:lead,below:lead)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set footnote(numbering:"1")
  set table(stroke:none)
  set table(align:left+top,inset:(x:5pt,y:lead/2))
  show table.cell:set par(leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:5pt,first-line-indent:0pt)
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
    for (i,a) in authors.enumerate() {
      a.name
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
    if not silent and f.numbering!=none {
      let label=if f.kind==table {[Table]}else{[Figure]}
      block(width:100%,above:8pt,below:8pt,align(center,[Insert #label #numbering(f.numbering,art-number(f)) here]))
    } else if not silent {
      block(width:100%,above:8pt,below:8pt,[Add a numbered caption before submission.])
    }
  }
  let record-bare(t,silent:false) = pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],origin:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<submission-art>#if not silent {block(above:6pt,below:6pt,[Unnumbered table appears after References.])}])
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
      if mode=="complete" or f.kind==table and true {link(art-anchor(f.kind,art-number(f)),value)}else{value}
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
      pair([Running title],meta.at("running_title",default:""))
      pair([Abstract word count],meta.at("abstract_word_count",default:""))
      pair([Text word count],meta.at("word_count",default:""))
      pair([Number of tables],meta.at("table_count",default:""))
      pair([Number of figures],meta.at("figure_count",default:""))
      field([Funding],s("funding"))
      field([Conflict of Interest],s("conflict-of-interest"))
      field([Acknowledgements],s("acknowledgements"))
      field([Author Contributions],s("author-contributions"))
      field([CRediT],s("credit"))
    }
  }
  let abstract-part() = {
    heading(numbering:none)[Abstract]
    if has(s("abstract")) {s("abstract");parbreak()}
    if has(s("abstract-background")) or has(s("abstract-objective")) {
      pair([Objectives],("abstract-background","abstract-objective").filter(k=>has(s(k))).map(s).join([ ]))
    }
    for (label,k) in (([Methods],"abstract-methods"),([Results],"abstract-results"),([Conclusions],"abstract-conclusions")) {pair(label,s(k))}
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
  }
  let body() = {
    show figure.where(kind:image):record-art
    show figure.where(kind:table):record-art
    show table:t=>record-bare(t)
    field([Introduction],s("introduction"))
    field([Methods],s("methods"))
    field([Ethics statement],s("ethics"),level:2)
    field([Informed consent],s("consent"),level:2)
    s("body")
    parbreak()
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Conclusion],s("conclusions"))
  }
  let korean-summary() = {
    heading(numbering:none)[국문 요약]
    oni-passage("ko",s("korean-summary"))
  }
  if mode=="title-page" {title-page()}
  else if mode=="key-message" {field([Key Message],s("key-message"))}
  else if mode=="korean-summary" {korean-summary()}
  else if mode=="cover" {field([Cover letter],s("cover-letter"))}
  else if mode=="supplement" {heading-title();append();supplementary()}
  else if mode=="figures" {
    show footnote.entry: entry=>context {if not query(<submission-source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
    collect-body()
    deferred-art(image)
    s("figures")
  }
  else {
    if mode=="complete" or named {title-page();pagebreak(weak:true)}
    else {heading-title();if has(s("abstract")) or has(s("body")) {pagebreak(weak:true)}}
    if has(s("abstract")) or has(s("abstract-background")) or has(s("abstract-objective")) {abstract-part();pagebreak(weak:true)}
    body()
    field([Consent for publication],s("consent-publication"))
    field([Data availability],s("data-availability"))
    field([AI disclosure],s("ai-disclosure"))
    refs()
    deferred-art(table)
    field([Tables],s("tables"))
    if mode=="complete" {deferred-art(image);field([Figures],s("figures"))}
    else {
      deferred-legends()
      context {
        if query(<submission-art>).any(m=>m.value.kind==image) {
          block(width:100%)[Figures are submitted separately. Select Export mode → Separate figures.]
        }
      }
      if has(s("figures")) {[Submit the figures separately. Select Export mode → Separate figures.];parbreak()}
    }
    field([Figure legends],s("figure-legends"))
    if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-references")) {
      if mode=="complete" {pagebreak(weak:true);append();supplementary()}
      else {[Submit Supplemental Material separately. Select Export mode → Separate supplement.];parbreak()}
    }
    if has(s("key-message")) {
      if mode=="complete" {field([Key Message],s("key-message"))}
      else {[Submit the Key Message separately. Select Export mode → Key Message.];parbreak()}
    }
    if has(s("korean-summary")) {
      if mode=="complete" {korean-summary()}
      else {[Submit the Korean summary separately. Select Export mode → Korean summary.];parbreak()}
    }
    if mode=="complete" and named {field([Cover letter],s("cover-letter"))}
  }
}
