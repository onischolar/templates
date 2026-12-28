#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let journal=m("journal",default:"radiology")
  let flagship=journal=="radiology"
  let out=m("output",default:"manuscript")
  let blind=m("is_blind",default:false)
  let identified=out!="figures" and not blind
  let art=m("article_type",default:"Original research")
  let authors=if identified{m("authors",default:())}else{()}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let title=m("title")
  set document(title:title,author:authors.map(a=>a.at("name",default:"")).filter(has))
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:14.3pt,spacing:14.3pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:14.3pt,below:14.3pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  set figure(gap:6pt)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:5pt,spacing:5pt)
  show table.cell:set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)")
  let field(l,v)=if has(v){block(width:100%,[#strong(l) #v])}
  let section(l,k)=if has(s(k)){heading(numbering:none,l);s(k)}
  let full-title()={
    if has(title){block(width:100%,strong(title))}
    if authors.len()>0{
      block(width:100%,authors.enumerate().map(((i,a))=>{
        let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
        let degree=m("author_degrees").split(";").at(i,default:"")
        if not has(degree){degree=a.at("degree",default:"")}
        [#a.at("name",default:"")#if has(degree){[, #degree]}#if marks.len()>0{super(marks.join(","))}]
      }).join([, ]))
    }
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
    if identified{
      field([Institution address:],m("origin_address"))
      for a in authors.filter(x=>x.at("corresponding",default:false)){
        field([Corresponding author:],a.at("name",default:""))
        field([Email:],a.at("email",default:""))
      }
      field([Complete postal address:],m("corresponding_address"))
      field([Funding:],s("funding"))
      field([Conflict of interest:],s("conflict-of-interest"))
      field([Acknowledgments:],s("acknowledgements"))
      field([Data sharing statement:],s("data-availability"))
    }
    if has(title) or authors.len()>0{field([Manuscript Type:],art)}
    field([Word Count for Text:],m("word_count"))
  }
  let abstract=(("abstract-background",[Background:]),("abstract-purpose",[Purpose:]),("abstract-methods",[Materials and Methods:]),("abstract-results",[Results:]),("abstract-conclusion",[Conclusion:]))
  let body-exists=has(s("body")) or has(s("abstract")) or abstract.any(x=>has(s(x.first()))) 
  set footnote.entry(separator: none) if out == "figures"
  show footnote.entry: e => context if out != "figures" or not query(<proof-source-note>).any(m => m.value == e.note.location()) { e }
  let figures-proof() = {
    {
      show figure.where(kind: image): f => context {
        let p = oni-parts(f)
        let n = if f.numbering == none { none } else { numbering(f.numbering, ..f.counter.at(f.location())) }
        pdf.artifact([#metadata((n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},
          title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},
          translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<proof-image>])
      }
      show image: it => pdf.artifact([#metadata((n:none,supplement:none,body:it,title:none,translated:none,note:none,footnotes:none))<proof-image>])
      show figure.where(kind: table).or(table): none
      show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak, quote, line, rect): none
      show footnote: f => context { pdf.artifact([#metadata(f.location())<proof-source-note>]) }
      pdf.artifact({
        for k in ("summary","key-results","abstract","abstract-background","abstract-purpose","abstract-methods","abstract-results","abstract-conclusion","body") { if has(s(k)){s(k)} }
        if not flagship and has(s("anonymized-acknowledgments")){s("anonymized-acknowledgments")}
        for k in ("figure-legends","tables","figures","appendix") { if has(s(k)){s(k)} }
      })
    }
    context {
      let items = query(<proof-image>).map(m => m.value)
      if items.len()>0 { heading(numbering:none)[Figures] }
      for item in items {
        align(center,item.body)
        if item.n!=none or item.title!=none { block(width:100%,above:5pt,below:5pt,[#if item.n!=none{[#item.supplement #item.n. ]}#item.title]) }
        for c in (item.translated,item.note) { if c!=none{block(width:100%,c)} }
        item.footnotes
        parbreak()
      }
      if items.len()==0 and not has(s("figure-legends")){[No figures are present in the manuscript.]}
    }
    {
      show figure.where(kind:image).or(figure.where(kind:table),table,image):none
      section([Figure Legends],"figure-legends")
    }
  }
  if out=="title"{full-title()}
  else if out=="figures"{
    figures-proof()
  }else{
    if out=="preview" and (has(title) or authors.len()>0){full-title();if body-exists{pagebreak(weak:true)}}
    if out=="manuscript" and identified {
      full-title()
    }else{
      if has(title){block(width:100%,strong(title))}
      if has(title){field([Article Type:],art)}
    }
    if has(s("summary")){field([Summary Statement:],strong(s("summary")))}
    if has(s("key-results")){section(if flagship{[Key Results]}else{[Key Points]},"key-results")}
    if has(m("abbreviations")){field([Abbreviations:],m("abbreviations"))}
    if (has(title) or has(s("summary")) or has(s("key-results"))) and body-exists{pagebreak(weak:true)}
    if has(s("abstract")) or abstract.any(x=>has(s(x.first()))){
      if art!="Research letter"{heading(numbering:none,[Abstract])}
      if has(s("abstract")){s("abstract")}
      for (k,l) in abstract{
        if has(s(k)){
          if art=="Review" or art=="Research letter" or (k=="abstract-background" and not flagship){s(k)}else{field(l,s(k))}
        }
      }
    }
    if has(s("body")){
      set par(spacing:22.55pt)
      show heading:set block(above:28pt,below:14.3pt)
      s("body")
    }
    if not flagship{section([Acknowledgments],"anonymized-acknowledgments")}
    if identified and out!="preview" and out!="manuscript"{section([Acknowledgments],"acknowledgements")}
    if has(s("bibliography")){
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:11pt,leading:14.3pt,entry-spacing:14.3pt)
    }
    if has(s("figure-legends")) or (has(s("figures")) and out=="manuscript"){
      heading(numbering:none,[Figure Legends])
      if has(s("figure-legends")){s("figure-legends")}
    }
    if has(s("figures")) and out=="manuscript"{
      show figure.where(kind:image):it=>{
        let p=oni-parts(it)
        if p==none{it}else{p.captions;if p.note!=none{p.note};[Source artwork is not included here. Choose Output → Figures to export a figure proof or Complete private preview to see the full manuscript.];p.footnotes}
      }
      s("figures")
    }
    if has(s("tables")){
      pagebreak(weak:true)
      show figure.where(kind:table):it=>{
        pagebreak(weak:true)
        let p=oni-parts(it)
        if p==none{it}else{p.captions;p.body;if p.note!=none{p.note};p.footnotes}
      }
      s("tables")
    }
    if has(s("figures")) and out=="preview"{pagebreak(weak:true);s("figures")}
    if has(s("appendix")){pagebreak(weak:true);s("appendix")}
  }
}
