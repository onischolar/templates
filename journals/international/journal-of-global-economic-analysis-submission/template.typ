#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: (none, "(Continued)", "(Continued)"),repeat-caption:true)
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode!="supplement"
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1.5in,numbering:"1",number-align:bottom+center,footer-descent:56.5%)
  set text(font:("Book Antiqua", "Palatino")+latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.2in,all:true),leading:1.65pt,spacing:1.65pt,justify:true)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:2):set block(above:6pt,below:6pt)
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:3):set block(above:6pt,below:6pt)
  show heading.where(level:4):set text(weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:true,align(center,text(size:10pt,[
    #if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering). ])}
    #it.body
  ])))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(justify:true)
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
    for (i,f) in entries.enumerate(){block(width:100%,above:4pt,text(size:9pt,[#super(note-mark(i+1)) #f.body]))}
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(2pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(2pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,text(size:9pt,p.note))}
    }else if p.kind==image{
      p.body
      p.captions
      if p.note!=none{block(width:100%,above:4pt,text(size:9pt,p.note))}
      p.footnotes
    }else{oni-figure-layout(p)}
  })

  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  show raw.where(block:true):set text(size:8pt,font:("Courier New",)+mono-stack)
  show raw.where(block:true):set block(above:6pt,below:6pt)
  show link:set text(fill:rgb("000080"))
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,above:0pt,below:20pt,sticky:true,align(center,text(size:22pt,weight:"bold",t)))}
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:1.65pt,hanging-indent:.2in)}
    else{s("bib_manual")}
  }
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let identity()=if named{
    set par(first-line-indent:0pt)
    let author-details(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup() + ("department","location","address","email","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
    let names=people.enumerate().map(((i,a))=>{
      let details=author-details(a)
      [#smallcaps(a.name)#if details.len()>0{footnote(numbering:n=>numbering("a",i+1),details.join("; "))}]
    })
    if names.len()>0{block(width:100%,below:18pt,align(center,[By #names.join(", ",last:[ and ])]))}
    counter(footnote).update(0)
    for (title,key) in (("Contact details","contact-details"),("Present address","present-address"),("Author note","author-note")){
      if present(key){block([#strong(title): #s(key)])}
    }
  }
  let abstract()={
    set par(first-line-indent:0pt)
    if present("abstract"){block(width:100%,below:12pt,inset:(left:.2in,right:.2in),text(style:"italic",s("abstract")))}
    if has(g("jel_codes")){block(width:100%,below:12pt,inset:(left:.2in,right:.2in),text(size:10pt,[JEL codes: #g("jel_codes")]))}
    if meta.keywords_list.len()>0{block(width:100%,below:12pt,inset:(left:.2in,right:.2in),text(size:10pt,[Keywords: #meta.keywords_list.map(k=>upper(k.slice(0,1))+k.slice(1)).join("; ")]))}
  }
  let declarations()={
    let safe(k)=if named{k}else{k+"-blind"}
    if named{
      section("Acknowledgements","acknowledgements")
      section("Funding","funding")
      section("Author contributions","author-contributions")
      section("Conflicts of interest","conflicts")
    }
    section("Ethics approval",safe("ethics"))
    section("AI disclosure",safe("ai-declaration"))
    section("Data availability",safe("data-availability"))
  }
  let appendix()=if present("appendix"){
    let material=s("appendix")
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    counter(heading).update(0)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      pagebreak(weak:true)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(numbering:(..n)=>if n.pos().len()==1{if cuts.len()>1{[Appendix #letter.]}else{[Appendix. ]}}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        if cuts.len()==0{heading(level:1,numbering:none)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }

  if mode=="supplement"{
    title(t:[Supplementary material for #meta.title])
    if present("supplement"){s("supplement");refs()}
  }else{
    title()
    identity()
    abstract()
    s("body")
    s("figures")
    s("tables")
    declarations()
    refs()
    appendix()
    if mode=="complete"{
      section("Supplementary material","supplement")
    }else{
      if present("supplement"){notice([Supplementary material is supplied as a separate file.])}
    }
  }
}
