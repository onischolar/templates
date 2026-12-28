#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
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

  let short=g("kind",d:"full")=="abstract"
  let mg=(top:13.7mm,bottom:25.4mm,left:if short{15.8mm}else{16mm},right:if short{15.8mm}else{16mm})
  set page(paper:"a4",margin:mg,columns:if short{1}else{2},numbering:none)
  set columns(gutter:6.35mm)

  set text(font:face,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:14.4pt,justify:true,leading:2pt,spacing:6pt)
  set heading(numbering:(..n)=>{
    let a=n.pos()
    if a.len()==1{numbering("I.",a.first())}
    else if a.len()==2{numbering("A.",a.last())}
    else if a.len()==3{numbering("1)",a.last())}
    else{numbering("a)",a.last())}
  })
  show heading:set text(font:face,size:10pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:4pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):smallcaps
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic")
  set figure(gap:4pt)
  set figure.caption(separator:[. ])
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:face,size:8pt)
  show figure.caption:set par(first-line-indent:0pt,justify:true)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"I")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set table(inset:3pt)
  show table:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)

  let grouped(mark-size:10pt,with-email:true)={
    let marks=orgs.enumerate().map(((i,o))=>str(i+1))
    text(size:mark-size,authors.map(a=>[
      #a.name#if orgs.len()>1 and units(a).len()>0{super(units(a).map(u=>marks.at(orgs.position(x=>x.name==u.name))).join(","))}
    ]).join([, ]))
    for (j,o) in orgs.enumerate(){
      parbreak()
      let emails=authors.filter(a=>units(a).any(u=>u.name==o.name)).map(a=>a.at("email",default:"")).filter(has)
      text(size:mark-size,[#if orgs.len()>1{super(marks.at(j))}#o.name#if with-email and emails.len()>0{[, #emails.join(", ")]}])
    }
    let extra=authors.filter(a=>units(a).len()==0).map(a=>a.at("email",default:"")).filter(has)
    if extra.len()>0{parbreak();text(size:mark-size,extra.join(", "))}
  }
  let row-byline()={
    let cells=authors.map(a=>block(width:100%,align(center,{
      set text(size:9pt)
      a.name
      if units(a).len()>0{
        parbreak()
        emph(units(a).map(x=>x.name).join([; ]))
      }
      if has(a.at("email",default:"")){parbreak();a.email}
    })))
    grid(columns:(1fr,)*calc.min(authors.len(),3),column-gutter:8mm,row-gutter:5pt,..cells)
  }

  let title-block=block(width:100%,{
    set par(first-line-indent:0pt,justify:false,spacing:2pt,leading:2pt)
    align(center,text(size:24pt,meta.title))
    if authors.len()>0{v(16pt);row-byline()}
    v(12pt)
  })
  if short{title-block}else{place(top,scope:"parent",float:true,title-block)}
  if short{
    set heading(numbering:none)
    show heading:set align(left)
    if has(s("abstract")){
      heading(numbering:none)[Abstract Text]
      s("abstract")
    }
    if meta.keywords_list.len()>0{
      block(above:4pt,below:6pt,[#strong[Keywords:] #meta.keywords_list.join(", ")])
    }
    if named and has(g("funding")){
      footnote(numbering:n=>[],g("funding"))
    }
    slots.body
  }else{

  if has(s("abstract")){
    block(width:100%,below:5pt,{
      set text(size:9pt,weight:"bold")
      set par(first-line-indent:1em,justify:true,leading:2pt,spacing:2pt)
      [#emph[Abstract]—#s("abstract")]
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,below:5pt,{
      set text(size:9pt,weight:"bold",style:"italic")
      set par(first-line-indent:1em,justify:true,leading:2pt,spacing:2pt)
      [Keywords—#meta.keywords_list.join(", ")]
    })
  }
  if named and has(g("funding")){
    footnote(numbering:n=>[],g("funding"))
  }
  slots.body

  }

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

