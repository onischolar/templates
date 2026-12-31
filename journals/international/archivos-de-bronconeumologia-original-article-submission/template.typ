#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"complete")
  let art=m("article_type",default:"Original article")
  let lead=14.3pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:("Arial","Liberation Sans")+latin-sans,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:lead+4pt,below:lead)
  show heading.where(level:2):set text(style:"italic")
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead,first-line-indent:0pt)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let notes-of(c)=if c==none{()}else if c.func()==footnote{(c.body,)}else{c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  let capture-tables(doc)={
    show:oni-figures
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<arch-table>])
      block(width:100%,[Table #if n!=none{n} appears after References.])
    }
    show table:t=>pdf.artifact([#metadata((n:none,body:t,title:none,translated:none,note:none,footnotes:none))<arch-table> Unnumbered table appears after References.])
    doc
  }
  let replay-tables()=context for p in query(<arch-table>).map(m=>m.value){
    let label=if p.n!=none{[Table #p.n. #p.title]}else{p.title}
    if label!=none{block(width:100%,sticky:true,label)}
    counter("arch-table-note").update(0)
    {
      show footnote:n=>{counter("arch-table-note").step();context [#super(numbering("a",counter("arch-table-note").get().first()))#metadata(n.location())<arch-note-hidden>]}
      p.body
    }
    if p.note!=none{block(p.note)}
    for (i,n) in notes-of(p.body).enumerate(){block(width:100%,[#super(numbering("a",i+1)) #n])}
    if p.translated!=none{block(p.translated)}
    p.footnotes
  }
  show footnote.entry:e=>context if not query(<arch-note-hidden>).any(m=>m.value==e.note.location()){e}
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has)
  let orgs=authors.map(units).flatten().dedup()
  let declared(key,label,status,none-text)={
    heading(numbering:none,label)
    if has(s(key)){s(key)}
    else if m(status,default:"unspecified")=="none" and named{none-text}
    parbreak()
  }
  let authorship()={
    field([Article type:],art)
    title()
    if named{
      if authors.len()>0{
        authors.map(a=>[
          #a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}
          #if has(a.at("orcid",default:"")){[ (#a.orcid)]}
        ]).join([, ]);parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{
        field([Corresponding author:],a.name)
        field([Email:],a.at("email",default:""))
      }
      field([Address:],m("correspondence_address"))
      field([Telephone:],m("correspondence_phone"))
      pagebreak(weak:true)
      heading(numbering:none,[Final declarations])
      declared("funding",[Funding of the research],"funding_status",[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.])
      part("funder-role",[Role of the funder])
      declared("conflict-of-interest",[Conflicts of interest],"conflict_status",[The authors declare no conflicts of interest that may influence the content of the manuscript.])
    }
    declared("ai-disclosure",[Use of artificial intelligence tools],"ai_status",[No artificial intelligence tools were used.])
    if named{
      part("author-contributions",[Contribution of each author])
      part("acknowledgements",[Acknowledgements])
      part("researcher-list",[List of researchers])
    }
  }
  let abstract()={
    let sections=(("abstract-objectives",[Objectives:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusions:]))
    let any=has(s("abstract")) or sections.any(p=>has(s(p.first())))
    if any{
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in sections{field(label,s(k))}
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    if art=="Original article" and (any or meta.keywords_list.len()>0) and has(s("body")){pagebreak(weak:true)}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let visual()={
    show figure.where(kind:image):set figure(numbering:none)
    part("graphical-abstract",[Graphical abstract])
  }
  let supplement()={
    part("appendix",[Appendix])
    part("supplementary",[Supplementary material])
  }
  if mode=="authorship"{authorship()}
  else if mode=="cover"{
    title()
    if named{part("cover-letter",[Cover letter])}
  }else if mode=="visual"{visual()}
  else if mode=="supplement"{supplement()}
  else{
    if mode=="complete" and named{authorship();pagebreak(weak:true)}
    title()
    abstract()
    capture-tables([#s("body")#s("tables")])
    refs()
    context if query(<arch-table>).len()>0{heading(numbering:none,[Tables]);replay-tables()}
    part("figures",[Figures])
    part("figure-legends",[Figure legends])
    if mode=="complete"{
      if not named{part("ai-disclosure",[Use of artificial intelligence tools])}
      visual()
      supplement()
      if named{part("cover-letter",[Cover letter])}
    }else{
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
      if has(s("appendix")) or has(s("supplementary")){[Supplementary material is supplied separately.]}
    }
  }
}
