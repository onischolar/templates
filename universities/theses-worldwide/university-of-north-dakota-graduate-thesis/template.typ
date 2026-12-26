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
  let kind=if doctoral{[Dissertation]}else{[Thesis]}
  let work=("approval","permission","acknowledgements","ai-disclosure","dedication","abstract","body","bibliography","accessibility","appendix").any(k=>has(s(k)))
  let next()=pagebreak(weak:true)
  let margins=(top:1in,bottom:1in,left:1in,right:1in)
  let tall=(top:2in,bottom:1in,left:1in,right:1in)
  let roman-footer=context align(center,counter(page).display("i"))
  show: oni-academic-defaults
  show: oni-figures
  set document(title:if has(meta.title){meta.title}else{kind},author:names)
  set page(paper:"us-letter",margin:tall,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:0pt,spacing:0pt,justify:false)
  align(center,{
    v(40pt)
    if has(meta.title){block(upper(meta.title))}
    v(30pt)
    if names.len()>0{
      par([by])
      v(24pt)
      par(name-text)
      if has(m("previous_degrees")){
        for d in m("previous_degrees").split(";").filter(has){par(d)}
      }
    }
    v(48pt)
    par([A #kind])
    v(15.6pt)
    par([Submitted to the Graduate Faculty])
    v(15.6pt)
    par([of the])
    v(15.6pt)
    par([University of North Dakota])
    if has(m("degree_name")){
      v(15.6pt)
      par([in partial fulfillment of the requirements])
      v(15.6pt)
      par([for the Degree of])
      v(15.6pt)
      par(m("degree_name"))
    }
    v(43pt)
    par([Grand Forks, North Dakota])
    v(15pt)
    if has(m("year")){
      par(m("month"))
      par(m("year"))
    }
    v(16pt)
  })
  if work{
    next()
    set page(margin:margins,numbering:"i",footer:roman-footer,footer-descent:8pt)
    counter(page).update(2)
    if named and m("copyright")=="yes" and names.len()>0 and has(m("year")){
      v(1fr)
      align(center,[Copyright #m("year") #name-text])
      v(108pt)
      next()
    }
    if named and has(s("approval")){
      set page(margin:tall)
      set par(first-line-indent:(amount:0.5in,all:true),leading:0pt,spacing:0pt,justify:false)
      s("approval")
      v(18pt)
      {
        set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
        if has(m("committee_chair")){par([#m("committee_chair"), Committee Chair])}
        if has(m("committee_members")){
          for member in m("committee_members").split(";").filter(has){par(member)}
        }
      }
      next()
    }
    if named and has(s("permission")){
      set page(margin:tall)
      align(center,text(weight:"bold",[PERMISSION]))
      v(18pt)
      let rows=(
        if has(meta.title){([Title],meta.title)}else{()},
        if has(m("department")){([Department],m("department"))}else{()},
        if has(m("degree_name")){([Degree],m("degree_name"))}else{()}
      ).flatten()
      if rows.len()>0{grid(columns:(90pt,1fr),gutter:4pt,row-gutter:18pt,align:left+top,..rows)}
      v(20pt)
      set par(first-line-indent:(amount:0.5in,all:true),leading:0pt,spacing:0pt,justify:false)
      s("permission")
      if names.len()>0 or has(m("permission_date")){
        v(24pt)
        align(right,block(width:180pt,{
          set par(first-line-indent:0pt)
          if names.len()>0{par(name-text)}
          if has(m("permission_date")){par(m("permission_date"))}
        }))
      }
      next()
    }
    set page(margin:margins)
    set par(first-line-indent:(amount:0.5in,all:true),leading:12pt,spacing:12pt,justify:false)
    show heading:set text(size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt)
    show heading:set block(above:18pt,below:12pt,sticky:true)
    show heading.where(level:1):set align(center)
    let front-title(t,outlined:true)=heading(level:1,numbering:none,outlined:outlined,t)
    [#metadata(none)<und-contents-start>]
    context if query(selector(heading.where(outlined:true)).after(<und-contents-start>)).len()>0{
      front-title([TABLE OF CONTENTS],outlined:false)
      {
        set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
        outline(title:none,target:selector(heading.where(outlined:true)).after(<und-contents-start>),depth:5,indent:0.25in)
      }
      next()
    }
    context if query(figure.where(kind:image,outlined:true)).len()>0{
      front-title([LIST OF FIGURES])
      set par(first-line-indent:0pt)
      outline(title:none,target:figure.where(kind:image,outlined:true))
      next()
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0{
      front-title([LIST OF TABLES])
      set par(first-line-indent:0pt)
      outline(title:none,target:figure.where(kind:table,outlined:true))
      next()
    }
    if named and has(s("acknowledgements")){
      set page(margin:tall)
      front-title([ACKNOWLEDGEMENTS])
      s("acknowledgements")
      next()
    }
    if named and has(s("ai-disclosure")){
      s("ai-disclosure")
      next()
    }
    if named and has(s("dedication")){
      set page(numbering:none,footer:none)
      counter(page).update(n=>n - 1)
      align(center+horizon,block(width:100%,s("dedication")))
      next()
    }
    if has(s("abstract")){
      front-title([ABSTRACT])
      s("abstract")
      next()
    }
    set page(numbering:"1",footer:context align(center,counter(page).display("1")),footer-descent:8pt)
    counter(page).update(1)
    next()
    set heading(numbering:none)
    show heading.where(level:1):h=>{next();h}
    show heading.where(level:3):set text(style:"italic")
    show heading.where(level:4):set block(inset:(left:0.5in))
    show heading.where(level:5):set text(style:"italic")
    show heading.where(level:5):set block(inset:(left:0.5in))
    set figure(gap:6pt)
    set figure.caption(position:top)
    show figure.caption:c=>context align(left,block(width:100%,sticky:true,below:6pt,{
      set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
      strong([#c.supplement #c.counter.display(c.numbering)])
      linebreak()
      emph(c.body)
    }))
    set table(align:left+top,inset:4pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      next()
      heading(level:1,numbering:none,[REFERENCES])
      render-bib(s("bibliography"),size:12pt,leading:12pt,entry-spacing:12pt,hanging-indent:0.5in)
    }
    if has(s("accessibility")){
      next()
      heading(level:1,numbering:none,[Appendix A])
      s("accessibility")
    }
    if has(s("appendix")){
      next()
      counter(heading).update(if has(s("accessibility")){1}else{0})
      set heading(numbering:(..n)=>[Appendix #numbering("A",n.pos().first()):],supplement:none)
      show heading.where(level:2):set heading(numbering:none)
      show heading.where(level:3):set heading(numbering:none)
      show heading.where(level:4):set heading(numbering:none)
      show heading.where(level:5):set heading(numbering:none)
      s("appendix")
    }
  }
}
