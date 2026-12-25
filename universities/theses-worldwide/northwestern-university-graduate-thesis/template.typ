#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let field(k,default:"")={
    let x=meta.at(k,default:default)
    if x in ("",none){default}else{x}
  }
  let part(k)=slots.at(k,default:[])
  let nonempty(x)=x not in ("",none,[],[ ])
  let present(k)=nonempty(part(k))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(x=>x.name)}else{()}
  let author=names.join(", ")
  let doctoral=field("degree_type",default:"doctoral")=="doctoral"
  let degree=field("degree",default:if doctoral{"Doctor of Philosophy"}else{"Master of Science"})
  let program=field("program")
  let month=field("month")
  let year=field("year")
  let date=(month,year).filter(nonempty).join(" ")
  let copyright=named and field("copyright",default:"off")=="on"
  let hasbib=present("bibliography") or slots.at("bib_entries",default:()).len()>0
  let substantial=("abstract","acknowledgements","preface","abbreviations","glossary","dedication","introduction","body","plates","appendix","biography").any(present) or hasbib
  let gap=15.6pt
  let single=1.8pt
  let baseline=27.6pt
  let next()=pagebreak(weak:true)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:0pt,justify:false)
  show link:set text(fill:black)
  let tight(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,{
    align(center,{
      set par(leading:gap,spacing:gap,first-line-indent:0pt,justify:false)
      v(8.2pt)
      [NORTHWESTERN UNIVERSITY]
      v(1fr)
      block(width:100%,meta.title)
      v(1fr)
      if doctoral{[A DISSERTATION]}else{[A THESIS]}
      v(1fr)
      tight([SUBMITTED TO THE GRADUATE SCHOOL \
      IN PARTIAL FULFILLMENT OF THE REQUIREMENTS])
      v(1fr)
      [for the degree]
      v(1fr)
      upper(degree)
      if nonempty(program){v(1fr);program}
      if nonempty(author){
        v(1fr)
        [By]
        v(25.4pt)
        author
      }
      v(1fr)
      [EVANSTON, ILLINOIS]
      if nonempty(date){v(1fr);date}
      v(7pt)
    })
  })
  let section(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  show heading:it=>block(width:100%,above:if it.level==1{gap}else{gap+12pt},below:gap,sticky:true,{
    set text(weight:if it.level==1{"regular"}else{"bold"},size:12pt)
    set par(leading:gap,spacing:gap,first-line-indent:0pt,justify:false)
    align(if it.level==1{center}else{left},it)
  })
  let front(k,t,compact:false)=if present(k){
    section(t)
    if compact{tight(part(k))}else{part(k)}
    next()
  }
  let list(t,selector)=context if query(selector).len()>0{
    section(t)
    tight(outline(title:none,target:selector))
    next()
  }
  if substantial or copyright{
    set page(numbering:"1",header:auto,footer:none,number-align:top+right,margin:(left:1in,right:1in,top:1in+8.2pt,bottom:1in),header-ascent:16.2pt)
    counter(page).update(2)
    next()
    if copyright{
      v(355pt)
      align(center,{
        [© Copyright by #author#if nonempty(year){[, #year]}]
        linebreak()
        field("copyright_note",default:"All Rights Reserved")
      })
      next()
    }
    if present("abstract"){
      v(37.6pt)
      section([Abstract])
      part("abstract")
      next()
    }
    if named{front("acknowledgements",[Acknowledgment])}
    front("preface",[Preface])
    front("abbreviations",[List of Abbreviations],compact:true)
    front("glossary",[Glossary],compact:true)
    if named and present("dedication"){
      v(276pt)
      align(center,emph(part("dedication")))
      next()
    }
    if present("body") or present("introduction") or present("appendix") or hasbib or present("plates"){
      section([Table of Contents],listed:false)
      outline(title:none,target:heading.where(outlined:true),depth:5,indent:15pt)
      next()
      list([List of Tables],figure.where(kind:table,outlined:true))
      list([List of Figures],figure.where(kind:image,outlined:true))
    }
    set par(first-line-indent:(amount:36pt,all:true))
    let flow(c)={
      for x in seq(c){
        if major(x){next()}
        x
      }
    }
    show quote.where(block:true):it=>tight(it)
    show footnote.entry:it=>tight(it)
    set table(align:left+top)
    show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
    set figure(gap:7pt)
    show figure:set block(above:baseline,below:baseline)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(if it.kind==table{left}else{center},tight(it)))
    if present("introduction"){
      set heading(numbering:none)
      if not seq(part("introduction")).any(major){section([Introduction])}
      part("introduction")
      next()
    }
    if present("body"){
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Chapter])
      flow(part("body"))
    }
    if present("plates"){
      next()
      section([Tables, Illustrations, Figures or Graphs])
      part("plates")
    }
    if hasbib{
      next()
      section([References])
      render-bib(part("bibliography"),size:12pt,leading:single,entry-spacing:gap,hanging-indent:36pt)
    }
    if present("appendix"){
      next()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
      if not seq(part("appendix")).any(major){heading(level:1)[Supplementary Material]}
      flow(part("appendix"))
    }
    if named and present("biography"){next();section([Vita]);part("biography")}
  }
}
