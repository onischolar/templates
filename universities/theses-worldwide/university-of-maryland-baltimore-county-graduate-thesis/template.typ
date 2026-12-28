#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).filter(has)}else{()}
  let author=if names.len()>0{names.join(", ")}else{[]}
  let doctoral=m("degree_type")=="dissertation"
  let kind=if doctoral{[Dissertation]}else{[Thesis]}
  let degree=m("degree")
  let is-apa=m("chapter_format")=="apa"
  let full=("approval","vita","abstract","preface","foreword","dedication","acknowledgements","abbreviations","body","appendix","glossary","bibliography","index").any(k=>has(s(k)))
  let next()=pagebreak(weak:true)
  let front-title(x,outlined:true,alignment:left)=align(alignment,heading(level:1,numbering:none,outlined:outlined,x))
  let title-page()=align(center,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    v(if doctoral{67pt}else{122pt})
    if has(meta.title){block(upper(meta.title))}
    if names.len()>0{
      v(if doctoral{30pt}else{15pt})
      par([By])
      par(author)
    }
    v(if doctoral{58pt}else{50pt})
    set par(leading:0pt,spacing:0pt)
    par([#kind submitted to the Faculty of the Graduate School of the])
    par([University of Maryland, Baltimore County, in partial fulfillment])
    par([of the requirements for the degree of])
    if has(degree){par(degree)}
    if has(m("year")){par(m("year"))}
  })
  show: oni-academic-defaults
  show: oni-figures
  set document(title:if has(meta.title){meta.title}else{kind},author:names)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:0.5in,all:true),justify:false)
  show heading:set text(size:14pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(above:24pt,below:10pt,sticky:true)
  if not full{
    title-page()
  }else{
    pagebreak()
    if named and (has(s("approval")) or has(m("advisor_name"))){
      if has(s("approval")){
        set heading(outlined:false)
        s("approval")
      }else{
        set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
        v(112pt)
        strong([APPROVAL SHEET])
        v(48pt)
        grid(columns:(2.35in,1fr),column-gutter:10pt,row-gutter:24pt,align:(left+top,left+top),
          [Title of #kind:],meta.title,
          [Name of Candidate:],[#author #linebreak() #degree#if has(m("year")){[, #m("year")]}],
          [#kind and Abstract Approved:],[
            #line(length:100%,stroke:0.5pt)
            #m("advisor_name")
            #linebreak()
            #m("advisor_rank")
            #linebreak()
            #m("department")
          ]
        )
        v(70pt)
        [Date Approved: #if has(m("approval_date")){m("approval_date")}else{line(length:1.4in,stroke:0.5pt)}]
      }
      next()
    }
    if named and has(s("vita")){
      set heading(numbering:none,outlined:false)
      s("vita")
      next()
    }
    if has(s("abstract")){
      v(if doctoral{37pt}else{64pt})
      align(left,strong([ABSTRACT]))
      v(58pt)
      {
        set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
        grid(columns:(2.3in,1fr),column-gutter:0.15in,row-gutter:18pt,align:(left+top,left+top),
          [Title of Document:],[#upper(meta.title) #v(14pt) #author#if has(degree){[, #degree]}#if has(m("year")){[, #m("year")]}],
          ..if named and has(m("advisor_name")){([Directed By:],[#m("advisor_rank") #m("advisor_name") #linebreak() #m("department")])}else{()}
        )
      }
      v(24pt)
      s("abstract")
      next()
    }
    title-page()
    next()
    if named and names.len()>0 and has(m("year")) and m("copyright")=="yes"{
      align(center,{
        v(if doctoral{120pt}else{147pt})
        set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
        par([© Copyright by])
        par(author)
        par(m("year"))
      })
      next()
    }
    block(height:0pt,width:0pt)
    pagebreak()
    set page(numbering:"i",number-align:center+bottom)
    counter(page).update(2)
    for (k,lab) in (("preface",[Preface]),("foreword",[Foreword]),("dedication",[Dedication]),("acknowledgements",[Acknowledgements])){
      if named and has(s(k)){
        front-title(lab)
        s(k)
        next()
      }
    }
    context if query(heading.where(outlined:true)).len()>0{
      front-title([Table of Contents],outlined:false,alignment:if doctoral{left}else{center})
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
      show outline.entry.where(level:1):set block(above:12pt)
      outline(title:none,depth:5,indent:0.2in)
      next()
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0{
      front-title([List of Tables])
      set par(first-line-indent:0pt,leading:0pt,spacing:12pt)
      outline(title:none,target:figure.where(kind:table,outlined:true))
      next()
    }
    context if query(figure.where(kind:image,outlined:true)).len()>0{
      front-title([List of Figures])
      set par(first-line-indent:0pt,leading:0pt,spacing:12pt)
      outline(title:none,target:figure.where(kind:image,outlined:true))
      next()
    }
    if has(s("abbreviations")){
      front-title([List of Abbreviations])
      set par(first-line-indent:0pt,leading:0pt,spacing:12pt)
      s("abbreviations")
      next()
    }
    set page(numbering:"1",number-align:center+bottom)
    counter(page).update(1)
    next()
    counter(heading).update(0)
    set heading(numbering:none,supplement:[Chapter])
    show heading.where(level:1):set heading(numbering:if is-apa{none}else{n=>[Chapter #n:]},supplement:[Chapter])
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    show heading.where(level:2):set text(size:13pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold")
    show heading.where(level:4):set text(size:12pt,style:"italic",weight:"bold")
    show heading.where(level:5):set text(size:12pt,style:"italic",weight:"regular")
    show heading.where(level:6):set text(size:12pt,style:"italic",weight:"regular")
    set table(align:left+top,inset:4pt)
    show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    show figure.caption:set block(width:100%,sticky:true)
    set figure(gap:6pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    if has(s("body")){
      if not is-apa{
        show heading.where(level:1):set block(above:0pt)
        show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set block(above:24pt,below:12pt,sticky:true)
        show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set par(first-line-indent:0pt)
        show heading.where(level:1):it=>{
          next()
          it
        }
        s("body")
      }else{
        show heading:set text(size:12pt,weight:"bold")
        show heading.where(level:1):set align(center)
        show heading.where(level:2):set align(left)
        show heading.where(level:3):set text(style:"italic")
        show heading.where(level:4):h=>strong([#h.body. ])
        show heading.where(level:5):h=>strong(emph([#h.body. ]))
        oni-run-in-headings(s("body"))
      }
    }
    if has(s("appendix")){
      next()
      counter(heading).update(0)
      show heading.where(level:1):set heading(numbering:n=>[Appendix #numbering("A",n):],supplement:none)
      s("appendix")
    }
    if has(s("glossary")){
      next()
      front-title([Glossary])
      set par(first-line-indent:0pt,leading:0pt,spacing:12pt)
      s("glossary")
    }
    if has(s("bibliography")){
      next()
      front-title([References])
      render-bib(s("bibliography"),size:12pt,leading:0pt,entry-spacing:15.6pt,hanging-indent:0.5in)
    }
    if has(s("index")){
      next()
      front-title([Index])
      set par(first-line-indent:0pt,leading:0pt,spacing:12pt)
      s("index")
    }
    next()
    set page(numbering:none,footer:none)
    block(height:0pt,width:0pt)
  }
}
