#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let endnote=false
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:42.5mm,right:41.5mm,top:58.5mm,bottom:60mm),header-ascent:25%,header:context{
    set text(size:11pt,style:"italic")
    let n=counter(page).get().first()
    let run=g("running_title")
    if calc.rem(n,2)==1{grid(columns:(1fr,auto),gutter:8pt,if n==1{[International Journal of Instruction]}else if named and has(g("running_authors")){g("running_authors")}else{[]},str(n))}
    else{grid(columns:(auto,1fr),gutter:8pt,str(n),align(right,run))}
  },footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=3pt
  let paragraph-gap=6pt
  set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap,justify:true)
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:1.5pt,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:lead*2,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):h=>block(width:100%,above:6pt,below:6pt,sticky:true,strong(upper(h.body)))
  show heading.where(level:2):set text(size:10pt,style:"normal",weight:"bold")
  show heading.where(level:3):set text(size:10pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(weight:"bold")
  show heading.where(level:5):set text(style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:10pt,weight:"regular")
  show figure.caption:it=>block(width:100%,sticky:true,{set par(first-line-indent:0pt);if it.numbering!=none{[#it.supplement #context it.counter.display(it.numbering)];linebreak()};it.body})
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set text(size:9pt)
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
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(left,strong(text(size:11pt,upper(t)))))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none,[References])
      if present("bibliography"){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:6pt,hanging-indent:0pt)}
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
      let contact=("orcid","email","phone","fax","website").map(k=>a.at(k,default:"")).filter(has)
      block(strong([#a.name#if a.at("corresponding",default:false){"*"}]))
      if aff(a).len()>0{block(aff(a).join("; "))}
      if contact.len()>0{block(contact.join("; "))}
      let details=("position","department","location","address","present_address","note").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0{block(details.join("; "))}
    }
    section("Previous presentation","previous-presentation")
    section("Author positions","author-positions")
    section("Contact details","contact-details")
    section("Present address","present-address")
    section("Author biographies","biography")
  }
  let abstract()={
    if present("abstract"){block({set par(leading:1.1pt);s("abstract")})}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let appendix()=if present("appendix"){heading(numbering:none)[Appendix];counter(heading).update(0);{set heading(numbering:"A.1.");s("appendix")}}

  let body-flow(x)=if has(x){x}
  let declarations()=if named{
    for (t,k) in (("Acknowledgments","acknowledgements"),("Funding","funding"),("Author contributions","author-contributions"),("Ethics","ethics"),("Consent","consent-participate"),("Conflicts of interest","conflicts"),("Data availability statement","data-availability"),("Artificial Intelligence Disclosure","ai-declaration"),("Author note","author-note")){section(t,k)}
  }else{
    for (t,k) in (("Conflict of interest","conflicts-blind"),("Ethics","ethics-blind"),("Data availability statement","data-availability-blind"),("Artificial Intelligence Disclosure","ai-declaration-blind")){section(t,k)}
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
