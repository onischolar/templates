#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:.5in,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):h=>strong(emph([#h.body. ]))
  show heading.where(level:5):h=>emph([#h.body. ])
  set figure(gap:6pt)
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,[#c.supplement#if n!=none{[ #n]}. #c.body])
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:"1")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote.entry:e=>context if e.note.numbering!="1" and not query(<ma-hidden-note>).any(m=>m.value==e.note.location()){e}
  let to-note(f)=if f.numbering!="1"{f}else{
    counter("ma-note").step()
    context{
      let n=counter("ma-note").get().first()
      [#super(link(label("ma-note-"+str(n)),str(n)))#metadata((n:n,body:f.body))<ma-note>]
    }
  }
  let notes()=context{
    let items=query(selector(<ma-note>).before(here())).map(m=>m.value)
    if items.len()>0 or present("notes"){
      heading(numbering:none,[Notes])
      set par(first-line-indent:0pt)
      for x in items{block(width:100%,[#metadata(none)#label("ma-note-"+str(x.n))#str(x.n). #x.body])}
      if present("notes"){s("notes")}
    }
  }
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt)
    let corr=people.position(a=>a.at("corresponding",default:false))
    if corr==none{corr=people.position(a=>has(a.at("email",default:"")))}
    for (i,a) in people.enumerate(){
      block(width:100%,a.name)
      for u in a.at("affiliation_list",default:()){block(u.name)}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      for v in (a.at("email",default:""),a.at("address",default:"")){if has(v){block(v)}}
      if i==corr{block([Corresponding author])}
    }
  }
  let abstract()={
    section("ABSTRACT","abstract")
    if has(g("second_abstract")){
      block(width:100%,strong(if has(g("abstract_language")){g("abstract_language")}else{[Second abstract]}))
      g("second_abstract");parbreak()
    }
    if meta.keywords_list.len()>0{block(width:100%,[#strong[KEYWORDS:] #meta.keywords_list.join("; ")])}
    if has(g("media_teaser")){block(width:100%,[#strong[Media teaser:] #g("media_teaser")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,[References])
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)}else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){{
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
    counter(heading).update(0)
    oni-run-in-headings(s("appendix"),levels:(4,5))
  }}
  let body()={
    let content=s("body")
    if has(content){
      let pieces=content.at("children",default:(content,))
      show heading.where(level:1):h=>context{
        let current=counter("ma-intro").get().first()
        counter("ma-intro").step()
        if current==0 and lower(number-text(h.body))=="introduction"{none}else{h}
      }
      oni-run-in-headings(pieces.join(),levels:(4,5))
    }
    s("figures");s("tables")
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(f,source-only)=context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let a=graphic-alt(f.body).filter(has)
    let item=(kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes},alt:if a.len()>0{a.join("; ")}else{f.at("alt",default:none)})
    pdf.artifact([#metadata(item)<ma-art>])
    if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement#if n!=none{[ #n]} supplied separately.]))}
  }
  let collect(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>capture(f,source-only)
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,body:t,caption:none,note:none,translated:none,footnotes:none,alt:none))<ma-art>])
      if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Table supplied separately.]))}
    }
    if source-only{
      show selector(text).or(heading,ref,math.equation,list,enum,parbreak,pagebreak,raw,quote,line,rect):none
      show image:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ma-hidden-note>])}
      set heading(bookmarked:false,outlined:false)
      content
    }else{content}
  }
  let art(k)=context{
    let items=query(<ma-art>).map(m=>m.value).filter(x=>x.kind==k)
    for (i,x) in items.enumerate(){
      if i>0{pagebreak(weak:true)}
      {set figure(numbering:if x.n==none{none}else{_=>x.n},supplement:if k==image{[Figure]}else{[Table]},alt:x.alt)
       oni-figure(x.body,kind:k,caption:x.caption)}
      if has(x.translated){block(x.translated)}
      if has(x.note){block(x.note)}
      if has(x.footnotes){x.footnotes}
    }
  }
  let notice(t,k)=if present(k){block(width:100%,above:6pt,below:6pt,[Supplied separately: #t.])}
  if mode=="title"{title();ident()}
  else if mode=="acknowledgements"{if named{title(t:[Acknowledgments]);s("acknowledgements");section("Ethics approval","ethics")}}
  else if mode=="funding"{if named{title(t:[Funding]);s("funding")}}
  else if mode in ("figures","tables"){
    collect(body(),source-only:true)
    art(if mode=="figures"{image}else{table})
  }
  else{
    title();ident();abstract()
    pagebreak(weak:true)
    {
      show footnote:to-note
      if mode=="main"{collect(body())}else{body()}
      appendix()
    }
    section("Supplemental material","supplement")
    if mode=="complete" and named{
      section("Acknowledgments","acknowledgements")
      section("Ethics approval","ethics")
      section("Funding","funding")
      section("Notes on contributors","author-note")
    }else if named{
      notice("Acknowledgments","acknowledgements")
      notice("Funding","funding")
      notice("Ethics approval","ethics")
      section("Notes on contributors","author-note")
    }else{section("Ethics approval","ethics-blind")}
    notes();refs()
  }
}
