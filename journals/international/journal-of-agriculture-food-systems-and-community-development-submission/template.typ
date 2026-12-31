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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>[#strong(h.body). ]
  show heading.where(level:5):h=>[#strong(emph(h.body)). ]
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering)]);parbreak()}
    emph(it.body)
  }))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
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
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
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
  let title(t:meta.title)=if has(t){block(width:100%,above:6pt,below:15.6pt,sticky:true,align(center,strong(t)))}
  let refs()=if present("bibliography") or present("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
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
        #strong(a.name)#if i==index{text("*")}
        #if (details+contact).len()>0{[ — #(details+contact).join("; ")]}
      ])
    }
    for (label,key) in (("Contact details","contact-details"),("Present address","present-address")){
      if present(key){block([#strong(label): #s(key)])}
    }
  }

  let abstract()={
    set par(first-line-indent:0pt)
    if present("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let title-page()={
    set par(first-line-indent:0pt)
    title()
    identity()
    if named{
      if has(g("coauthor_emails")){block([Co-author email publication: #g("coauthor_emails")])}
      section("Author Note","author-note")
      section("Funding Disclosure","funding")
      section("Acknowledgments","acknowledgements")
      section("Conflicts of interest","conflicts")
      section("Author contributions","author-contributions")
      section("Ethics approval","ethics")
      section("AI declaration","ai-declaration")
      section("Data availability","data-availability")
    }
  }
  let neutral-statements()={
    if not named{
      section("Ethics approval","ethics-blind")
      section("AI declaration","ai-declaration-blind")
      section("Data availability","data-availability-blind")
    }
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
        set heading(numbering:none)
        show heading.where(level:1):set heading(numbering:_=>if cuts.len()>1{[Appendix #letter]}else{[Appendix]})
        if cuts.len()==0{heading(level:1,numbering:none)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }

  if mode=="title"{
    title-page()
  }else if mode=="supplement"{
    title(t:[Supplementary material])
    if present("supplement"){s("supplement");refs()}
  }else{
    if mode=="complete"{
      title-page()
      pagebreak(weak:true)
    }
    title()
    if named and mode!="complete"{
      identity()
      if ("author-note","funding","acknowledgements","conflicts","author-contributions","ethics","ai-declaration","data-availability").any(present){notice([Author declarations are supplied on the separate title page.])}
    }
    abstract()
    oni-run-in-headings(s("body"))
    s("figures")
    s("tables")
    neutral-statements()
    refs()
    appendix()
    if mode=="complete"{section("Supplementary material","supplement")}
    else if present("supplement"){notice([Supplementary material is supplied as a separate file.])}
  }
}
