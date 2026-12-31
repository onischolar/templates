#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let kind=g("article_type",d:"article")
  let separated=g("artwork_layout",d:"separate")=="separate"
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:.5in,leading:lead,spacing:lead,justify:false)
  set heading(numbering:if g("heading_numbers",d:"numbered")=="numbered"{"1.1."}else{none})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:"1")
  set footnote.entry(gap:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:e=>context if not query(<region-hidden-note>).any(m=>m.value==e.note.location()){e}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let opener()={
    if kind!="book-review" and has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
    if kind!="article"{
      if has(g("reviewed_books")){block(width:100%,above:lead,below:lead,g("reviewed_books"))}
      else if kind=="book-review" and has(meta.title){block(width:100%,below:lead,meta.title)}
    }
    if named{for a in people{
      block(width:100%,align(center,a.name))
      for v in a.at("affiliation_list",default:()){block(width:100%,align(center,v.name))}
    }}
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let body()={s("body");s("figures");s("tables")}
  let appendix()=if present("appendix"){{
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
    counter(heading).update(0)
    s("appendix")
  }}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(f,placeholder)=context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let a=graphic-alt(f.body).filter(has)
    let item=(n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes},alt:if a.len()>0{a.join("; ")}else{f.at("alt",default:none)})
    pdf.artifact([#metadata(item)<region-art>])
    if placeholder{block(width:100%,above:6pt,below:6pt,align(center,[Insert fig.#if n!=none{[ #n]} here.]))}
  }
  let collect(content,source-only:false)={
    show figure.where(kind:image):f=>capture(f,not source-only)
    if source-only{
      show selector(text).or(heading,ref,math.equation,list,enum,parbreak,pagebreak,raw,quote,line,rect):none
      show figure.where(kind:table):it=>pdf.artifact([#metadata(none)<region-hidden-table>])
      show table:t=>pdf.artifact([#metadata(none)<region-hidden-table>])
      show image:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<region-hidden-note>])}
      set heading(bookmarked:false,outlined:false)
      content
    }else{content}
  }
  let art()=context{
    let items=query(<region-art>).map(m=>m.value)
    for (i,x) in items.enumerate(){
      if i>0{pagebreak(weak:true)}
      {set figure(numbering:if x.n==none{none}else{_=>x.n},supplement:[Figure],alt:x.alt);oni-figure(x.body,kind:image,caption:x.caption)}
      if has(x.translated){block(x.translated)}
      if has(x.note){block(x.note)}
      if has(x.footnotes){x.footnotes}
    }
  }
  let captions()=context{
    let items=query(<region-art>).map(m=>m.value)
    if items.any(x=>has(x.caption) or has(x.note)){
      heading(numbering:none,[Figure captions])
      for x in items{
        if has(x.caption){block(width:100%,[Figure#if x.n!=none{[ #x.n]}. #x.caption])}
        if has(x.translated){block(x.translated)}
        if has(x.note){block(x.note)}
      }
    }
  }
  if mode=="figures"{
    set footnote.entry(separator:none,clearance:0pt,gap:0pt)
    collect({body();appendix()},source-only:true)
    art()
  }
  else{
    opener()
    if mode=="main" and separated{collect({body();appendix()})}else{body();appendix()}
    if named{
      section("Acknowledgments","acknowledgements")
      section("Funding","funding")
    }
    if present("notes") or present("bib_manual"){
      heading(numbering:none,[Additional source notes])
      if present("notes"){s("notes");parbreak()}
      s("bib_manual")
    }
    if mode=="main" and separated{captions()}
    section("Supplementary material","supplement")
    if named{
      set par(first-line-indent:0pt)
      if has(g("postal_address")){block(width:100%,g("postal_address"))}
      for a in people{if has(a.at("email",default:"")){block(width:100%,a.email)}}
      section("Contributor","author-note")
    }
  }
}
