#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in,right:0pt))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let endnote=mode in ("manuscript","complete")
  let named=not meta.is_blind and mode in ("manuscript","complete")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:if g("paper_size",d:"letter")=="a4"{"a4"}else{"us-letter"},margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=1.8pt
  let paragraph-gap=1.8pt
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:13.8pt,below:13.8pt)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:13.8pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):h=>block(width:100%,sticky:true,strong(upper(h.body)))
  show heading.where(level:2):set text(size:12pt,style:"normal",weight:"bold")
  show heading.where(level:2).or(heading.where(level:3)):set block(inset:(left:.5in))
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:4):h=>strong(emph([#h.body. ]))
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,{set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap);if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering). ] )};it.body}))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt) if endnote
  set footnote(numbering:"1")
  show footnote.entry:e=>context{if endnote or mode in ("artwork","figures","tables","captions") or query(<export-table-note>).any(m=>m.value.loc==e.note.location()){none}else{e}}
  show footnote:f=>if endnote{counter("tli-note").step();context{let n=counter("tli-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<tli-note>]}}else{f}
  let notes()=context{
    let entries=query(<tli-note>).map(m=>m.value)
    if endnote and entries.len()>0{heading(numbering:none)[Notes];for e in entries{block(width:100%,[#e.n. #e.body])}}
  }
  let table-body(body,after:none)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=numbering("a",n)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    if after!=none{after}
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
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
      p.captions;v(6pt,weak:true)
      table-body(p.body)
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{p.words;p.captions;v(6pt,weak:true);p.body;if p.note!=none{block(p.note)};if p.kind==image and mode=="complete"{let a=actual-alt(p.body,p.title).filter(has).dedup();if a.len()>0{block([Alt text: #a.join("; ")])}}}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,{set par(first-line-indent:0pt);strong(t)})}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none,[References])
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let aff=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      let fields=(a.name,aff.join("; "),a.at("email",default:"")).filter(has)
      block(width:100%,align(right,fields.join(", ")))
      let rest=("department","address","location","phone","fax","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
      if rest.len()>0{block(width:100%,align(right,rest.join("; ")))}
    }
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let abstract()={
    if present("abstract"){heading(numbering:none)[ABSTRACT];block(width:100%,{set par(first-line-indent:0pt);s("abstract")})}
    if meta.keywords_list.len()>0{block([#strong[KEYWORDS] #meta.keywords_list.map(lower).join(", ")])}
  }
  let appendix()=if present("appendix"){section("Appendix","appendix")}
  let appendices-here()=if present("appendix"){appendix()}
  let body-flow(x)=if has(x){oni-run-in-headings(x,levels:(4,))}
  let declarations()={
    if named{
      if present("acknowledgements") or present("funding"){heading(numbering:none)[ACKNOWLEDGMENTS];s("acknowledgements");if present("funding"){parbreak();s("funding")}}
      if present("biography"){block(width:100%,inset:(left:.5in),emph(s("biography")))}
      section("Author contributions","author-contributions")
      section("Author note","author-note")
    }
  }
  let disclosure()={
    heading(numbering:none)[DISCLOSURES]
    if named{section("Competing interests","conflicts")}else{section("Competing interests","conflicts-blind")}
    heading(level:2,numbering:none)[AI use]
    if named{s("ai-declaration")}else{s("ai-declaration-blind")}
    section("Ethics",if named{"ethics"}else{"ethics-blind"})
    section("Consent",if named{"consent"}else{"consent-blind"})
    section("Data availability",if named{"data-availability"}else{"data-availability-blind"})
  }
  if mode=="supplement"{
    title(t:[Supplementary material]);s("supplement")
  }else{
    if named{identity()}
    title()
    abstract()
    body-flow(s("body"));s("figures");s("tables")
    section("Abbreviations","abbreviations")
    declarations()
    notes()
    disclosure()
    refs()
    appendices-here()
    section("Figure captions","figure-legends")
    section("Table notes","table-legends")
    if mode=="complete"{section("Supplementary material","supplement")}
    else if present("supplement"){notice([Supplementary material is supplied with the manuscript as agreed with the editorial office.])}
  }
}
