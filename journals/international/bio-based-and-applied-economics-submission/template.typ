#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode!="supplement"
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document") if mode in ("manuscript","complete")
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:13pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:13pt)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,[
    #if it.numbering!=none{[#it.supplement #context it.counter.display(it.numbering). ]}
    #it.body
  ]))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set par.line(numbering:none)
  show table.cell:set par.line(numbering:none)
  show figure.where(kind:table):set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show figure.caption:set par.line(numbering:none)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:set text(size:10pt)
  set footnote(numbering:"1")
  show footnote.entry:e=>context{
    if not query(<export-table-note>).any(m=>m.value==e.note.location()){e}
  }
  let find-notes(c)={
    if c==none{return ()}
    if c.func()==footnote{return (c,)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(find-notes).flatten()
  }
  let note-mark(n)=numbering("a",n)
  let table-body(body,after:none)={
    set par.line(numbering:none)
    let entries=find-notes(body)
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context [#metadata(f.location())<export-table-note>#super(note-mark(counter("export-table-note").get().first()))]
      }
      body
    }
    if after!=none{after}
    for (i,f) in entries.enumerate(){block(width:100%,above:4pt,[#super(note-mark(i+1)) #f.body])}
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      set par.line(numbering:none)
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else if p.kind==image{
      if p.above{p.captions;v(6pt,weak:true)}
      p.body
      if not p.above{p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })

  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,above:6pt,below:9pt,sticky:true,text(size:16pt,weight:"bold",t))}
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let identities()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
    let all=people.map(aff).flatten().dedup()
    if people.len()>0{
      block(people.map(a=>[#a.name#if aff(a).len()>0{super(aff(a).map(x=>numbering("a",all.position(v=>v==x)+1)).join(","))}]).join(", "))
      for (i,x) in all.enumerate(){block([#super(numbering("a",i+1)) #x])}
    }
  }
  let contact()=if named{
    let cor=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.filter(a=>has(a.at("email",default:"")))
    let chosen=if cor.len()>0{cor}else if fallback.len()>0{(fallback.first(),)}else{()}
    for a in chosen{
      let details=("department","location","address","email","phone","orcid","present_address").map(k=>a.at(k,default:"")).filter(has)
      block([#strong[Corresponding author:] #a.name#if details.len()>0{[ — #details.join("; ")]}])
    }
    for a in people{
      let details=("address","email","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0 and not chosen.contains(a){block([#a.name — #details.join("; ")])}
    }
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let abstract()={
    if present("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(g("jel_codes")){block([#strong[JEL codes:] #g("jel_codes")])}
  }
  let title-sheet()={
    set par.line(numbering:none)
    title()
    identities()
    abstract()
    contact()
    if has(g("submission_date")){block([Submission date: #g("submission_date")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if named{
      section("Acknowledgements","acknowledgements")
      section("Funding","funding")
      section("Competing interests","conflicts")
      section("Author contributions","author-contributions")
      section("Author note","author-note")
    }
  }
  let declarations()={
    let safe(k)=if named{k}else{k+"-blind"}
    section("Ethics approval",safe("ethics"))
    section("Data availability statement",safe("data-availability"))
    section("Declaration of generative AI and AI-assisted technologies",safe("ai-declaration"))
  }
  let appendix()=if present("appendix"){
    let material=s("appendix")
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    counter(heading).update(0)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        if cuts.len()==0{heading(level:1,numbering:none)[Appendix #letter]}
        pieces.slice(start,end).join()
      }
    }
  }

  if mode=="cover-letter"{
    set par.line(numbering:none)
    title(t:[Cover letter])
    title()
    if named{ s("cover-letter"); section("Suggested reviewers","suggested-reviewers"); section("Opposed reviewers","opposed-reviewers") }
  }else if mode=="title"{
    title-sheet()
  }else if mode=="highlights"{
    set par.line(numbering:none)
    title(t:[Highlights])
    s("highlights")
  }else if mode=="supplement"{
    title(t:[Supplementary material])
    if present("supplement"){s("supplement");refs()}
  }else{
    if mode=="complete"{title-sheet();pagebreak(weak:true)}
    title()
    if named and mode!="complete"{identities();contact()}
    abstract()
    if has(g("word_count")){block([Word count: #g("word_count")])}
    s("body")
    s("figures")
    s("tables")
    declarations()
    if mode!="complete"{
      let notices=()
      if named and ("acknowledgements","funding","conflicts","author-contributions","author-note").any(present){notices.push([Author information and declarations are supplied on the separate title page.])}
      if present("highlights"){notices.push([Highlights are supplied as a separate file.])}
      if present("supplement"){notices.push([Supplementary material is supplied as a separate file.])}
      if named and (present("cover-letter") or present("suggested-reviewers") or present("opposed-reviewers")){notices.push([The cover letter and reviewer suggestions are supplied separately.])}
      if notices.len()>0{notice(notices.join(" "))}
    }
    refs()
    appendix()
    if mode=="complete"{
      section("Highlights","highlights")
      section("Supplementary material","supplement")
      if named{section("Cover letter","cover-letter");section("Suggested reviewers","suggested-reviewers");section("Opposed reviewers","opposed-reviewers")}
    }
  }
}
