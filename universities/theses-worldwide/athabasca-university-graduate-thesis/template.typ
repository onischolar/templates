#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).filter(has)}else{()}
  let name-text=if names.len()>0{names.join(", ")}else{[]}
  let doctoral=m("degree")=="doctoral"
  let kind=if doctoral{[DISSERTATION]}else{[THESIS]}
  let lead=if m("spacing")=="onehalf"{6pt}else{12pt}
  let justify=m("alignment")=="justified"
  let margin=(left:if m("binding")=="binding"{1.5in}else{1in},right:1in,top:1in,bottom:1in)
  // FGS requires a capitalized short title of fewer than 50 characters.
  let running=if has(m("running_title")){m("running_title")}else{meta.title}
  let short=""
  if has(running){
    for word in upper(str(running)).split(regex("\s+")).filter(w=>w!=""){
      let next=if short==""{word}else{short+" "+word}
      if next.clusters().len()<=49{short=next}
      else if short!=""{break}
    }
  }
  let work=("approval","dedication","acknowledgements","abstract","preface","abbreviations","body","endnotes","bibliography","appendix").any(k=>has(s(k)))
  let next()=pagebreak(weak:true)
  show: oni-academic-defaults
  show: oni-figures
  set document(title:if has(meta.title){meta.title}else{kind},author:names)
  set page(paper:"us-letter",margin:margin,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"CA",top-edge:1em,bottom-edge:0pt)
  set par(leading:12pt,spacing:12pt,justify:false)
  align(center,{
    v(24pt)
    [ATHABASCA UNIVERSITY]
    v(50pt)
    if has(meta.title){par(upper(meta.title))}
    if names.len()>0{
      par([BY])
      par(upper(name-text))
    }
    v(34pt)
    par([A #kind])
    par([SUBMITTED TO THE FACULTY OF GRADUATE STUDIES])
    if has(m("degree_name")){
      par([IN PARTIAL FULFILLMENT OF THE REQUIREMENTS FOR THE DEGREE OF])
      par(upper(m("degree_name")))
    }
    v(36pt)
    if has(m("faculty")){par(upper(m("faculty")))}
    par([ATHABASCA, ALBERTA])
    if has(m("month")) or has(m("year")){
      v(12pt)
      par(upper((m("month"),m("year")).filter(has).join(", ")))
    }
    if names.len()>0 and has(m("year")){
      par([© #upper(name-text) #m("year")])
      if m("license") not in ("copyright",none,""){
        par([This work is licensed under #link("https://creativecommons.org/licenses/"+m("license")+"/4.0/",upper("CC "+m("license")+" 4.0")).])
      }
    }
  })
  if work{
    next()
    set page(numbering:"i",footer:context align(right,counter(page).display("i")),footer-descent:0.5in)
    counter(page).update(2)
    set par(leading:lead,spacing:lead,first-line-indent:(amount:0.5in,all:true),justify:justify)
    show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
    show heading:set text(size:12pt,weight:"regular")
    show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(above:lead+6pt,below:lead,sticky:true)
    let front-title(t)=align(center,heading(level:1,numbering:none,t))
    if named and has(s("approval")){
      front-title([Approval Page])
      s("approval")
      next()
    }
    if named and has(s("dedication")){
      front-title([Dedication])
      s("dedication")
      next()
    }
    if named and has(s("acknowledgements")){
      front-title([Acknowledgement])
      s("acknowledgements")
      next()
    }
    set page(header:if has(short){align(left,short)}else{none},header-ascent:0.5in)
    if has(s("abstract")){
      front-title([Abstract])
      {
        set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
        s("abstract")
      }
      if meta.keywords_list.len()>0{
        [#emph([Keywords:]) #meta.keywords_list.join(", ")]
      }
      next()
    }
    if named and has(s("preface")){
      front-title([Preface])
      s("preface")
      next()
    }
    context if query(heading.where(outlined:true)).any(h=>h.body!=[Table of Contents]){
      front-title([Table of Contents])
      {
        set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
        outline(title:none,depth:5,indent:0.25in)
      }
      next()
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0{
      front-title([List of Tables])
      set par(first-line-indent:0pt,justify:false)
      outline(title:none,target:figure.where(kind:table,outlined:true))
      next()
    }
    context if query(figure.where(kind:image,outlined:true)).len()>0{
      front-title([List of Figures and Illustrations])
      set par(first-line-indent:0pt,justify:false)
      outline(title:none,target:figure.where(kind:image,outlined:true))
      next()
    }
    if has(s("abbreviations")){
      front-title([List of Symbols, Nomenclature, or Abbreviations])
      set par(first-line-indent:0pt,justify:false)
      s("abbreviations")
      next()
    }
    set page(numbering:"1",footer:context align(right,counter(page).display("1")),footer-descent:0.5in)
    counter(page).update(1)
    next()
    counter(heading).update(0)
    set heading(numbering:(..n)=>[Chapter #numbering("1",n.pos().first()).],supplement:[Chapter])
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set text(weight:"bold")
    show heading.where(level:1):h=>{next();h}
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:2):set text(weight:"bold")
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:3):set text(weight:"bold",style:"italic")
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:4):h=>strong([#h.body. ])
    show heading.where(level:5):set heading(numbering:none)
    show heading.where(level:5):h=>strong(emph([#h.body. ]))
    set figure(gap:6pt)
    set figure.caption(position:top)
    show figure.caption:c=>context align(left,block(width:100%,sticky:true,below:6pt,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      strong([#c.supplement #c.counter.display(c.numbering)])
      linebreak()
      emph(c.body)
    }))
    set table(align:left+top,inset:4pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    if has(s("body")){oni-run-in-headings(s("body"))}
    if has(s("endnotes")){
      next()
      front-title([Endnotes])
      s("endnotes")
    }
    if has(s("bibliography")){
      next()
      heading(level:1,numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0.5in)
    }
    if has(s("appendix")){
      next()
      counter(heading).update(0)
      set heading(numbering:(..n)=>[Appendix #numbering("A",n.pos().first()):],supplement:none)
      oni-run-in-headings(s("appendix"))
    }
  }
}
