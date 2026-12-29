#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let serif=("Times New Roman",)+latin-serif
  let sans=("Arial",)+latin-sans
  let blue=rgb("#0070C0")
  let red=rgb("#C00000")
  let green=rgb("#76923B")
  let lead=1.8pt
  let aff(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  show: oni-academic-defaults
  show: oni-figures.with(layout:q=>{
    if q.above{q.words;q.captions;q.body}else{q.body;q.captions}
    if q.note!=none{block(above:4pt,align(left,text(font:serif,size:10pt,style:"italic",q.note)))}
    q.footnotes
  })
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"US",fill:black)
  set par(first-line-indent:0pt,leading:lead,spacing:7.8pt,justify:true)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:sans,weight:"bold",size:12pt,fill:blue)
  show heading:set block(width:100%,sticky:true,above:13.8pt,below:7.8pt)
  show heading.where(level:1):h=>context block(width:100%,sticky:true,above:13.8pt,below:7.8pt,align(center,[#if h.numbering!=none{[#counter(heading).display(h.numbering) ]}#upper(h.body)]))
  show heading.where(level:2):set text(fill:red,size:12pt)
  show heading.where(level:2):set block(above:9.8pt,below:7.8pt)
  show heading.where(level:3):set text(fill:green,size:11pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(fill:green,size:10pt,style:"italic")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:7.8pt,below:7.8pt)
  show figure.caption:c=>context block(width:100%,sticky:true,below:4pt,{
    set text(font:sans,size:10pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:7.5pt,justify:false)
    align(left,text(fill:blue,weight:"bold",[#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering)]}]))
    parbreak()
    align(left,emph(c.body))
  })
  set table(align:left+top,inset:4pt)
  show table.cell:set text(font:sans,size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation:set block(above:8pt,below:8pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  if has(meta.title){block(width:100%,sticky:true,below:13.8pt,align(center,text(font:sans,size:14pt,weight:"bold",fill:blue,meta.title)))}
  if named and authors.len()>0{
    for a in authors{
      block(width:100%,above:6pt,below:6pt,align(right,{
        set text(font:sans,size:11pt)
        set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
        strong(a.name)
        if has(a.at("orcid",default:"")){parbreak();[ORCID: #a.orcid]}
        if aff(a).len()>0{parbreak();aff(a).join(linebreak())}
        if has(a.at("email",default:"")){parbreak();link("mailto:"+a.email,a.email)}
      }))
    }
  }
  if has(s("abstract")){
    heading(numbering:none)[ABSTRACT]
    s("abstract")
    parbreak()
  }
  if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:7.8pt,[#text(fill:red,weight:"bold")[Keywords:] #meta.keywords_list.join(", ")])}
  if has(s("body")){s("body")}
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if named{
    if has(s("acknowledgements")) or has(s("funding")){
      block(width:100%,above:8pt,[#text(fill:red,weight:"bold")[Acknowledgements:] #if has(s("acknowledgements")){s("acknowledgements")}else{s("funding")}])
      if has(s("acknowledgements")) and has(s("funding")){s("funding");parbreak()}
    }
    if has(s("author-biographies")) or has(s("author-contacts")) or has(m("author_phone")) or has(m("author_address")){
      heading(numbering:none)[Biodata and contact addresses of authors]
      {
        show figure.where(kind:image):set figure(numbering:none)
        show figure.caption.where(kind:image): c => if has(c.body){align(left,text(size:10pt,c.body))}
        if has(s("author-biographies")){s("author-biographies");parbreak()}
      }
      for a in authors{
        block(width:100%,sticky:true,strong(a.name))
        if aff(a).len()>0{aff(a).join("; ");parbreak()}
        if has(a.at("email",default:"")){[Email: #link("mailto:"+a.email,a.email)];parbreak()}
      }
      if has(m("author_address")){[Address: #m("author_address")];parbreak()}
      if has(m("author_phone")){[Phone: #m("author_phone")];parbreak()}
      if has(s("author-contacts")){s("author-contacts");parbreak()}
    }
  }
  if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:7.8pt,hanging-indent:1.27cm)
  }
  let appendices() = if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: (..ns) => if ns.pos().len()==1 { [Appendix #numbering("A", ns.pos().first())] } else { numbering("A.1", ..ns.pos()) }, supplement:[Appendix])
    let part(run) = if run.len()>0 { context {
      let a=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=a+str(n)
      set figure(numbering:num)
      set math.equation(numbering:n=>[(#num(n))])
      run.join()
    }}
    let parts=s("appendix").at("children",default:(s("appendix"),))
    let run=()
    let restart()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    if not parts.any(x=>x.func()==heading and x.depth==1) { heading[ ]; restart() }
    for x in parts {
      if x.func()==heading and x.depth==1 { part(run); run=(); restart(); x }
      else { run.push(x) }
    }
    part(run)
  }
  appendices()
}
