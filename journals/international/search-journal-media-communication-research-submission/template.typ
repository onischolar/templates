#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=g("document_part",d:"manuscript")
  let word=g("layout",d:"submission")=="word-example"
  let serif=("Times New Roman",)+latin-serif
  let sans=("Helvetica",)+latin-sans
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in)
  set text(font:serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:.5in,leading:lead,spacing:lead,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set text(font:if word{sans}else{serif},size:if word{14pt}else{12pt})
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular",size:12pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:lead,below:lead)
  show footnote.entry:set text(font:serif,size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let title()=if has(meta.title){
    block(width:100%,below:lead,sticky:true,align(center,text(font:if word{sans}else{serif},size:if word{20pt}else{12pt},weight:"bold",meta.title)))
  }
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt)
    let selected=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.filter(a=>has(a.at("email",default:"")))
    let corresponding=if selected.len()>0{selected}else if fallback.len()>0{(fallback.first(),)}else{()}
    set text(font:if word{sans}else{serif},size:if word{9pt}else{12pt})
    for a in people{
      block(width:100%,align(center,[#if corresponding.contains(a){"*"}#a.name]))
      for v in a.at("affiliation_list",default:()){block(width:100%,align(center,emph(if has(v.at("name_en",default:"")){v.name_en}else{v.name})))}
      if has(a.at("address",default:"")){block(width:100%,align(center,a.address))}
      if corresponding.contains(a) and has(a.at("email",default:"")){block(width:100%,align(center,emph(a.email)))}
    }
    for (tag,k) in (("Present position","present_position"),("Postal address","correspondence_address"),("Telephone","telephone"),("Fax","fax")){if has(g(k)){block(width:100%,[#tag: #g(k)])}}
  }
  let abstract()={
    if present("abstract"){
      heading(numbering:none,[Abstract])
      block({set text(font:if word{sans}else{serif},size:if word{9pt}else{12pt});set par(first-line-indent:0pt);s("abstract")})
    }
    if meta.keywords_list.len()>0{block(width:100%,{set text(font:if word{sans}else{serif},size:if word{9pt}else{12pt});[#strong[Keywords:] #meta.keywords_list.join(", ")]})}
  }
  let caption(kind,n,t)=if has(t){block(width:100%,above:6pt,below:6pt,sticky:true,[#if kind==table{[Table]}else{[Figure]}#if n!=none{[ #n]}. #t])}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(f)=context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let data=(kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes},alt:if graphic-alt(f.body).filter(has).len()>0{graphic-alt(f.body).filter(has).join("; ")}else{f.at("alt",default:none)})
    pdf.artifact([#metadata(data)<search-art>])
  }
  let collect(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>capture(f)
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,caption:none,note:none,translated:none,footnotes:none,alt:none))<search-art>])
    if source-only{
      show selector(text).or(heading,ref,math.equation,list,enum,parbreak,pagebreak,raw,quote,line,rect):none
      show image:none
      show footnote:none
      set heading(bookmarked:false,outlined:false)
      content
    }else{content}
  }
  let main-body()={s("body");s("figures");s("tables")}
  let appendix()=if present("appendix"){{
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
    counter(heading).update(0)
    s("appendix")
  }}
  let artwork(kind,display:false)=context{
    let its=query(<search-art>).map(x=>x.value).filter(x=>x.kind==kind)
    if kind==image and not display and its.len()>0{pagebreak(weak:true);heading(numbering:none,[Figure captions])}
    for x in its{
      if display{pagebreak(weak:true)}
      if kind==table{
        caption(table,x.n,x.caption)
        align(left,block(width:5in,x.body))
      }else if display{
        {set figure(numbering:if x.n==none{none}else{_=>x.n},alt:x.alt,supplement:[Figure]);oni-figure(x.body,kind:image,caption:x.caption)}
      }else{caption(image,x.n,x.caption)}
      if has(x.translated){block(x.translated)}
      if has(x.note){block(x.note)}
      if has(x.footnotes){x.footnotes}
    }
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,[References])
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let declarations()={
    if named and (present("acknowledgements") or present("funding")){
      heading(numbering:none,[Acknowledgement])
      s("acknowledgements");parbreak();s("funding");parbreak()
    }
    let k=if named{"conflicts"}else{"conflicts-blind"}
    section("Declaration of interest",k)
  }
  if mode=="title"{title();ident();if named{if has(g("reviewer_suggestions")){heading(numbering:none,[Suggested reviewers]);g("reviewer_suggestions")};section("Biodata","author-note")}}
  else if mode=="figures"{
    collect({main-body();appendix()},source-only:true)
    artwork(image,display:true)
  }
  else{
    title()
    if named{ident();pagebreak(weak:true)}
    abstract()
    collect(main-body())
    declarations()
    refs()
    collect(appendix())
    artwork(table,display:true)
    if mode=="complete"{artwork(image,display:true)}
    artwork(image)
    section("Figure legends","figure-legends")
    if named{section("Biodata","author-note");if mode=="complete" and has(g("reviewer_suggestions")){heading(numbering:none,[Suggested reviewers]);g("reviewer_suggestions")}}
    section("Supplementary material","supplement")
  }
}
