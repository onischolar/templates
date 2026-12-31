#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let endnote=true
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,header:context{set text(size:12pt);grid(columns:(1fr,auto),gutter:12pt,[],str(counter(page).get().first()))},footer:none)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=1.8pt
  let paragraph-gap=3pt
  set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:1.5pt,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead*2,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(size:12pt,style:"normal",weight:"bold")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:4):set text(weight:"bold")
  show heading.where(level:5):set text(style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(weight:"bold")
  show figure.caption:set align(center)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:paragraph-gap,first-line-indent:0pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt) if endnote
  set footnote(numbering:"1")
  show footnote.entry:e=>context{if endnote or mode in ("artwork","figures","tables","captions") or query(<export-table-note>).any(m=>m.value==e.note.location()){none}else{e}}
  show footnote:f=>if endnote{counter("ep-note").step();context{let n=counter("ep-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<ep-note>]}}else{f}
  let notes()=context{
    let entries=query(<ep-note>).map(m=>m.value)
    if endnote and entries.len()>0{heading(numbering:none)[Notes];for e in entries{block(width:100%,text(size:10pt,[#e.n. #e.body]))}}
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
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p);if p.kind==image and mode=="complete"{let a=actual-alt(p.body,p.title).filter(has).dedup();if a.len()>0{block([Alt text: #a.join("; ")])}}}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(left,strong(text(size:12pt,t))))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      pagebreak(weak:true)
      heading(numbering:none,[References])
      if present("bibliography"){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:3pt,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    set footnote(numbering:n=>"*"*n)
    show footnote:f=>f
    show footnote.entry:e=>e
    let aff(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
    for a in people{
      let contact=("orcid","email").map(k=>a.at(k,default:"")).filter(has)
      block([#a.name#if contact.len()>0{footnote(contact.join("; "))}#if aff(a).len()>0{[, #aff(a).join("; ")]}])
      let details=("position","department","location","address","phone","present_address","note").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0{block(details.join("; "))}
    }
    section("Contact details","contact-details")
    section("Present address","present-address")
    section("Author biographies","biography")
  }
  let abstract()={
    set text(size:10pt)
    set par(leading:1.5pt,spacing:3pt)
    if has(g("title_en")){block(width:100%,strong(g("title_en")))}
    if present("abstract-en"){section("Abstract (English)","abstract-en")}
    if has(g("keywords_en")){block([*Keywords:* #g("keywords_en")])}
    if present("abstract"){section("Abstract","abstract")}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let appendix()=if present("appendix"){
    let doc=s("appendix")
    let nodes=doc.at("children",default:(doc,))
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
    counter(heading).update(0)
    if not nodes.any(e=>e.func()==heading and e.depth==1){
      heading(numbering:none)[Appendix A]
      counter(heading).update(1)
    }
    doc
  }

  let body-flow(x)=if has(x){x}
  let main-text()={body-flow(s("body"));s("figures");s("tables");appendix()}
  let declarations()=if named{
    for (t,k) in (("Acknowledgments","acknowledgements"),("Funding","funding"),("Author contributions","author-contributions"),("Ethics","ethics"),("Consent","consent-participate"),("Conflicts of interest","conflicts"),("Data availability statement","data-availability"),("AI use disclosure","ai-declaration"),("Author note","author-note")){section(t,k)}
  }else{
    for (t,k) in (("Conflict of interest","conflicts-blind"),("Ethics","ethics-blind"),("Data availability statement","data-availability-blind"),("AI use disclosure","ai-declaration-blind")){section(t,k)}
  }
  if mode=="cover"{title();if named{identity();section("Cover letter","cover-letter")}}
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement")}
  else{
    title()
    identity()
    abstract()
    body-flow(s("body"));s("figures");s("tables")
    section("Abbreviations","abbreviations")
    declarations()
    notes()
    refs()
    appendix()
    section("Figure captions","figure-legends")
    section("Table captions","table-legends")
    if mode=="complete"{section("Supplementary material","supplement");if named{section("Cover letter","cover-letter")}}
    else{
      if present("supplement"){notice([Supplementary material is supplied separately.])}
      if named and present("cover-letter"){notice([Cover letter is supplied separately.])}
    }
  }
}
