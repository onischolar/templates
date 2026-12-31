#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  set document(title:meta.title,author:authors.map(a=>a.name))

  let face=("Times New Roman",)+latin-serif
  set page(paper:"us-letter",margin:(top:.75in,bottom:1in,left:.63in,right:.63in),columns:2,numbering:none)
  set columns(gutter:.25in)
  set text(font:face,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:.2in,justify:true,leading:2pt,spacing:2pt)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("I.",n.pos().first())}else if n.pos().len()==2{numbering("A.",n.pos().last())}else if n.pos().len()==3{numbering("1)",n.pos().last())}else{numbering("1.1",..n.pos())})
  show heading:set text(font:face,size:10pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:9pt,below:5pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):smallcaps
  show heading.where(level:2):set text(style:"italic")
  set figure(gap:4pt)
  set figure.caption(separator:[. ])
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set table(inset:3pt)
  show table:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  let byline(o)=align(center,{
    let aa=authors.filter(a=>if has(o){units(a).any(u=>u.name==o)}else{units(a).len()==0})
    text(size:11pt,aa.map(a=>a.name).join(", "))
    if has(o){parbreak();text(size:10pt,style:"italic",o)}
    let emails=aa.map(a=>a.at("email",default:"")).filter(has)
    if emails.len()>0{parbreak();text(size:10pt,emails.join(", "))}
  })
  place(top,scope:"parent",float:true,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    align(center,{
      text(size:24pt,meta.title)
      if has(g("subtitle")){parbreak();text(size:14pt,g("subtitle"))}
    })
    if authors.len()>0{
      v(9pt)
      let groups=orgs.map(u=>u.name)
      if authors.any(a=>units(a).len()==0){groups.push("")}
      grid(columns:(1fr,)*calc.min(groups.len(),3),column-gutter:7mm,row-gutter:6pt,..groups.map(byline))
    }
    v(10pt)
  }))
  if has(s("abstract")){
    block(width:100%,below:6pt,{
      set text(size:9pt,weight:"bold")
      set par(first-line-indent:1em,justify:true,leading:2pt,spacing:2pt)
      [#emph[Summary]#if named and has(g("funding")){footnote(g("funding"))} — #s("abstract")]
    })
  }
  if meta.keywords_list.len()>0{block(width:100%,below:6pt,text(size:9pt,weight:"bold",[#emph[Keywords] — #meta.keywords_list.join(", ")]))}
  if not has(s("abstract")) and named and has(g("funding")){
    block(text(size:8pt,[Funding: #g("funding")]))
  }
  slots.body
  if has(s("ai-disclosure")){heading[Use of AI Generated Content];s("ai-disclosure")}
  if named and has(s("acknowledgements")){heading(numbering:none)[Acknowledgment];s("acknowledgements")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt)}
    else if has(s("bib_manual")){render-bib(s("bib_manual"),size:8pt,leading:2pt,entry-spacing:2pt)}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
}

