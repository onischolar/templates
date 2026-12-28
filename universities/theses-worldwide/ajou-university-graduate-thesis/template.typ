#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none or x==""{d}else{x}
  }
  let s(k)=slots.at(k,default:[])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(" · ")
  let advisor=if named{g("advisor")}else{""}
  let members=if named{g("committee").split("\n").map(str.trim).filter(x=>x!="")}else{()}
  let phd=g("degree_type",d:"masters")=="doctorate"
  let degree=if phd{"박사"}else{"석사"}
  let school=[아주대학교 대학원]
  let roman=g("heading_scheme",d:"korean")=="roman"
  let size=11pt
  let pitch=float(g("line_spacing",d:"2.0"))*size
  let lead=pitch - size
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set page(width:182mm,height:257mm,margin:(top:30mm,bottom:30mm,x:20mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"ko",region:"KR",size:size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1em,all:true),justify:true)
  let c(x,z:16pt)=block(width:100%,{
    set text(size:z)
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    align(center,x)
  })
  let school-author()={
    c(school)
    if g("department")!=""{v(10mm);c(g("department"))}
    if names.len()>0{v(10mm);c(author)}
  }
  c([#g("degree_field")#degree#("학위 논문")])
  v(30mm)
  c(meta.title,z:22pt)
  v(1fr)
  school-author()
  next()
  v(10mm)
  c(meta.title,z:22pt)
  v(1fr)
  if advisor!=""{c([지도교수 #advisor])}
  v(9mm)
  c([이 논문을 #g("degree_field") #degree#("학위 논문으로 제출함.")],z:14pt)
  v(9mm)
  c(g("conferral_date"),z:14pt)
  v(1fr)
  school-author()
  next()
  v(30mm)
  c([#if names.len()>0{[#author#("의 ")]}#g("degree_field") #degree#("학위 논문을 인준함.")],z:14pt)
  v(1fr)
  align(center,block(width:75%,{
    set par(first-line-indent:0pt,justify:false)
    set text(size:14pt)
    for i in range(if phd{5}else{3}){
      grid(columns:(auto,1fr,auto),column-gutter:5mm,align:left+bottom,
        if i==0{[심사위원장]}else{[심사위원]},
        members.at(i,default:""),
        [인]
      )
      line(length:100%,stroke:.5pt)
      v(6mm)
    }
  }))
  v(1fr)
  c(school)
  v(10mm)
  c(g("conferral_date"))
  next()
  set page(margin:(top:25mm,bottom:25mm,x:20mm))
  set heading(numbering:(..n)=>{
    let a=n.pos()
    let x=a.last()
    if a.len()==1{if roman{numbering("I",x)}else{[제#(x)장]}}
    else if a.len()==2{if roman{numbering("A.",x)}else{[제#(x)절]}}
    else if a.len()==3{numbering("1.",x)}
    else if a.len()==4{if roman{numbering("(A)",x)}else{[#{("가","나","다","라","마","바","사","아","자","차","카","타","파","하").at(calc.rem(x - 1,14))}.]}}
    else{numbering("(1)",x)}
  })
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):it=>align(center,it)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:11pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt,weight:"regular")
  show figure.where(kind:table):set figure(supplement:[표],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[그림],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  set figure(gap:6pt)
  set table(align:left+top)
  set math.equation(supplement:[식],numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
  show link:set text(fill:black)
  let part(t,x)={
    next()
    heading(numbering:none,t)
    x
  }
  if named and "acknowledgements" in slots{
    heading(numbering:none,outlined:false,[감사의 글])
    s("acknowledgements")
    next()
  }
  set page(numbering:"i",footer:context align(center,text(size:10pt,counter(page).display("i"))))
  counter(page).update(1)
  if "abstract" in slots{
    heading(numbering:none,outlined:false,[논문요약])
    s("abstract")
    if meta.keywords.len()>0{v(lead);[주제어: #meta.keywords]}
    next()
  }
  context if query(heading.where(outlined:true)).len()>0{
    heading(numbering:none,outlined:false,[차례])
    outline(title:none,indent:1em,depth:3)
  }
  let list-page(t,k)=context{
    let target=figure.where(kind:k)
    if query(target).any(f=>f.outlined){
      next()
      heading(numbering:none,outlined:false,t)
      outline(title:none,target:target)
    }
  }
  list-page([그림차례],image)
  list-page([표차례],table)
  if "symbols" in slots{part([사용기호],s("symbols"))}
  next()
  set page(numbering:"1",footer:context align(center,text(size:10pt,counter(page).display("1"))))
  counter(page).update(1)
  slots.body
  if slots.bibliography not in (none,[],[ ]){part([참고문헌],render-bib(slots.bibliography,hanging-indent:2em))}
  if "appendix" in slots{
    part([부록],{
      set heading(numbering:"A.1", supplement: [부록])
      counter(heading).update(0)
      s("appendix")
    })
  }
  if "abstract-en" in slots{
    part([Abstract],{
      set text(lang:"en",region:"US")
      c(g("title_en",d:meta.title),z:14pt)
      v(lead)
      s("abstract-en")
      if g("keywords_en")!=""{v(lead);[Keywords: #g("keywords_en")]}
    })
  }
}
