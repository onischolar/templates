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
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):h=>strong([#h.body. ])
  show heading.where(level:4):h=>strong(emph([#h.body. ]))
  show heading.where(level:5):h=>emph([#h.body. ])
  set figure(gap:6pt)
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:"1")
  set footnote.entry(gap:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:e=>context if not query(<tcq-hidden-note>).any(m=>m.value==e.note.location()){e}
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
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,[References])
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){{
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
    counter(heading).update(0)
    oni-run-in-headings(s("appendix"),levels:(3,4,5))
  }}
  let body()={oni-run-in-headings(s("body"),levels:(3,4,5));s("figures");s("tables")}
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
    pdf.artifact([#metadata(item)<tcq-art>])
    if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement#if n!=none{[ #n]} supplied separately.]))}
  }
  let collect(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>capture(f,source-only)
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,body:t,caption:none,note:none,translated:none,footnotes:none,alt:none))<tcq-art>])
      if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Table supplied separately.]))}
    }
    if source-only{
      show selector(text).or(heading,ref,math.equation,list,enum,parbreak,pagebreak,raw,quote,line,rect):none
      show image:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<tcq-hidden-note>])}
      set heading(bookmarked:false,outlined:false)
      content
    }else{content}
  }
  let art(k,supplement:false)=context{
    let all=query(<tcq-art>).map(m=>m.value)
    let items=all.filter(x=>x.kind==k)
    let selected=if supplement{items.slice(calc.min(items.len(),3))}else{items.slice(0,calc.min(items.len(),3))}
    for (i,x) in selected.enumerate(){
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
  else if mode=="bios"{if named{title(t:[Author biographies]);s("author-note")}}
  else if mode=="funding"{if named{title(t:[Funding details]);s("funding")}}
  else if mode=="disclosure"{title(t:[Disclosure statement]);s(if named{"conflicts"}else{"conflicts-blind"})}
  else if mode in ("figures","tables"){
    set footnote.entry(separator:none,clearance:0pt,gap:0pt)
    collect(body(),source-only:true)
    art(if mode=="figures"{image}else{table})
  }
  else if mode=="supplement"{
    set footnote.entry(separator:none,clearance:0pt,gap:0pt)
    collect(body(),source-only:true)
    title(t:[Supplemental material]);title()
    art(image,supplement:true);art(table,supplement:true)
    appendix();s("supplement");refs()
  }
  else{
    title();ident();abstract()
    if mode=="main"{collect(body())}else{body()}
    section("Notes","notes")
    if named{section("Acknowledgments","acknowledgements")}
    refs()
    if mode=="complete"{
      appendix();section("Supplemental material","supplement")
      if named{section("Author biographies","author-note");section("Funding details","funding")}
      section("Disclosure statement",if named{"conflicts"}else{"conflicts-blind"})
    }else{
      notice("The appendix","appendix");notice("Supplemental material","supplement")
      if named{
        notice("Author biographies","author-note")
        notice("Funding details","funding")
      }
      notice("The disclosure statement",if named{"conflicts"}else{"conflicts-blind"})
    }
  }
}
