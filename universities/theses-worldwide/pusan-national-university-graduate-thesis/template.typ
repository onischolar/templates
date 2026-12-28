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
  let en-author=if named{meta.authors.map(a=>a.at("name_en",default:a.name)).join(" · ")}else{""}
  let advisor=if named{g("advisor")}else{""}
  let members=if named{g("committee").split("\n").map(str.trim).filter(x=>x!="")}else{()}
  let phd=g("degree_type",d:"masters")=="doctorate"
  let degree=if phd{"박사"}else{"석사"}
  let school=[부산대학교 대학원]
  let size=11pt
  let pitch=float(g("line_spacing",d:"2.0"))*size
  let lead=pitch - size
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:45mm,bottom:40mm,x:25mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"ko",region:"KR",size:size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1em,all:true),justify:true)
  let c(x,z:16pt,w:"regular")=block(width:100%,{
    set text(size:z,weight:w)
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    align(center,x)
  })
  c(if phd{[박 사 학 위 논 문]}else{[석 사 학 위 논 문]})
  v(20mm)
  c(meta.title,z:22pt)
  v(1fr)
  if named and names.len()>0{c(author);v(20mm)}
  c(school)
  if g("department")!=""{v(5mm);c(g("department"))}
  v(20mm)
  c(g("conferral_date"))
  pagebreak()
  // The official September 2026 regulation retains an unprinted leaf after the cover.
  box(height:1pt)
  pagebreak()
  set page(margin:(top:40mm,bottom:40mm,x:25mm))
  c(meta.title,z:22pt)
  v(15mm)
  c([이 논문을 #g("degree_field")#degree 학위논문으로 제출함])
  if named and names.len()>0{v(10mm);c(author,z:14pt)}
  v(10mm)
  c(school,z:14pt)
  if g("department")!=""{v(5mm);c(g("department"),z:14pt)}
  if advisor!=""{v(10mm);c([지 도 교 수 #advisor],z:14pt)}
  v(1fr)
  c([#if names.len()>0{[#author#("의 ")]}#g("degree_field")#degree 학위논문을 인준함])
  v(10mm)
  c(g("approval_date"),z:14pt)
  v(10mm)
  align(center,block(width:65%,{
    set par(first-line-indent:0pt,justify:false)
    set text(size:14pt)
    for i in range(if phd{5}else{3}){
      grid(columns:(auto,1fr,auto),column-gutter:9mm,align:left+bottom,
        if i==0{[위원장]}else{[위 원]},
        members.at(i,default:""),
        [인]
      )
      if i < (if phd{4}else{2}){v(3.5mm)}
    }
  }))
  next()
  set page(margin:(top:35mm,bottom:25mm,x:25mm),numbering:"i",footer:context align(center,text(size:10pt,counter(page).display("i"))))
  counter(page).update(1)
  set heading(numbering:(..n)=>{
    let a=n.pos()
    let x=a.last()
    if a.len()==1{str(x)}
    else if a.len()==2{numbering("1.",x)}
    else if a.len()==3{[#{("가","나","다","라","마","바","사","아","자","차","카","타","파","하").at(calc.rem(x - 1,14))}.]}
    else{numbering("1)",x)}
  })
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt)
  show figure.where(kind:image):set figure(supplement:[그림],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[표],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[ ])
  show figure.caption:set text(size:10pt)
  set figure(gap:6pt)
  set table(align:left+top)
  set math.equation(supplement:[식],numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
  show link:set text(fill:black)
  let part(t,x)={
    next()
    align(center,heading(numbering:none,t))
    x
  }
  context if query(heading.where(outlined:true)).len()>0{
    c([차 례],z:15pt)
    outline(title:none,indent:1em)
  }
  let list-page(t,k)=context{
    let target=figure.where(kind:k)
    if query(target).any(f=>f.outlined){part(t,outline(title:none,target:target))}
  }
  list-page([표 차례],table)
  list-page([그림 차례],image)
  if "abstract" in slots{
    next()
    c(meta.title,z:14pt)
    if names.len()>0{v(15mm);c(author,z:12pt)}
    v(10mm)
    c([#school #g("department")],z:11pt)
    v(15mm)
    {
      show heading: set text(size:12pt,weight:"regular")
      align(center,heading(numbering:none,[요약]))
    }
    v(10mm)
    s("abstract")
    if meta.keywords.len()>0{v(lead);[주제어: #meta.keywords]}
  }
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
    next()
    {
      set text(lang:"en",region:"US")
      c(g("title_en",d:meta.title),z:14pt)
      if names.len()>0{v(15mm);c(en-author,z:12pt)}
      v(10mm)
      if g("department_en")!=""{
        let dept=g("department_en")
        c(if dept.starts-with("Department of") or dept.starts-with("Dept. of"){dept}else{[Department of #dept]},z:11pt)
      }
      c([The Graduate School],z:11pt)
      c([Pusan National University],z:11pt)
      v(15mm)
      {
        show heading: set text(size:12pt,weight:"regular")
        align(center,heading(numbering:none,[Abstract]))
      }
      v(10mm)
      s("abstract-en")
      if g("keywords_en")!=""{v(lead);[Keywords: #g("keywords_en")]}
    }
  }
  if named and "acknowledgements" in slots{part([감사의 글],s("acknowledgements"))}
}
