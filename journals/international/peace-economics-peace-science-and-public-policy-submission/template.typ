#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:13pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:13pt)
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
    if not query(<export-table-note>).any(m=>m.value==e.note.location()) and not query(<abstract-omitted-note>).any(m=>m.value==e.note.location()){e}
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
      if mode=="manuscript" and p.number!=none{block(width:100%,above:6pt,below:6pt,align(left,[\[Place #p.number near here\]]))}
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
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
  let shorten(v)={
    let words=()
    for word in str(v).split(" "){
      if (words+(word,)).join(" ").len()<=50{words.push(word)}else{break}
    }
    words.join(" ")
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
    let cor=people.enumerate().filter(p=>p.last().at("corresponding",default:false)).map(p=>p.first())
    let emails=people.enumerate().filter(p=>has(p.last().at("email",default:""))).map(p=>p.first())
    let index=if cor.len()>0{cor.first()}else if emails.len()>0{emails.first()}else{none}
    for (i,a) in people.enumerate(){
      let details=("position","department","location").map(k=>a.at(k,default:"")).filter(has)+aff(a)
      let contact=("address","email","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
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
    if present("abstract"){
      heading(numbering:none)[Abstract]
      if mode=="complete"{s("abstract")}else{
        context if query(<abstract-omitted>).len()>0{notice([Figures, tables, and equations are not accepted in the abstract; see complete manuscript for these items.])}
        show figure:f=>pdf.artifact([#metadata(if f.kind==table{"table"}else{"image"})<abstract-omitted>])
        show table:t=>pdf.artifact([#metadata("bare-table")<abstract-omitted>])
        show math.equation:e=>pdf.artifact([#metadata("equation")<abstract-omitted>])
        show footnote:f=>context [#metadata(f.location())<abstract-omitted-note> #emph[Footnotes are not accepted in the abstract; see complete manuscript.]]
        s("abstract")
      }
      parbreak()
    }
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.map(k=>lower(k)).join("; ")])}
    if has(g("jel_codes")){block([#strong[JEL classification:] #g("jel_codes")])}
  }
  let declarations()={
    let safe(k)=if named{k}else{k+"-blind"}
    if named{
      section("Acknowledgments","acknowledgements")
      section("Author contributions","author-contributions")
      section("Conflict of interest","conflicts")
      section("Research funding","funding")
      section("Permissions","permissions")
    }
    section("Research ethics",safe("ethics"))
    section("Informed consent",safe("consent-participate"))
    section("Consent for publication",safe("consent-publication"))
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
  let summary-header()={
    block([#g("article_type",d:"Research Article")])
    title()
    let short=shorten(if has(g("short_title")){g("short_title")}else{meta.title})
    if has(short){block([#strong[Short title:] #short])}
    identity()
    if has(g("word_count")){block([#strong[Word count:] #g("word_count")])}
    context block([#strong[Figures:] #(query(figure.where(kind:image)).len()-query(<abstract-omitted>).filter(m=>m.value=="image").len()) #h(1em)#strong[Tables:] #(query(figure.where(kind:table)).len()-query(<abstract-omitted>).filter(m=>m.value=="table").len()) #h(1em)#strong[Supplementary material:] #if present("supplement"){[Yes]}else{[No]}])
  }
  if mode=="cover-letter"{
    title(t:[Cover letter])
    if named and present("cover-letter"){s("cover-letter")}
  }else if mode=="declarations"{
    title(t:[Ethical and legal declarations])
    title()
    declarations()
  }else if mode=="supplement"{
    title(t:[Supplementary material])
    if present("supplement"){s("supplement");refs()}
  }else{
    summary-header()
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
