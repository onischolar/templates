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
  let phd=g("degree_type",d:"masters")=="doctorate"
  let degree=if phd{"박사"}else{"석사"}
  let degree-full=[#g("degree_field")#degree]
  let school=[경북대학교 대학원]
  let size=11pt
  let pitch=float(g("line_spacing",d:"2.0"))*size
  let lead=pitch - size
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set page(width:190mm,height:260mm,margin:(top:30mm,bottom:15mm,x:20mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"ko",region:"KR",size:size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1em,all:true),justify:true)
  let c(x,z:12pt,w:"bold",font:latin-sans)=block(width:100%,{
    set text(font:font,size:z,weight:w)
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    align(center,x)
  })
  c([경북대학교 #degree-full#("학위논문")])
  v(25mm)
  c(meta.title,z:21pt)
  v(30mm)
  if g("department")!=""{c([대학원 #g("department")])}
  v(20mm)
  if names.len()>0{c(author,z:14pt)}
  v(1fr)
  c(g("submission_date"))
  v(12mm)
  c(school,z:16pt)
  next()
  c(meta.title,z:21pt)
  v(12mm)
  c([이 논문을 #degree-full 학위논문으로 제출함])
  v(12mm)
  if g("department")!=""{c([대학원 #g("department")])}
  v(12mm)
  if names.len()>0{c(author,z:14pt)}
  v(10mm)
  if advisor!=""{c([지도교수 #advisor])}
  v(1fr)
  c([#if names.len()>0{[#author#("의 ")]}#degree-full 학위논문을 인준함])
  v(10mm)
  c(g("submission_date"))
  v(10mm)
  align(right,block(width:42%,{
    set text(font:latin-sans,size:12pt)
    set par(first-line-indent:0pt,justify:false)
    for i in range(if phd{5}else{3}){
      grid(columns:(1fr,42pt),column-gutter:3mm,align:left+bottom,
        line(length:100%,stroke:.5pt),
        if i==0{[위원장]}else{[]}
      )
      v(5mm)
    }
  }))
  v(8mm)
  c([경북대학교 대학원위원회],z:14pt)
  next()
  set page(margin:(top:25mm,bottom:25mm,x:20mm),numbering:"i",footer:context align(center,text(size:10pt,counter(page).display("i"))))
  counter(page).update(1)
  set heading(numbering:"1.1")
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt)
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
    align(center,heading(numbering:none,t))
    x
  }
  context if query(heading.where(outlined:true)).len()>0{
    align(center,heading(numbering:none,outlined:false,[목차]))
    outline(title:none,indent:1em)
  }
  let list-page(t,k)=context{
    let target=figure.where(kind:k)
    if query(target).any(f=>f.outlined){part(t,outline(title:none,target:target))}
  }
  list-page([표 목차],table)
  list-page([그림 목차],image)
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
  if "abstract" in slots{
    part([국문초록],{
      s("abstract")
      if meta.keywords.len()>0{v(lead);[주제어: #meta.keywords]}
    })
  }
  if "abstract-en" in slots{
    next()
    {
      set text(lang:"en",region:"US",size:10pt)
      counter(footnote).update(0)
      show footnote.entry:set text(size:8pt)
      let en-degree=if phd{[Ph.D.]}else if g("degree_en").starts-with("Master"){g("degree_en")}else if g("degree_en")!=""{[Master of #g("degree_en")]}else{[Master's degree]}
      let date-en=g("submission_date_en")
      c([
        #g("title_en",d:meta.title)
        #footnote(numbering:"*",[
          A thesis submitted to the Council of the Graduate School of Kyungpook National University in partial fulfillment of the requirements for the degree of #en-degree#if date-en!=""{[ in #date-en]}.
        ])
      ],z:12pt,font:latin-serif)
      v(15mm)
      if names.len()>0{c(en-author,z:10pt,font:latin-serif)}
      v(15mm)
      {
        set text(style:"italic")
        if g("department_en")!=""{c(g("department_en"),z:8pt,w:"regular",font:latin-serif)}
        c([Graduate School, Kyungpook National University],z:8pt,w:"regular",font:latin-serif)
        c([Daegu, Korea],z:8pt,w:"regular",font:latin-serif)
        if named and g("advisor_en")!=""{c([(Supervised by Professor #g("advisor_en"))],z:8pt,w:"regular",font:latin-serif)}
      }
      v(20mm)
      {
        show heading:set text(size:10pt,weight:"regular")
        heading(numbering:none,[(Abstract)])
      }
      s("abstract-en")
      if g("keywords_en")!=""{v(lead);[Keywords: #g("keywords_en")]}
    }
  }
}
