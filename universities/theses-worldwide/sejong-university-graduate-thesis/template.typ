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
  let phd=g("degree_type",d:"masters")=="doctorate"
  let degree=if phd{"박사"}else{"석사"}
  let school=[세종대학교 대학원]
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=if names.len()>0{names.join(" · ")}else{""}
  let en-names=if named{meta.authors.map(a=>{
    let n=a.at("name_en",default:"")
    if n==none or n==""{a.name}else{n}
  })}else{()}
  let author-en=if en-names.len()>0{en-names.join(" · ")}else{""}
  let advisor=if named{g("advisor")}else{""}
  let members=if named{g("committee").split("\n").map(str.trim).filter(x=>x!="")}else{()}
  let date=g("conferral_date")
  let lead=if g("line_spacing",d:"1.7")=="2.0"{11pt}else{7.7pt}
  let next()=pagebreak(weak:true)
  let c(x,z:16pt)=block(width:100%,{
    set text(size:z)
    set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:false)
    align(center,x)
  })
  let titles()={
    c(meta.title,z:22pt)
    if g("subtitle")!=""{v(5mm);c(g("subtitle"))}
    if g("title_en")!=""{v(8mm);c(g("title_en"))}
    if g("subtitle_en")!=""{v(5mm);c(g("subtitle_en"))}
  }
  let affiliation()={
    c(school)
    if g("department")!=""{v(6mm);c(g("department"))}
    if author!=""{v(6mm);c(author)}
  }
  let cover()={
    c([#degree 학위논문],z:14pt)
    v(22mm)
    titles()
    v(1fr)
    c(date,z:14pt)
    v(10mm)
    affiliation()
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:40mm,bottom:42mm,left:25mm,right:50mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"ko",region:"KR",size:11pt,top-edge:1em,bottom-edge:0pt,fill:black)
  show regex("[\\p{Hangul}][\\p{Hangul}\\p{M}]*"): it => text(font:("신명조",)+latin-serif,it)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:1em,all:true))
  cover()
  next()
  cover()
  next()
  titles()
  if advisor!=""{v(6mm);c([지도교수 #advisor],z:14pt)}
  v(1fr)
  c([이 논문을 #g("degree_field") #degree 학위논문으로 제출함],z:16pt)
  v(16mm)
  c(date,z:14pt)
  v(12mm)
  affiliation()
  next()
  v(10mm)
  c([#if author!=""{[#(author+"의") ]}#degree 학위논문을 인준함])
  v(18mm)
  c(g("approval_date",d:date),z:14pt)
  v(20mm)
  align(center,block(width:90%,{
    set text(size:14pt)
    set par(leading:0pt,spacing:0pt,first-line-indent:0pt,justify:false)
    let n=if phd{5}else{3}
    for i in range(n){
      grid(columns:(30mm,1fr,10mm),column-gutter:3mm,align:left+horizon,
        if i==0{[심사위원장]}else{[심사위원]},
        box(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),if i < members.len(){members.at(i)}else{[]}),
        [(인)],
      )
      if i < n - 1{v(13mm)}
    }
  }))
  next()
  // Word layout follows the published A4 working-paper settings.
  set page(margin:(top:57mm,bottom:42mm,left:25mm,right:50mm),numbering:"i",footer-descent:10.1mm,footer:context align(center,counter(page).display("i")))
  counter(page).update(1)
  set heading(numbering:(..args)=>{
    let a=args.pos()
    if a.len()==1{numbering("I.",a.first())}else{numbering("1.1",..a)}
  })
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt)
  show figure.where(kind:table):set figure(supplement:[표],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[그림],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[식])
  set table(align:left+top)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:0pt,first-line-indent:0pt)
  show link:set text(fill:black)
  if "abstract" in slots{
    {
      show heading:set text(size:14pt,weight:"regular")
      align(center,heading(numbering:none,outlined:true,[국문초록]))
    }
    s("abstract")
    if meta.keywords.len()>0{
      v(1fr)
      [주요어 : #meta.keywords]
    }
    next()
  }
  context if query(heading.where(outlined:true)).len()>0{
    c([목차],z:14pt)
    outline(title:none,indent:1em)
    if query(figure.where(kind:table)).len()>0{
      next()
      c([표목차],z:14pt)
      outline(title:none,target:figure.where(kind:table))
    }
    if query(figure.where(kind:image)).len()>0{
      next()
      c([그림목차],z:14pt)
      outline(title:none,target:figure.where(kind:image))
    }
  }
  next()
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(page).update(1)
  {
    show heading.where(level:1):it=>{
      if it.numbering!=none{pagebreak(weak:true)}
      block(width:100%,above:lead,below:lead,sticky:true,align(center,it))
    }
    slots.body
  }
  let part(t,x)={
    next()
    align(center,heading(numbering:none,t))
    x
  }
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
    set text(lang:"en",region:"US")
    {
      show heading:set text(size:14pt,weight:"regular")
      align(center,heading(numbering:none,[Abstract]))
    }
    c(g("title_en",d:meta.title),z:16pt)
    if g("subtitle_en")!=""{c(g("subtitle_en"),z:16pt)}
    block(width:100%,{
      set text(size:14pt)
      set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
      align(right,{
        if author-en!=""{author-en;linebreak()}
        if g("department_en")!=""{g("department_en");linebreak()}
        [The Graduate School];linebreak()
        [Sejong University]
      })
    })
    v(2*lead)
    s("abstract-en")
    if g("keywords_en")!=""{
      v(1fr)
      [Keywords : #g("keywords_en")]
    }
  }
  if named and "acknowledgements" in slots{part([감사의 글],s("acknowledgements"))}
}
