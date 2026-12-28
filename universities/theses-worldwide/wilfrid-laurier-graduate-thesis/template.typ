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
  let size=if m("font_size")=="11"{11pt}else{12pt}
  let work=("abstract","acknowledgements","body","endnotes","appendix","bibliography").any(k=>has(s(k)))
  let next()=pagebreak(weak:true)
  let front-title(t)=align(center,heading(level:1,numbering:none,outlined:false,t))
  show: oni-academic-defaults
  show: oni-figures
  set document(title:if has(meta.title){meta.title}else{kind},author:names)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:latin-serif,size:size,lang:"en",region:"CA",top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:size*1.3,spacing:size*1.3,justify:false)
  {
    align(center,{
      v(28pt)
      if has(meta.title){block(text(weight:"bold",meta.title))}
      v(32pt)
      if names.len()>0{
        [by]
        par(name-text)
        if has(m("previous_degrees")){par(m("previous_degrees"))}
      }
      v(72pt)
      par(kind)
      v(60pt)
      if has(m("department")){par([Submitted to the Department/Faculty of #m("department")])}
      if has(m("degree_name")){
        par([in partial fulfilment of the requirements for])
        par(m("degree_name"))
      }
      par([Wilfrid Laurier University])
      v(1fr)
      if names.len()>0 and has(m("year")){[© #name-text #m("year")]}
      v(64pt)
    })
  }
  if work{
    next()
    set page(numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:0.5in)
    counter(page).update(1)
    set par(first-line-indent:(amount:0.5in,all:true),leading:size*1.3,spacing:size*1.3)
    show heading:set text(size:size,weight:"bold")
    show heading:set par(first-line-indent:0pt)
    show heading:set block(above:1.5*size,below:size,sticky:true)
    if has(s("abstract")){
      front-title([Abstract])
      s("abstract")
      next()
    }
    if named and has(s("acknowledgements")){
      front-title([Acknowledgments])
      s("acknowledgements")
      next()
    }
    context if query(heading.where(outlined:true)).len()>0{
      front-title([Table of Contents])
      set par(first-line-indent:0pt,leading:size*1.3,spacing:size*1.3)
      outline(title:none,depth:3,indent:1em)
      next()
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0{
      front-title([List of Tables])
      set par(first-line-indent:0pt)
      outline(title:none,target:figure.where(kind:table,outlined:true))
      next()
    }
    context if query(figure.where(kind:image,outlined:true)).len()>0{
      front-title([List of Figures])
      set par(first-line-indent:0pt)
      outline(title:none,target:figure.where(kind:image,outlined:true))
      next()
    }
    set page(numbering:"1",footer:context align(center,counter(page).display("1")),footer-descent:0.5in)
    counter(page).update(1)
    next()
    set heading(numbering:"1.1",supplement:[Section])
    show heading.where(level:1):set align(center)
    set figure(gap:5pt)
    show figure.caption:set text(size:size)
    show figure.caption:set par(first-line-indent:0pt,leading:size*1.3,spacing:size*1.3)
    show figure.caption:set block(width:100%,sticky:true,below:6pt)
    show figure.caption:set align(left)
    set table(align:left+top,inset:4pt)
    show table.cell:set par(first-line-indent:0pt,leading:size*1.3,spacing:size*1.3)
    show footnote.entry:set text(size:size)
    show footnote.entry:set par(first-line-indent:0pt,leading:size*1.3,spacing:size*1.3)
    if has(s("body")){s("body")}
    if has(s("endnotes")){
      next()
      heading(level:1,numbering:none,[Endnotes])
      s("endnotes")
    }
    if has(s("appendix")){
      next()
      counter(heading).update(0)
      set heading(numbering:(..n)=>[Appendix #numbering("A.1",..n.pos())],supplement:none)
      s("appendix")
    }
    if has(s("bibliography")){
      next()
      heading(level:1,numbering:none,[References])
      render-bib(s("bibliography"),size:size,leading:size,entry-spacing:size,hanging-indent:0.5in)
    }
  }
}
