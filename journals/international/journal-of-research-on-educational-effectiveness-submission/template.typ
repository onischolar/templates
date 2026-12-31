#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","one-pager","supplement")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  let short=if has(g("short_title")){g("short_title")}else{meta.title}
  let shorten(v)={
    let words=()
    for word in str(v).split(" "){
      if (words+(word,)).join(" ").len() <= 50{words.push(word)}else{break}
    }
    words.join(" ")
  }
  set page(paper:"us-letter",margin:1in,header:context{
    if mode in ("manuscript","complete","title"){
      set text(size:12pt)
      [#upper(shorten(short))#h(1fr)#counter(page).display()]
    }
  })
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,hyphenate:false,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  let paragraph-gap=15.6pt
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead*2,below:lead,sticky:true)
  show heading.where(level:1):h=>block(width:100%,align(center,strong(h.body)))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):h=>[#strong(h.body). ]
  show heading.where(level:4):h=>[#strong(emph(h.body)). ]
  show heading.where(level:5):h=>text(weight:"regular",style:"italic")[#h.body. ]
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap)
    if it.numbering!=none{[#it.supplement #context it.counter.display(it.numbering). ]}
    it.body
  }))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set footnote(numbering:"1")
  show footnote.entry:e=>context{
    if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()) and not query(<export-table-note>).any(m=>m.value==e.note.location()){e}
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
    }else{oni-figure-layout(p)}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(center,strong(text(size:12pt,t))))}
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
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
    for a in people{
      block(a.name)
      let details=("position","department","location").map(k=>a.at(k,default:"")).filter(has)+aff(a)
      if details.len()>0{block(details.join("; "))}
      for k in ("address","phone","fax","email","orcid","present_address","note"){let v=a.at(k,default:"");if has(v){block(v)}}
      if a.at("corresponding",default:false){block([Corresponding author: #a.name])}
    }
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let abstract()={
    heading(numbering:none)[Abstract]
    if present("abstract"){s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let top-headings(c)={
    if c==none{return 0}
    if c.func()==heading{return if c.at("level",default:c.at("depth",default:1))==1{1}else{0}}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(top-headings).sum(default:0)
  }
  let appendix()=if present("appendix"){
    counter(heading).update(0)
    set heading(numbering:(..n)=>[#"Appendix" #numbering("A.1",..n.pos())])
    show heading.where(level:1):h=>block(width:100%,align(center,if h.numbering==none{strong(h.body)}else{context strong([#counter(heading).display(h.numbering) #h.body])}))
    if top-headings(s("appendix"))==0{heading(numbering:none)[Appendix]}
    s("appendix")
  }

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
        let seq=counter(figure.where(kind:f.kind)).at(f.location()).first()
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,seq:seq,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,[\[Insert table #n here\]])}
          else{block(width:100%,above:6pt,below:6pt,[\[Insert figure #n here\]])}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,seq:0,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,[\[INSERT TABLE HERE\]])}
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
  let deferred(kind, artwork:false, first-sheet:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if (kind==table or artwork) and (i>0 or first-sheet){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{r.supplement}else{[Table]} #r.n.] #if r.title!=none{r.title}])}
      if kind==table{if has(caption){table-body(align(center,caption))};table-body(r.body)}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
          table-body(oni-figure(r.body,kind:image,caption:r.title))
        }
      }else{caption}
      if r.translated!=none{table-body(block(r.translated))}
      if r.note!=none{table-body(block(r.note))}
    }
  }
  let body-flow(x)=if has(x){oni-run-in-headings(x,levels:(3,4,5))}
  let main-text()={body-flow(s("body"));s("figures");s("tables")}
  let cover-declarations()=if named{
    section("Author contributions","author-contributions")
    section("Acknowledgments","acknowledgements")
    section("Funding and research support","funding")
    section("Conflict of interest","conflicts")
    section("Permissions","permissions")
  }
  let declarations()={
    let safe(k)=if named{k}else{k+"-blind"}
    section("Ethics approval",safe("ethics"))
    section("Trial registration","trial-registration")
    section("AI disclosure",safe("ai-declaration"))
    section("Data availability",safe("data-availability"))
  }
  let one-pager()={
    set page(paper:"us-letter",margin:1in,header:none)
    set par(first-line-indent:0pt,leading:4pt,spacing:5pt)
    set text(size:12pt,font:latin-sans)
    title()
    if named and people.len()>0{block(people.map(a=>a.name).join(", "))}
    if present("article-citation"){block(width:100%,above:5pt,below:6pt,[#strong[Full article citation:] #s("article-citation")])}
    if present("one-page-summary"){s("one-page-summary")}
  }
  if mode=="title"{title();identity();cover-declarations()}
  else if mode=="supplement"{
    title(t:[Supplementary material])
    if present("supplement"){s("supplement")}
    if named{section("TOP Guidelines disclosure","top-disclosure")}
    if present("supplement") or (named and present("top-disclosure")){refs()}
  }
  else if mode=="one-pager"{one-pager()}
  else if mode in ("figures","tables"){
    capture({main-text();appendix()},source-only:true,tables:mode=="tables",images:mode=="figures")
    deferred(if mode=="tables"{table}else{image},artwork:mode=="figures")
    section(if mode=="tables"{"Table captions"}else{"Figure captions"},if mode=="tables"{"table-legends"}else{"figure-legends"})
  }else{
    title()
    if named{identity();if mode=="complete"{cover-declarations()}else{if ("acknowledgements","funding","author-contributions","conflicts","permissions").any(present){notice([Research credits, support, and declarations are supplied on the separate cover page.])}}}
    if present("abstract") or meta.keywords_list.len()>0{pagebreak(weak:true);abstract()}
    if present("body"){pagebreak(weak:true)}
    if mode=="complete"{main-text()}else{capture(main-text(),tables:true,images:true)}
    declarations()
    refs()
    if mode=="complete"{appendix()}else{capture(appendix(),tables:true,images:true);deferred(table,artwork:true,first-sheet:true);deferred(image,artwork:true,first-sheet:true)}
    section("Figure captions","figure-legends")
    section("Table titles","table-legends")
    if mode=="complete"{
      section("Supplementary material","supplement")
      if named{section("TOP Guidelines disclosure","top-disclosure")}
      if present("one-page-summary") or present("article-citation"){pagebreak(weak:true);one-pager()}
    }else{
      if present("supplement") or (named and present("top-disclosure")){notice([Supplementary material for review is supplied separately.])}
      if present("one-page-summary") or present("article-citation"){notice([The one-page summary is supplied separately after acceptance.])}
    }
  }
}
