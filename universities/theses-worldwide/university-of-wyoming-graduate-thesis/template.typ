#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).filter(has)}else{()}
  let author=if names.len()>0{names.join(", ")}else{[]}
  let degree=m("degree")
  let date=if has(m("year")){[#m("month") #m("year")]}else{[]}
  let kind=if m("degree_type")=="dissertation"{[dissertation]}else{[thesis]}
  let work=("approval","abstract","acknowledgements","dedication","abbreviations","body","bibliography","appendix").any(k=>has(s(k)))
  let next()=pagebreak(weak:true)
  let marg=1in
  let front-title(t,outlined:true)={
    show heading:set text(weight:"regular")
    align(center,heading(level:1,numbering:none,outlined:outlined,t))
  }
  let title-page()=align(center,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if has(meta.title){block(strong(meta.title))}
    v(112pt)
    if names.len()>0{
      par([By])
      par(author)
    }
    v(80pt)
    if has(m("department")){
      par([A #kind submitted to the #m("department")])
      par([and the University of Wyoming])
    }else{
      par([A #kind submitted to the University of Wyoming])
    }
    par([in partial fulfillment of the requirements])
    if has(degree){par([for the degree of #strong(degree)])}
    if has(m("major")){
      par([in])
      par(strong(m("major")))
    }
    v(65pt)
    par([Laramie, Wyoming])
    if has(date){par(date)}
  })
  show: oni-academic-defaults
  show: oni-figures
  set document(title:if has(meta.title){meta.title}else{kind},author:names)
  set page(paper:"us-letter",margin:marg,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:0.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:24pt,below:12pt,sticky:true)
  if work and named and (has(s("approval")) or (names.len()>0 and has(m("defense_date")) and has(m("committee_chair")))){
    if has(s("approval")){
      s("approval")
    }else{
      set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
      par([To the University of Wyoming:])
      {
        set par(first-line-indent:(amount:0.5in,all:true))
        par([The members of the Committee approve the #kind of #author presented on #m("defense_date").])
      }
      v(32pt)
      align(right,{
        par([#m("committee_chair"), Chairperson])
        if has(m("outside_member")){v(24pt);par([#m("outside_member"), Outside Member])}
        let committee=if has(m("committee")){m("committee").split(";").filter(has)}else{()}
        for member in committee{v(24pt);par(member)}
      })
      v(32pt)
      if has(m("unit_head")) or has(m("dean")){
        par([APPROVED:])
        if has(m("unit_head")){par(m("unit_head"))}
        if has(m("dean")){par(m("dean"))}
      }
    }
    next()
  }
  if work and has(s("abstract")){
    set page(margin:(top:1in,right:1in,left:1in,bottom:1in+15pt),numbering:"1",footer:context align(center,move(dy:-12pt,counter(page).display("1"))),footer-descent:15pt)
    counter(page).update(1)
    let abstract-author=if named and has(m("abstract_author")){m("abstract_author")}else{author}
    let parts=(
      if has(abstract-author){abstract-author}else{none},
      if has(meta.title){emph(meta.title)}else{none},
      if has(degree){degree}else{none},
      if has(m("department")){m("department")}else{none},
      if has(m("year")){[#m("month"), #m("year")]}else{none}
    ).filter(has)
    if parts.len()>0{
      set par(first-line-indent:0pt,hanging-indent:0.5in,leading:0pt,spacing:0pt)
      par([#parts.join([, ]).])
    }
    v(12pt)
    s("abstract")
    next()
  }
  set page(margin:marg,numbering:none,footer:none)
  title-page()
  if work{
    next()
    set page(numbering:"i",number-align:center+bottom,footer:auto)
    counter(page).update(2)
    if named and names.len()>0 and has(m("year")) and m("copyright")=="yes"{
      front-title([COPYRIGHT PAGE],outlined:false)
      v(76pt)
      align(center,[© #m("year"), #author])
      next()
    }
    if named and has(s("dedication")){
      front-title([DEDICATION PAGE])
      s("dedication")
      next()
    }
    if named and has(s("acknowledgements")){
      front-title([ACKNOWLEDGMENTS])
      s("acknowledgements")
      next()
    }
    context if query(heading.where(outlined:true)).len()>0{
      front-title([TABLE OF CONTENTS],outlined:false)
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      outline(title:none,depth:5,indent:0.25in)
      next()
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0{
      front-title([LIST OF TABLES])
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      outline(title:none,target:figure.where(kind:table,outlined:true))
      next()
    }
    context if query(figure.where(kind:image,outlined:true)).len()>0{
      front-title([LIST OF FIGURES])
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      outline(title:none,target:figure.where(kind:image,outlined:true))
      next()
    }
    if has(s("abbreviations")){
      front-title([LIST OF ABBREVIATIONS])
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      s("abbreviations")
      next()
    }
    set page(numbering:"1",number-align:center+bottom)
    counter(page).update(1)
    next()
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:[Chapter])
    show heading.where(level:1):set align(center)
    show heading.where(level:1):it=>{next();it}
    show heading.where(level:2):set text(weight:"bold")
    show heading.where(level:2).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5)):set heading(supplement:[Section])
    show heading.where(level:3):set text(weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    set table(align:left+top,inset:4pt)
    show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      next()
      front-title([REFERENCES])
      render-bib(s("bibliography"),size:12pt,leading:0pt,entry-spacing:12pt,hanging-indent:0.5in)
    }
    if has(s("appendix")){
      next()
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[APPENDIX #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:none)
      s("appendix")
    }
  }
}
