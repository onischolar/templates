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
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:.5in,leading:15.6pt,spacing:15.6pt,justify:false)
  let intro(h)=h.level==1 and lower(number-text(h.body)) in ("introduction","introductory remarks")
  let sections(h)=query(selector(heading.where(level:1)).before(h.location(),inclusive:true)).filter(x=>x.numbering=="I.A.1" and not intro(x)).len()
  let heading-label(h)={
    let n=counter(heading).at(h.location())
    if h.numbering=="I.A.1"{
      if h.level==1{if intro(h){none}else{numbering("I",sections(h))}}
      else if h.level==2{numbering("A",n.at(1,default:1))}
      else{numbering("1",n.last())}
    }else if h.numbering!=none{numbering(h.numbering,..n.slice(0,h.level))}
    else{none}
  }
  let subnumber(..n)=numbering("A",n.pos().last())
  let thirdnumber(..n)=numbering("(1)",n.pos().last())
  let fourthnumber(..n)=numbering("a",n.pos().last())
  let fifthnumber(..n)=numbering("(i)",n.pos().last())
  set heading(numbering:"I.A.1")
  show heading.where(level:1,body:[Introduction]).or(heading.where(level:1,body:[INTRODUCTION]),heading.where(level:1,body:[introduction]),heading.where(level:1,body:[Introductory remarks]),heading.where(level:1,body:[INTRODUCTORY REMARKS])):set heading(numbering:none,bookmarked:false)
  show heading.where(level:2):set heading(numbering:subnumber)
  show heading.where(level:3):set heading(numbering:thirdnumber)
  show heading.where(level:4):set heading(numbering:fourthnumber)
  show heading.where(level:5):set heading(numbering:fifthnumber)
  show heading:h=>context{
    if not intro(h){
      let nr=heading-label(h)
      block(width:100%,above:15.6pt,below:8pt,sticky:true,{
        set text(size:12pt,weight:if h.level<=3{"bold"}else{"regular"},style:if h.level>1{"italic"}else{"normal"})
        set par(first-line-indent:0pt,justify:false)
        if nr!=none{[#nr#if h.level not in (3,5){[.]} ]};h.body
      })
    }
  }
  show ref:it=>context{
    let h=it.element
    if h!=none and h.func()==heading and (h.numbering=="I.A.1" or h.numbering==subnumber){
      let nr=heading-label(h)
      let parent=sections(h)
      link(it.target,if nr==none{h.body}else if h.level==2 and parent>0{[Section #numbering("I",parent).#nr]}else if h.level==2{[Introduction #nr]}else{[Section #nr]})
    }else{it}
  }
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,[
    #if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering)]);linebreak()}
    #emph(it.body)
  ]))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:e=>context{
    if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()) and not query(<export-table-note>).any(m=>m.value==e.note.location()) and not query(<irfi-endnote>).any(m=>m.value.origin==e.note.location()){e}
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
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
    for a in people{
      let details=("credentials","degrees","position","department","location").map(k=>a.at(k,default:"")).filter(has)+aff(a)
      let contact=("address","email","orcid","note").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,sticky:true,[
        #strong(a.name)#if a.at("corresponding",default:false){[ (Corresponding author)]}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
        #if (details+contact).len()>0{[ — #(details+contact).join("; ")]}
      ])
    }
  }
  let abstract()=if present("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
  let author-note()=if named and (people.len()>0 or present("author-note")){
    let entries=people.map(a=>{
      let aff=a.at("affiliation_list",default:()).map(v=>v.at("name",default:"")).filter(has).dedup()
      let details=("position","title","email","orcid","address").map(k=>a.at(k,default:"")).filter(has)+aff
      [#a.name#if details.len()>0{[ — #details.join(", ")]}]
    })
    footnote(numbering:n=>"*",{
      if entries.len()>0{entries.join([; ])}
      if present("author-note"){parbreak();s("author-note")}
      if present("acknowledgements"){parbreak();s("acknowledgements")}
      if present("funding"){parbreak();strong[Funding:] + [ ] + s("funding")}
    })
  }
  let headline(with-note:false)=block(width:100%,below:12pt,align(center,strong([#meta.title#if with-note{author-note()}])))
  let article-notes()=context{
    let rows=query(<irfi-endnote>).map(m=>m.value)
    if rows.len()>0 or present("notes"){
      heading(numbering:none)[Endnotes]
      for row in rows{block(width:100%,[#row.n. #row.body])}
      if present("notes"){s("notes")}
    }
  }
  let numbered-body(body)={
    show footnote:f=>{
      counter("irfi-endnote").step()
      context{let n=counter("irfi-endnote").get().first();[#super(str(n))#metadata((n:n,body:f.body,origin:f.location()))<irfi-endnote>]}
    }
    body
  }
  let appendix()=if present("appendix"){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",..n.pos())]}else{numbering("A.1",..n.pos())})
    s("appendix")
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
  let main-text()={s("body");if present("conclusion"){heading[Conclusion];s("conclusion")};s("figures");s("tables");appendix()}
  if mode=="title"{headline(with-note:true);identity()}
  else if mode=="supplement"{title(t:[Supporting information]);s("supplement");refs()}
  else if mode=="tables"{capture(main-text(),source-only:true,tables:true,images:false);deferred(table,artwork:true)}
  else if mode=="figures"{capture(main-text(),source-only:true,images:true);deferred(image,artwork:true);section("Figure legends","figure-legends")}
  else{
    if mode=="complete"{headline(with-note:true);identity();pagebreak(weak:true)}
    headline(with-note:mode=="manuscript")
    abstract()
    counter("irfi-endnote").update(0)
    numbered-body(capture(main-text(),tables:true,images:true))
    article-notes()
    refs()
    deferred(table,artwork:true,first-sheet:true)
    if mode=="complete"{deferred(image,artwork:true,first-sheet:true);section("Figure legends","figure-legends");section("Supporting information","supplement")}
    else{
      deferred(image)
      section("Figure legends","figure-legends")
      context if query(<submission-art>).any(m=>m.value.kind==image){notice([Figures are supplied in the separate figures file.])}
      if present("supplement"){notice([Supporting information is supplied separately.])}
    }
  }
}
