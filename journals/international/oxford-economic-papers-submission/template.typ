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
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:13pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:13pt)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,[
    #if it.numbering!=none{[#it.supplement #context it.counter.display(it.numbering). ]}
    #it.body
  ]))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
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
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let alt-line(p)={
    let descriptions=graphic-alt(p.body).filter(v=>has(v) and v!=number-text(p.title))
    block(width:100%,above:3pt,below:4pt,align(left,[Alt text: #if descriptions.len()>0{descriptions.join("; ")}else{[Add an informative description of this figure.]}]))
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else if p.kind==image{
      p.body
      p.captions
      alt-line(p)
      if p.note!=none{block(width:100%,above:4pt,p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })

  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,above:6pt,below:9pt,sticky:true,text(size:16pt,weight:"bold",t))}
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
    let cor=people.enumerate().filter(p=>p.last().at("corresponding",default:false)).map(p=>p.first())
    let emails=people.enumerate().filter(p=>has(p.last().at("email",default:""))).map(p=>p.first())
    let index=if cor.len()>0{cor.first()}else if emails.len()>0{emails.first()}else{none}
    for (i,a) in people.enumerate(){
      let details=("position","department","location").map(k=>a.at(k,default:"")).filter(has)+aff(a)
      let contact=(if i==index{("Corresponding author",)}else{()})+("address","email","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,sticky:true,[
        #strong(a.name)#if i==index{text("*")}#if i==0 and present("author-note"){footnote(numbering:"a",s("author-note"))}
        #if (details+contact).len()>0{[ — #(details+contact).join("; ")]}
      ])
    }
    for (label,key) in (("Contact details","contact-details"),("Present address","present-address")){
      if present(key){block([#strong(label): #s(key)])}
    }
  }

  let abstract()={
    if present("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(g("jel_codes")){block([#strong[JEL classification:] #g("jel_codes")])}
  }
  let declarations()={
    let safe(k)=if named{k}else{k+"-blind"}
    if named{
      section("Funding","funding")
      section("Acknowledgements","acknowledgements")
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
    title(t:[Cover letter])
    if named and present("cover-letter"){s("cover-letter")}
  }else if mode=="title"{
    title()
    identity()
  }else if mode=="supplement"{
    title(t:[Supplementary material])
    if present("supplement"){s("supplement");refs()}
  }else{
    title()
    identity()
    abstract()
    s("body")
    s("figures")
    s("tables")
    appendix()
    declarations()
    refs()
    if mode=="complete"{
      section("Supplementary material","supplement")
      if named{section("Cover letter","cover-letter")}
    }else{
      if present("supplement"){notice([Supplementary material is supplied as a separate file.])}
      if named and present("cover-letter"){notice([The cover letter is supplied separately.])}
    }
  }
}
