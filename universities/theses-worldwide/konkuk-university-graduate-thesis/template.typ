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
  let names=if named {meta.authors.map(a=>a.name)}else{()}
  let author=names.join(" · ")
  let en-author=if named{meta.authors.map(a=>a.at("name_en",default:a.name)).join(" · ")}else{""}
  let phd=g("degree_type",d:"masters")=="doctorate"
  let degree=if phd{"박사"}else{"석사"}
  let school=g("school_ko",d:"건국대학교 대학원")
  let school-en=g("school_en",d:"Graduate School of Konkuk University")
  let advisor=if named{g("advisor")}else{""}
  let next()=pagebreak(weak:true)
  let size=11pt
  let pitch=if g("line_spacing",d:"1.8")=="2.0"{22pt}else{19.8pt}
  let lead=pitch - size
  set document(title:meta.title,author:names)
  set page(width:182mm,height:257mm,margin:25mm,header:none,footer:none,numbering:none)
  set text(font:latin-serif,lang:"ko",region:"KR",size:size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1em,all:true),justify:true)
  let form-line(x,z:16pt,a:center)=block(width:100%,{
    set text(size:z)
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    align(a,x)
  })
  let title()={
    form-line(meta.title,z:20pt)
    if g("subtitle")!=""{v(4pt);form-line(g("subtitle"))}
  }
  let school-info()={
    form-line(school,z:18pt)
    if g("department")!=""{v(4mm);form-line(g("department"))}
    if named and names.len()>0{v(4mm);form-line(author,z:18pt)}
  }
  // Electronic inner title page, not an extra hard-cover page.
  form-line([#degree#("학위 청구논문")],z:14pt,a:left)
  if advisor!=""{form-line([지도교수 #advisor],z:14pt,a:left)}
  v(14mm)
  title()
  v(1fr)
  form-line(g("conferral_date"))
  v(15mm)
  school-info()
  v(9mm)
  next()
  title()
  if g("title_en")!=""{v(3mm);form-line(g("title_en"))}
  if g("subtitle_en")!=""{form-line(g("subtitle_en"),z:14pt)}
  v(1fr)
  form-line([이 논문을 #g("degree_field")#degree#("학위 청구논문으로 제출합니다.")])
  v(1fr)
  form-line(g("submission_date"))
  v(12mm)
  school-info()
  next()
  v(4mm)
  form-line([#if named and names.len()>0{[#author#("의 ")]}#g("degree_field")#degree#("학위 청구논문을 인준함")],z:18pt)
  v(1fr)
  align(center,block(width:82%,{
    set text(size:14pt)
    set par(first-line-indent:0pt,justify:false,leading:4pt)
    grid(columns:(auto,1fr),column-gutter:5mm,row-gutter:9mm,align:left+bottom,
      ..range(if phd{5}else{3}).map(i=>(
        if i==0{[심사위원장]}else{[심사위원]},
        grid(columns:(1fr,auto),column-gutter:1mm,align:left+bottom,line(length:100%,stroke:.5pt),[(인)])
      )).flatten()
    )
  }))
  v(1fr)
  form-line(g("approval_date"))
  v(12mm)
  form-line(school,z:18pt)
  v(6mm)
  next()
  set page(numbering:"i",footer-descent:50%,footer:context align(center,text(size:11pt,[– #counter(page).display("i") –])))
  counter(page).update(1)
  set heading(numbering:(..n)=>{
    let a=n.pos()
    if a.len()==1{[제#a.first()장]}
    else if a.len()==2{[제#a.last()절]}
    else if a.len()==3{numbering("1.",a.last())}
    else if a.len()==4{numbering("a.",a.last())}
    else if a.len()==5{numbering("(1)",a.last())}
    else{numbering("(a)",a.last())}
  })
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):it=>if it.supplement==[abstract]{align(left,it)}else{align(center,it)}
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:11pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt)
  let chapter-num=n=>[#counter(heading).get().first()-#n]
  // Cross-chapter numbering is evaluated at the original figure.
  show figure.where(kind:table):set figure(supplement:[표],numbering:chapter-num)
  show figure.where(kind:image):set figure(supplement:[그림],numbering:chapter-num)
  set figure.caption(separator:[. ])
  set figure(gap:6pt)
  set table(align:left+top)
  set math.equation(numbering:chapter-num,supplement:[식])
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
  show link:set text(fill:black)
  let part(t,x)={
    next()
    heading(numbering:none,t)
    x
  }
  context if query(heading.where(outlined:true)).len()>0{
    heading(numbering:none,outlined:false,[목차])
    outline(title:none,indent:1em)
  }
  let list-page(t,k)=context {
    let target=figure.where(kind:k)
    if query(target).any(f=>f.outlined){part(t,outline(title:none,target:target))}
  }
  list-page([표목차],table)
  list-page([그림목차],image)
  let ab-page(en:false)={
    let slot=if en{"abstract-en"}else{"abstract"}
    if slot in slots {
      next()
      heading(numbering:none,supplement:[abstract],text(size:14pt,if en{"ABSTRACT"}else{"국문 초록"}))
      if en{
        set text(lang:"en",region:"US")
        form-line(g("title_en",d:meta.title))
        if g("subtitle_en")!=""{form-line(g("subtitle_en"),z:14pt)}
        v(lead)
        align(right,{
          set par(first-line-indent:0pt,justify:false)
          if named and names.len()>0{en-author;linebreak()}
          if g("department_en")!=""{g("department_en");linebreak()}
          school-en
        })
        v(lead)
        s(slot)
        if g("keywords_en")!=""{
          v(1fr)
          line(length:100%,stroke:.5pt)
          text(size:9pt,[Keywords: #g("keywords_en")])
        }
      }else{
        form-line(meta.title)
        if g("subtitle")!=""{form-line(g("subtitle"),z:14pt)}
        v(lead)
        s(slot)
        if meta.keywords.len()>0{
          v(1fr)
          line(length:100%,stroke:.5pt)
          text(size:9pt,[주제어: #meta.keywords])
        }
      }
    }
  }
  let science=g("discipline",d:"humanities")=="science"
  ab-page(en:science)
  next()
  set page(numbering:"1",footer:context align(center,text(size:11pt,[– #counter(page).display("1") –])))
  counter(page).update(1)
  {
    show heading.where(level:1):it=>{
      next()
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      align(center,it)
    }
    slots.body
    if named and g("government_funding")!=""{par(g("government_funding"))}
  }
  if slots.bibliography not in (none,[],[ ]) {part([참고문헌],render-bib(slots.bibliography,hanging-indent:2em))}
  if "appendix" in slots{
    part([부록],{
      set heading(numbering:"1.")
      counter(heading).update(0)
      show heading.where(level:1):it=>{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        align(left,it)
      }
      let app-num=n=>[부록 #counter(heading).get().first()-#n]
      show figure.where(kind:table):set figure(numbering:app-num)
      show figure.where(kind:image):set figure(numbering:app-num)
      set math.equation(numbering:app-num)
      s("appendix")
    })
  }
  ab-page(en:not science)
}
