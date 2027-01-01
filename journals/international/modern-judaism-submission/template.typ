#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let author-line=people.map(a=>a.name).filter(has).join(", ")
  let fonts=latin-serif
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:fonts,size:12pt,fill:black,top-edge:1em,bottom-edge:0pt,lang:"en",region:"US")
  let lead=15.6pt
  let gap=lead
  set par(first-line-indent:0.5in,leading:lead,spacing:gap,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,style:"normal",weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):it=>smallcaps(it)
  show heading.where(level:2):set align(center)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):it=>[#emph[#it.body.]#h(.3em)]
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:1):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:2):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:4):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:5):set block(width:100%,above:lead,below:lead,sticky:true)
  set figure(gap:6pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(weight:"regular",style:"normal")
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:gap)
  show figure.where(kind:table):set figure.caption(position:top)
  let image-alts(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let kids=c.at("children",default:())
    if c.has("body"){kids.push(c.body)}
    kids.map(image-alts).flatten()
  }
  show:oni-figures.with(layout:p=>{
    if p.kind!=image{oni-figure-layout(p)}else{
      p.body
      p.words
      p.captions
      let alts=image-alts(p.body).filter(has).filter(a=>a!=number-text(p.title))
      block(width:100%,above:3pt,[Alt text: #if alts.len()>0{alts.join("; ")}else{[Not provided.]}])
      if p.note!=none{block(above:0.35em,align(left,text(size:0.85em,p.note)))}
      p.footnotes
    }
  })
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:gap)
  set footnote(numbering:"1")
  show footnote:f=>if f.numbering!="1"{f}else{
    counter("cine-note").step()
    context{let n=counter("cine-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<cine-note>]}
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>if e.note.numbering!="1"{e}
  let section(t,k)=if present(k){heading(t);s(k);parbreak()}
  if named and people.len()>0{
    block(width:100%,below:lead,align(center,emph(people.map(a=>a.name).filter(has).join(", ",last:" and "))))
  }
  if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(upper(meta.title))))}
  section("Abstract","abstract")
  if meta.keywords_list.len()>0{block(width:100%,[Keywords: #meta.keywords_list.join(", ")])}
  oni-run-in-headings(s("body"),levels:(3,))
  s("figures")
  s("tables")
  if present("appendix"){{
    set heading(numbering:(..nums)=>if nums.pos().len()==1{[Appendix #numbering("A",nums.pos().first())]}else{numbering("A.1",..nums.pos())},supplement:[Appendix])
    counter(heading).update(0)
    s("appendix")
  }}

  if named{
    let units=people.map(a=>a.at("affiliation_list",default:())).flatten().map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.name}).filter(has).dedup()
    for unit in units{block(upper(unit))}
    for a in people{if has(a.at("email",default:"")){block(a.email)};if has(a.at("address",default:"")){block(a.address)}}
  }
  context{
    let entries=query(selector(<cine-note>).before(here()))
    if entries.len()>0 or present("notes") or (named and (present("acknowledgements") or present("funding"))) or present("bib_manual"){
      heading[Notes]
      if named{if present("acknowledgements"){s("acknowledgements");parbreak()};if present("funding"){s("funding");parbreak()};if present("author-note"){s("author-note");parbreak()}}
      for e in entries {block(width:100%,[#str(e.value.n) #e.value.body])}
      s("notes")
      if present("bib_manual"){block([Additional source notes:]);s("bib_manual")}
    }
  }
  section("Supplementary material","supplement")
}
