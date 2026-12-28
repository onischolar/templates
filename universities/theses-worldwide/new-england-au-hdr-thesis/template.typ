#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none or x==""{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let deg=m("degree",d:"phd")
  let award=if has(m("degree_title")){m("degree_title")}else if deg=="phd"{"Doctor of Philosophy"}else if deg=="mphil"{"Master of Philosophy"}else if deg=="masters"{"Master by Research"}else{""}
  let lead=if m("spacing",d:"1.5")=="2"{15.6pt}else{8.7pt}
  let fam=if m("font_family",d:"serif")=="sans"{latin-sans}else{latin-serif}
  show:oni-academic-defaults.with(repeat-caption:true,continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(continued)]))})
  show:oni-figures
  set document(title:m("title"),author:names)
  set text(font:fam,size:12pt,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:if m("binding")=="print"{(inside:30mm,outside:20mm,top:25mm,bottom:25mm)}else{25mm},numbering:none)
  set par(leading:lead,spacing:lead+6pt,justify:true,first-line-indent:0pt)
  let next()=pagebreak(weak:true)
  let front(t,x,listed:true)={
    next()
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,above:0pt,below:lead,sticky:true,text(size:14pt,weight:"bold",it.body))
    heading(t)
    x
  }
  align(center,{
    v(130pt)
    if has(m("title")){text(size:18pt,weight:"bold",m("title"))}
    if has(m("subtitle")){parbreak();text(size:18pt,weight:"bold",m("subtitle"))}
    v(34pt)
    if names.len()>0{text(size:18pt,weight:"bold",names.join(", "))}
    if named and has(m("qualifications")){parbreak();text(size:14pt,m("qualifications"))}
    v(38pt)
    [A thesis submitted for the degree of #award at the University of New England#if has(m("submission_year")){[ in #str(m("submission_year"))]}]
    if named and m("rtp")=="yes"{
      v(26pt)
      [This research has been conducted with the support of the Australian Government Research Training Program Scholarship.]
    }
  })
  next()
  set page(numbering:"i",number-align:center+bottom)
  if has(s("abstract")){front([Abstract],s("abstract"))}
  if named and has(s("declaration")){
    front([Certification],{
      s("declaration")
      if names.len()>0{parbreak();names.join(", ")}
      if has(m("declaration_date")){parbreak();m("declaration_date")}
      if has(s("signature")){
        parbreak()
        show image:set image(alt:"Candidate-provided signature")
        show figure.where(kind:image):set figure(numbering:none,outlined:false)
        show figure.where(kind:image):it=>it.body
        s("signature")
      }
    })
  }
  if has(s("acknowledgement-of-country")){front([Acknowledgement of Country],s("acknowledgement-of-country"))}
  if named and has(s("acknowledgements")){front([Acknowledgements],s("acknowledgements"))}
  context if query(heading.where(outlined:true)).len()>0{
    front([Table of Contents],{
      set par(leading:3pt,spacing:3pt,justify:false)
      outline(title:none,target:heading.where(outlined:true),indent:1.5em)
    },listed:false)
  }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or has(s("ethics")){
    next()
    set page(numbering:"1",footer:context align(if calc.odd(counter(page).get().first()){right}else{left},counter(page).display("1")),footer-descent:18pt)
    counter(page).update(1)
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Chapter #ns.pos().first():]}else{numbering("1.1",..ns.pos())})
    show heading.where(level:1):set heading(supplement:[])
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(sticky:true,above:lead+12pt,below:lead)
    show heading.where(level:1):set text(size:16pt,weight:"bold")
    show heading.where(level:1):it=>{
      if it.numbering!=none{
        next()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        block(width:100%,sticky:true,above:0pt,below:lead,it)
      }else{it}
    }
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold")
    show heading.where(level:4):set text(size:12pt,weight:"bold",style:"italic")
    show figure.where(kind:image):set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))])
    set figure(gap:6pt)
    show figure.caption:set text(size:12pt)
    show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      next()
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:3pt,entry-spacing:3pt,hanging-indent:.5in)
    }
    context for (k,label) in ((image,"List of Figures"),(table,"List of Tables")){
      if query(figure.where(kind:k,outlined:true)).any(f=>f.caption!=none){
        front(label,{
          set par(leading:3pt,spacing:3pt,justify:false)
          outline(title:none,target:figure.where(kind:k,outlined:true),indent:0pt)
        })
      }
    }
    if has(s("appendix")) or has(s("ethics")){
      next()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      if has(s("appendix")){s("appendix")}
      if has(s("ethics")){next();heading([Ethics approval]);s("ethics")}
    }
  }
}
