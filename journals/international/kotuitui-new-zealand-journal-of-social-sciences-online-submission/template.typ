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
  let art-mode=g("artwork_layout",d:"inline")
  let lead=8.7pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:2.54cm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"NZ",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:.5in,leading:lead,spacing:lead,justify:false)
  set par.line(numbering:if mode in ("main","complete"){"1"}else{none},numbering-scope:"document",number-clearance:9pt)
  show raw:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+4pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show table.cell:set par.line(numbering:none)
  set footnote(numbering:"1")
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:e=>context if not query(<kot-hidden-note>).any(m=>m.value==e.note.location()) and not query(<kot-table-note>).any(m=>m.value.loc==e.note.location()){e}
  let symbol(n)={
    let marks=("†","‡","§","¶")
    marks.at(calc.rem(n - 1,marks.len()))*(calc.floor((n - 1)/marks.len())+1)
  }
  let table-content(body,after:none)=context{
    set par.line(numbering:none)
    let start=here()
    counter("kot-table-note").update(0)
    {
      show footnote:f=>{
        counter("kot-table-note").step()
        context{
          let mark=symbol(counter("kot-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<kot-table-note>]
        }
      }
      body
    }
    if has(after){after}
    context for m in query(selector(<kot-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  show: oni-figures.with(layout:p=>{
    set par.line(numbering:none)
    if p.kind==table{
      p.words
      if p.above{p.captions;v(4pt,weak:true)}
      table-content(p.body,after:if p.above{none}else{[ #v(4pt,weak:true)#p.captions]})
      if has(p.note){block(width:100%,above:4pt,p.note)}
      if has(p.footnotes){p.footnotes}
    }else{oni-figure-layout(p)}
  })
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
  let declarations()=if named{
    section("Acknowledgements","acknowledgements")
    section("Author contributions","author-contributions")
    if present("funding"){section("Funding statement","funding")}
    else if g("no_funding",d:false){heading(numbering:none,[Funding statement]);[No specific funding was received.]}
    section("Data availability statement","data-availability")
    section("Conflict of interest disclosure","conflicts")
    section("Ethics approval","ethics")
    section("Consent","consent")
    section("Permission to reproduce material","permission")
  }else{
    section("Data availability statement","data-availability-blind")
    section("Conflict of interest disclosure","conflicts-blind")
  }
  let abstract()={
    section("Abstract","abstract")
    if has(g("maori_glossary")){heading(numbering:none,[Māori glossary]);g("maori_glossary");parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,[References])
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){{
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
    counter(heading).update(0)
    s("appendix")
  }}
  let body()={s("body");s("figures");s("tables")}
  let ai()={
    let content=s(if named{"ai-declaration"}else{"ai-declaration-blind"})
    let methods(h)=h.level==1 and lower(number-text(h.body)).contains("method")
    {
      show heading.where(level:1):h=>{
        h
        context{
          let hs=query(heading.where(level:1)).filter(methods)
          if has(content) and hs.len()>0 and h.location()==hs.first().location(){
            block(width:100%,[*AI use disclosure:* #content])
          }
        }
      }
      body()
    }
    context if has(content) and query(heading.where(level:1)).filter(methods).len()==0{
      block(width:100%,[*AI use disclosure:* #content])
    }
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
    pdf.artifact([#metadata(item)<kot-art>])
    if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement#if n!=none{[ #n]} supplied separately.]))}
  }
  let collect(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>capture(f,source-only)
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,body:t,caption:none,note:none,translated:none,footnotes:none,alt:none))<kot-art>])
      if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Table supplied separately.]))}
    }
    if source-only{
      show selector(text).or(heading,ref,math.equation,list,enum,parbreak,pagebreak,raw,quote,line,rect):none
      show image:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<kot-hidden-note>])}
      set heading(bookmarked:false,outlined:false)
      content
    }else{content}
  }
  let art(k)=context{
    let items=query(<kot-art>).map(m=>m.value).filter(x=>x.kind==k)
    for (i,x) in items.enumerate(){
      if i>0{pagebreak(weak:true)}
      {set figure(numbering:if x.n==none{none}else{_=>x.n},supplement:if k==image{[Figure]}else{[Table]},alt:x.alt)
       oni-figure(x.body,kind:k,caption:x.caption)}
      if has(x.translated){block(x.translated)}
      if has(x.note){block(x.note)}
      if has(x.footnotes){x.footnotes}
    }
  }
  let captions()=context{
    let items=query(<kot-art>).map(m=>m.value).filter(x=>x.kind==image)
    if items.any(x=>has(x.caption)){
      heading(numbering:none,[Figure captions])
      for x in items{if has(x.caption){block(width:100%,[Figure#if x.n!=none{[ #x.n]}. #x.caption])}}
    }
  }
  if mode=="title"{title();ident();declarations()}
  else if mode=="cover"{title(t:[Cover letter]);title();if named{ident();s("cover-letter")}}
  else if mode in ("figures","tables"){
    set footnote.entry(separator:none,clearance:0pt,gap:0pt)
    collect(body(),source-only:true)
    art(if mode=="figures"{image}else{table})
  }
  else if mode=="supplement"{title(t:[Supporting materials]);title();appendix();s("supplement");refs()}
  else{
    title();ident();abstract()
    if mode=="main" and art-mode=="separate"{collect(ai())}else{ai()}
    section("Notes","notes")
    if mode=="complete"{declarations()}
    refs()
    if mode=="main" and art-mode=="separate"{captions()}
    if mode=="complete"{appendix();section("Supporting materials","supplement");if named{section("Cover letter","cover-letter")}}
    else{
      if named and ("acknowledgements","author-contributions","funding","conflicts","data-availability","permission").any(present){block(width:100%,[Declarations and author details are supplied on the separate title page.])}
      if not named and (present("conflicts-blind") or present("data-availability-blind")){block(width:100%,[Declarations are supplied on the separate title page.])}
      if present("appendix"){block(width:100%,[Appendices are supplied separately.])}
      if present("supplement"){block(width:100%,[Supporting materials are supplied separately.])}
    }
  }
}
