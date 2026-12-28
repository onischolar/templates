#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none or x==""{d}else{x}
  }
  let s(k)=slots.at(k,default:[])
  let named=not meta.is_blind
  let phd=g("degree_type",d:"masters")=="doctorate"
  let degree=if phd{"박사"}else{"석사"}
  let name-list=if named{meta.authors.map(a=>a.name)}else{()}
  let author=if name-list.len()>0{name-list.join(" · ")}else{""}
  let en-list=if named{meta.authors.map(a=>{
    let n=a.at("name_en",default:"")
    if n==none or n==""{a.name}else{n}
  })}else{()}
  let author-en=if en-list.len()>0{en-list.join(" · ")}else{""}
  let school=[영남대학교 대학원]
  let advisor=if named{g("advisor")}else{""}
  let names=if named{g("committee").split("\n").map(str.trim).filter(x=>x!="")}else{()}
  let lead=7.5pt
  let next()=pagebreak(weak:true)
  let c(x,z:12pt,l:4pt)=block(width:100%,{
    set text(size:z)
    set par(leading:l,spacing:l,first-line-indent:0pt,justify:false)
    align(center,x)
  })
  set document(title:meta.title,author:name-list)
  set page(width:190mm,height:260mm,margin:(top:30mm,bottom:25mm,x:23mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"ko",region:"KR",size:11pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1em,all:true),justify:true)
  // Cover, front flyleaf and inner title.
  c([#degree 학위논문])
  v(30mm)
  c(meta.title,z:21pt)
  v(1fr)
  c(school,z:14pt)
  if g("department")!=""{v(8mm);c(g("department"))}
  if g("major")!=""{v(4mm);c(g("major"))}
  v(1fr)
  if author!=""{c(author,z:14pt);v(16mm)}
  if advisor!=""{c([지도교수 #text(size:14pt,advisor)]);v(16mm)}
  c(g("submission_date"))
  next()
  box(width:0pt,height:0pt)
  pagebreak(weak:false)
  c([#degree 학위논문])
  v(30mm)
  c(meta.title,z:21pt)
  v(1fr)
  if advisor!=""{c([지도교수 #text(size:14pt,advisor)]);v(20mm)}
  c([이 논문을 #degree 학위 논문으로 제출함],z:14pt)
  v(18mm)
  c(g("submission_date"))
  v(16mm)
  c(school,z:14pt)
  v(9mm)
  c([#g("department") #g("major")])
  v(11mm)
  if author!=""{c(author,z:14pt)}
  next()
  v(25mm)
  c([#if author!=""{[#(author + "의") ]}#degree 학위논문을 인준함],z:21pt)
  v(22mm)
  align(center,block(width:90%,{
    set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
    set text(size:14pt)
    let n=if phd{5}else{3}
    for i in range(n){
      grid(columns:(24mm,1fr,9mm),column-gutter:3mm,align:left+horizon,
        [심사위원],
        box(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),if i < names.len(){names.at(i)}else{[]}),
        [印],
      )
      if i < n - 1{v(12mm)}
    }
  }))
  v(1fr)
  c(g("approval_date",d:g("submission_date")),z:14pt)
  v(15mm)
  c(school,z:21pt)
  next()
  // The university leaves chapter and bibliography style to the discipline.
  set heading(numbering:"1.1")
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:2):set text(size:12pt)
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
  let part(t,x,listed:true)={
    next()
    align(center,heading(numbering:none,outlined:listed,t))
    x
  }
  if named and "acknowledgements" in slots{
    v(5mm)
    c([감사의 글],z:14pt)
    v(12mm)
    {
      set text(size:10pt)
      set par(leading:18.35pt,spacing:18.35pt)
      s("acknowledgements")
    }
    v(1fr)
    align(right,block({
      g("acknowledgement_date",d:g("submission_date"))
      if author!=""{v(7mm);author}
    }))
    next()
  }
  set page(margin:(top:25mm,bottom:22mm,x:24mm),numbering:"i",footer:context align(center,counter(page).display("i")))
  counter(page).update(1)
  context if query(heading.where(outlined:true)).len()>0{
    c([목차],z:14pt)
    outline(title:none,indent:1em)
    if query(figure.where(kind:table)).len()>0{
      next()
      c([표 목차],z:14pt)
      outline(title:none,target:figure.where(kind:table))
    }
    if query(figure.where(kind:image)).len()>0{
      next()
      c([그림 목차],z:14pt)
      outline(title:none,target:figure.where(kind:image))
    }
  }
  next()
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(page).update(1)
  slots.body
  if slots.bibliography not in (none,[],[ ]){part([참고 문헌],render-bib(slots.bibliography,hanging-indent:2em))}
  if "appendix" in slots{
    part([부록],{
      set heading(numbering:"A.1", supplement: [부록])
      counter(heading).update(0)
      s("appendix")
    })
  }
  if "abstract" in slots{
    next()
    set text(lang:"en",region:"US",size:10pt)
    set par(leading:10pt,spacing:10pt,first-line-indent:(amount:1em,all:true),justify:true)
    c(if phd{[Ph.D. Thesis]}else{[Master’s Thesis]},z:10pt)
    v(13mm)
    c(g("title_en",d:meta.title),z:14pt,l:14pt)
    v(13mm)
    if author-en!=""{c(author-en,z:10pt);v(8mm)}
    if g("department_en")!=""{c(g("department_en"),z:10pt)}
    if g("major_en")!="" and g("major_en")!=g("department_en"){c(g("major_en"),z:10pt)}
    c([Graduate School],z:10pt)
    c([Yeungnam University],z:10pt)
    if named and g("advisor_en")!=""{c([(Supervised by Professor #g("advisor_en"))],z:10pt)}
    v(9mm)
    show heading:set text(size:10pt,weight:"regular")
    show heading:set block(above:10pt,below:10pt,sticky:true)
    align(center,heading(numbering:none,outlined:true,[Abstract]))
    s("abstract")
  }
}
