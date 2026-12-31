#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","abstract")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=1.8pt
  let paragraph-gap=5pt
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:2):set text(size:12pt,style:"normal",weight:"bold")
  show heading.where(level:3):set text(size:12pt,style:"normal",weight:"bold")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:5):set text(size:12pt,style:"normal",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap)
    if it.numbering!=none{[#it.supplement #context it.counter.display(it.numbering). ]}
    it.body
    if lower(number-text(it.supplement))=="figure" and number-text(it.body).match(regex("[.!?] *$"))==none{[.]}
  }))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set footnote(numbering:"1")
  show footnote.entry:e=>context{if mode in ("artwork","figures","tables","captions") or query(<export-table-note>).any(m=>m.value==e.note.location()){none}else{e}}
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
    }else{oni-figure-layout(p)}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:6pt,sticky:true,align(center,strong(text(size:12pt,t))))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      pagebreak(weak:true)
      heading(numbering:none,[References])
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    if people.len()>0{block(width:100%,below:6pt,align(center,emph(people.map(a=>a.name).join(", "))))}
  }
  let bio()=if named{
    for a in people{
      let aff=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      block([#a.name#if aff.len()>0{[ — #aff.join("; ")]}])
      for k in ("position","department","address","phone","email","orcid"){let v=a.at(k,default:"");if has(v){block(v)}}
    }
    section("Contributor biographies","biography")
    section("Contact details","contact-details")
  }
  let acknowledgment()=if named and (present("acknowledgements") or present("funding")){
    footnote(numbering:n=>[],{s("acknowledgements");s("funding")})
    counter(footnote).update(0)
  }
  let abstract()={
    heading(numbering:none)[Abstract]
    if present("abstract"){s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let appendix()=if present("appendix"){counter(heading).update(0);set heading(numbering:(..n)=>[#"Appendix" #numbering("A.1",..n.pos())]);s("appendix")}

  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let caption-title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let explicit=f.at("alt",default:none)
        let descriptions=actual-alt(original,caption-title)+(if has(explicit) and explicit not in ("Table","Figure",number-text(caption-title)){(explicit,)}else{()})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,[\[Insert table #n here\]])}
          else{block(width:100%,above:6pt,below:6pt,[\[Insert figure #n here\]])}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,[\[INSERT TABLE HERE\]]);block([\[Alt text: Add a brief description of the table.\]])}
      }
      if source-only{
        set heading(outlined:false)
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote.entry:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false, captions-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions-only and rows.len()>0{heading(numbering:none,if kind==image{[Figure captions]}else{[Table captions]})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{r.supplement}else{[Table]} #r.n.] #if r.title!=none{r.title; if kind==image and number-text(r.title).match(regex("[.!?] *$"))==none{[.]}}])}
      if captions-only{if has(caption){table-body(caption)}}else if kind==table{if has(caption){table-body(caption)};table-body(r.body)}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
          table-body(oni-figure(r.body,kind:image,caption:r.title))
        }
      }else{caption}
      if r.translated!=none{table-body(block(r.translated))}
      if r.note!=none{table-body(block(r.note))}
    }
  }
  let body-flow(x)=if has(x){
    if mode=="figures"{x}else{
      [#metadata(none)<pc-body-start>]
      show heading.where(level:1):it=>context{
        let start=query(<pc-body-start>).first().location()
        let before=query(selector(heading.where(level:1)).after(start).before(it.location()))
        if before.filter(h=>h.location()!=it.location()).len()==0 and lower(number-text(it.body))=="introduction"{none}else{it}
      }
      x
    }
  }
  let main-text()={body-flow(s("body"));s("figures");s("tables");appendix()}
  let declarations()={
    if named{
      section("Author contributions","author-contributions")
    }
    let safe(k)=if named{k}else{k+"-blind"}
    section("Conflict of interest",safe("conflicts"))
    section("Ethics approval",safe("ethics"))
    section("AI disclosure",safe("ai-declaration"))
    section("Data availability",safe("data-availability"))
  }
  if mode=="abstract"{title();abstract();bio()}
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement")}
  else if mode=="figures"{
    title(t:[Figures])
    capture(main-text(),source-only:true,tables:false,images:true)
    deferred(image,artwork:true)
    section("Figure captions","figure-legends")
  }else{
    title()
    identity()
    acknowledgment()
    if mode=="complete"{abstract();bio()}
    else if present("abstract") or (named and present("biography")){block(if named{[Abstract and contributor biographies are supplied separately.]}else{[Abstract is supplied separately.]})}
    if mode=="complete"{main-text()}
    else{capture(main-text(),tables:false,images:true)}
    declarations()
    refs()
    if mode=="manuscript"{deferred(image,captions-only:true);s("figure-legends")}else{section("Figure captions","figure-legends")}
    section("Table titles","table-legends")
    if mode=="complete"{section("Supplementary material","supplement")}
    else if present("supplement"){notice([Supplementary material is supplied separately.])}
  }
}
