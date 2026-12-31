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
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.8pt,spacing:6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:10pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set smartquote(quotes:(double:("‘","’"),single:("“","”")))
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,[
    #if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering)]);linebreak()}
    #emph(it.body)
  ]))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:6pt)
  set footnote(numbering:"1")
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:e=>context{
    if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()) and not query(<export-table-note>).any(m=>m.value==e.note.location()) and not query(<kyklos-endnote>).any(m=>m.value.origin==e.note.location()){e}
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
  set math.equation(numbering:"(1)",number-align:right)
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let required(t,k)={
    heading(numbering:none,t)
    if present(k){s(k);parbreak()}
  }
  let title(t:meta.title)=if has(t){block(width:100%,below:12pt,sticky:true,align(center,strong(text(size:12pt,t))))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let refs()=if present("bibliography") or present("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[Further Reading]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:6pt,hanging-indent:.5in)}
    if present("bib_manual") and not present("bibliography"){s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:6pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
    for a in people{
      let details=("credentials","degrees","position","department","location").map(k=>a.at(k,default:"")).filter(has)+aff(a)
      let contact=("address","email","orcid","note","present_address").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,sticky:true,[
        #strong(a.name)#if a.at("corresponding",default:false){[ (Corresponding author)]}
        #if (details+contact).len()>0{[ — #(details+contact).join("; ")]}
      ])
    }
  }
  let appendix()=if present("appendix"){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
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
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{none})
        if cuts.len()==0{heading(numbering:none)[Appendix #letter]}
        pieces.slice(start,end).join()
      }
    }
  }
  let capture(body, source-only:false, tables:false, images:true, keep:false)={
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
          if keep{f}
          else if f.kind==table{block(width:100%,above:6pt,below:6pt,[\[Insert table #n here\]])}
          else{block(width:100%,above:6pt,below:6pt,[\[Insert Figure #n here\]])}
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
  let numbered-body(body)={
    show footnote:f=>{
      counter("kyklos-endnote").step()
      context [#super(str(counter("kyklos-endnote").get().first()))#metadata((n:counter("kyklos-endnote").get().first(),body:f.body,origin:f.location()))<kyklos-endnote>]
    }
    body
  }
  let article-notes()=context{
    let rows=query(<kyklos-endnote>).map(m=>m.value)
    if rows.len()>0 or present("notes"){
      heading(numbering:none)[Endnotes]
      for row in rows{block(width:100%,above:6pt,[#row.n. #row.body])}
      if present("notes"){s("notes");parbreak()}
    }
  }
  let main-text()={if present("body"){s("body")};s("figures");s("tables")}
  let article-kind=g("article_kind",d:"main")
  let summary-required=article-kind not in ("graphics","letter")
  let summary()=section("Summary","abstract")
  let title-only()={
    title()
    identity()
    if named{
      if g("guidelines_confirmed",d:false){[The authors confirm that they have read and followed the author guidelines.];parbreak()}
      section("Ethical considerations","ethics")
      if present("funding") or g("funding_status")=="none"{
        heading(numbering:none)[Funding statement]
        if present("funding"){s("funding")}else{[The authors received no specific funding for this work.]}
        parbreak()
      }
      if present("conflicts") or g("conflict_status")=="none"{
        heading(numbering:none)[Conflict of interest]
        if present("conflicts"){s("conflicts")}else{[The authors declare no conflicts of interest.]}
        parbreak()
      }
      section("Data availability statement","data-availability")
      if present("ai-declaration") or g("ai_status")=="none"{
        heading(numbering:none)[AI-use statement]
        if present("ai-declaration"){s("ai-declaration")}else{[The authors declare no AI use requiring disclosure.]}
        parbreak()
      }
      section("CRediT author contributions","author-contributions")
      section("Acknowledgements","acknowledgements")
      section("Author note","author-note")
    }
  }
  if mode=="title"{title-only()}
  else if mode=="summary"{summary()}
  else if mode=="appendix"{appendix();refs()}
  else if mode=="cover"{title(t:[Cover letter]);if named{s("cover-letter")}}
  else if mode=="supplement"{title(t:[Supporting information]);s("supplement");refs()}
  else if mode=="tables"{capture({main-text();appendix()},source-only:true,tables:true,images:false);deferred(table,artwork:true)}
  else if mode=="figures"{capture({main-text();appendix()},source-only:true,images:true);deferred(image,artwork:true);section("Figure legends","figure-legends")}
  else{
    if mode=="complete"{title-only();pagebreak(weak:true)}else{title();identity()}
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    counter("kyklos-endnote").update(0)
    numbered-body(main-text())
    article-notes()
    section("Additional figure legends","figure-legends")
    refs()
    if summary-required or mode=="complete"{summary()}
    else if present("abstract"){notice([This article type does not include a summary; the summary remains available as a separate export.])}
    if mode=="complete"{
      appendix()
      section("Supporting information","supplement")
      if named{section("Cover letter","cover-letter")}
    }else{
      if named and ("funding","conflicts","data-availability","ethics","ai-declaration","author-contributions","acknowledgements","author-note").any(present){notice([Author declarations are supplied on the separate title page.])}
      if present("appendix"){notice([Appendices are supplied separately.])}
      if present("supplement"){notice([Supporting information is supplied separately.])}
      if named and present("cover-letter"){notice([The cover letter is supplied separately.])}
    }
  }
}
