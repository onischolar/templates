#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = {
    let val = meta.at(k, default: d)
    if val == "" or val == none { d } else { val }
  }
  let s(k) = slots.at(k, default: [])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let author = names.join(" · ")
  let en-author = if named { meta.authors.map(a => a.at("name_en", default: a.name)).join(" · ") } else { "" }
  let doctoral = g("degree_type", d: "masters") == "doctorate"
  let degree = if doctoral { "박사" } else { "석사" }
  let advisor = if named { g("advisor") } else { "" }
  let member-names = if named { g("committee").split("\n").map(str.trim).filter(x => x != "") } else { () }
  let member-count = calc.max(if doctoral { 5 } else { 3 }, member-names.len())
  let fs = float(g("body_size", d: "11")) * 1pt
  let lead = fs * (float(g("line_spacing", d: "1.8")) - 1)
  let english = g("caption_language", d: "korean") == "english"
  let next() = pagebreak(weak: true)
  let school = [중앙대학교 대학원]
  let field = [#g("department") #g("major")]
  set document(title: meta.title, author: names)
  set page(width:19cm, height:26cm, margin:(x:3cm,y:3cm), numbering:none, header:none, footer:none)
  set text(font:latin-serif,lang:"ko",region:"KR",size:fs,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading: lead,spacing:lead,first-line-indent:(amount:2em,all:true),justify:true)
  let c(x,z:14pt,bold:false) = {
    set text(size:z,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    align(center,x)
  }
  let title-block() = {
    c(meta.title,z:21pt,bold:true)
    if g("subtitle") != "" { v(4pt); c([– #g("subtitle") –],z:14pt) }
  }
  let bottom() = {
    c(school,z:18pt)
    if g("department") != "" or g("major") != "" { v(3pt); c(field) }
    if named and names.len()>0 { v(7pt); c(author) }
    v(6pt)
    c(g("conferral_date"))
  }
  let cover() = {
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    set text(size:14pt)
    align(left,{
      if g("cohort") != "" { [제 #g("cohort") 회 ] }
      [#degree#("학위 논문")]
      if advisor != "" { linebreak(); [지도교수 #advisor] }
    })
    v(1fr)
    title-block()
    v(2fr)
    bottom()
  }
  if g("print_cover",d:"no") == "yes" { cover(); next() }
  cover()
  next()
  v(3cm)
  title-block()
  v(1fr)
  c([이 논문을 #degree#("학위논문으로 제출함")],z:15pt)
  v(15mm)
  c(g("submission_date",d:g("conferral_date")))
  v(20mm)
  c(school,z:18pt)
  if g("department") != "" or g("major") != "" { c(field) }
  if named and names.len()>0 { v(6pt); c(author,z:18pt) }
  next()
  if named and "approval" in slots { s("approval") } else {
    v(1cm)
    c([#if named and names.len()>0 {[#author#("의 ")]}#degree#("학위논문으로 인정함")],z:21pt,bold:true)
    v(1fr)
    align(center,block(width:100%,{
      set text(size:14pt)
      set par(first-line-indent:0pt,leading:4pt)
      grid(columns:(auto,1fr,auto),column-gutter:6mm,row-gutter:10mm,align:left+top,
        ..range(member-count).map(i => (
          if i == 0 {[심사위원장]}else{[심사위원]},
          block(width:100%,{
            member-names.at(i,default:"")
            line(length:100%,stroke:.5pt)
          }),
          [(인)]
        )).flatten()
      )
    }))
    v(1fr)
    c(school,z:18pt)
    v(6pt)
    c(g("approval_date",d:g("conferral_date")))
  }
  next()
  set page(margin:(x:2.5cm,y:2cm),numbering:"i",footer-descent:50%,
    footer:context align(center,text(size:10pt,counter(page).display("i"))))
  counter(page).update(1)
  set heading(numbering:(..n)=>{
    let a=n.pos()
    if a.len()==1 {[제#a.first()장]}
    else {a.map(str).join(".")}
  })
  show heading:set text(weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set text(size:18pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:fs)
  show heading.where(level:1):it=>align(center,it)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:if english{[Fig.]}else{[그림]},numbering:"1")
  show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[표]},numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,justify:false)
  set table(align:left+top)
  set math.equation(supplement:[식],numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  show link:set text(fill:black)
  let part(t,x,new:true)={
    if new {next()}
    align(center,heading(numbering:none,t))
    x
  }
  context if query(heading.where(outlined:true)).len()>0 {
    align(center,heading(numbering:none,outlined:false,[목 차]))
    outline(title:none,indent:1em)
  }
  let list-page(t,k)=context {
    let target=figure.where(kind:k)
    if query(target).any(f=>f.outlined){part(t,outline(title:none,target:target))}
  }
  list-page([표 목차],table)
  list-page([그림 목차],image)
  next()
  set page(numbering:"1",footer:context align(center,text(size:10pt,counter(page).display("1"))))
  counter(page).update(1)
  {
    show heading.where(level:1):it=>{next();align(center,it)}
    slots.body
  }
  if slots.bibliography not in (none,[],[ ]) {
    part([참고문헌],render-bib(slots.bibliography,hanging-indent:18pt))
  }
  if "appendix" in slots {
    part([부록],{
      counter(heading).update(0)
      set heading(numbering:(..n)=>{let a=n.pos();if a.len()==1{[부록 #a.first()]}else{a.map(str).join(".")}})
      s("appendix")
    })
  }
  if "index" in slots {part([색인],s("index"))}
  if "abstract" in slots {
    part([국 문 초 록],{
      c(meta.title,z:14pt,bold:true)
      v(2*lead)
      align(right,{
        set par(first-line-indent:0pt,justify:false)
        if named and names.len()>0 {author;linebreak()}
        if g("department") != "" or g("major") != "" {field;linebreak()}
        school
      })
      v(lead)
      s("abstract")
      if meta.keywords.len()>0 {v(1fr);line(length:100%,stroke:.4pt);v(3pt);[핵심어: #meta.keywords]}
    })
  }
  if "abstract-en" in slots {
    next()
    {
      set text(lang:"en",region:"US")
      align(center,heading(numbering:none,[ABSTRACT]))
      c(g("title_en",d:meta.title),z:14pt,bold:true)
      v(2*lead)
      align(right,{
        set par(first-line-indent:0pt,justify:false)
        if named and en-author != "" {en-author;linebreak()}
        if g("department_en") != "" or g("major_en") != "" { [#g("department_en") #g("major_en")];linebreak() }
        [The Graduate School#linebreak()Chung-Ang University]
      })
      v(lead)
      s("abstract-en")
      if g("keywords_en") != "" {v(1fr);line(length:100%,stroke:.4pt);v(3pt);[Keywords: #g("keywords_en")]}
    }
  }
  if named and "acknowledgements" in slots {
    next()
    set page(numbering:none,footer:none)
    heading(numbering:none,outlined:false,[감사의 글])
    s("acknowledgements")
  }
}
