#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let m(k) = meta.at(k, default:"")
  let s(k) = slots.at(k, default:none)
  let has(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let names = if named {meta.authors.map(a=>a.name).filter(has)}else{()}
  let name-text = if names.len()>0 {names.join(", ")}else{[]}
  let work = ("abstract","body","bibliography","appendix","declaration","acknowledgements").any(k=>has(s(k)))
  let jump() = pagebreak(weak:true)
  show: oni-academic-defaults
  show: oni-figures
  set document(title:if has(meta.title){meta.title}else{"학사학위 졸업논문"},author:names)
  set page(paper:"a4",margin:30mm,numbering:none)
  set text(font:latin-serif,lang:"ko",size:13pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:7.8pt,spacing:7.8pt,justify:false)
  if has(m("academic_year")) {
    [#m("academic_year")학년도 #m("semester")]
    v(20pt)
  }
  [학사학위 졸업논문]
  v(1fr)
  if has(meta.title) {
    align(center,block(width:100%,text(size:18pt,meta.title)))
  }
  v(1fr)
  if named {
    align(center,{
      [경상국립대학교]
      if has(m("department")){par(m("department"))}
      if names.len()>0{v(10pt);block(name-text)}
    })
    if has(m("advisor")) {
      v(34pt)
      align(right,[졸업논문 지도교수: #m("advisor") (인)])
    }
  }
  v(32pt)
  if work {
    jump()
    set page(numbering:"1",footer:context align(center,counter(page).display("1")))
    set text(font:latin-serif,lang:"ko",size:13pt,top-edge:1em,bottom-edge:0pt)
    set par(leading:7.8pt,spacing:7.8pt,first-line-indent:26pt,justify:true)
    show heading:set text(weight:"bold")
    show heading:set par(first-line-indent:0pt)
    show heading:set block(above:16pt,below:7.8pt,sticky:true)
    show heading.where(level:1):set text(size:16pt)
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:3):set text(size:13pt)
    let front(t)=heading(level:1,numbering:none,outlined:false,t)
    if has(s("abstract")){
      front([초록])
      s("abstract")
      jump()
    }
    context if query(heading.where(outlined:true)).len()>0{
      front([목차])
      set par(first-line-indent:0pt,justify:false)
      outline(title:none,indent:1em,depth:3)
      jump()
    }
    set heading(numbering:"1.1",supplement:[절])
    set math.equation(supplement:[식])
    set figure(gap:5pt)
    show figure.where(kind:image):set figure(supplement:[그림])
    show figure.where(kind:table):set figure(supplement:[표])
    show figure.caption:set text(size:11pt)
    show figure.caption:set align(left)
    show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    show figure.caption:set block(width:100%,sticky:true,below:6pt)
    set table(align:left+top,inset:4pt)
    show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      jump()
      heading(level:1,numbering:none,[참고문헌])
      render-bib(s("bibliography"),size:13pt,leading:7.8pt,entry-spacing:7.8pt,hanging-indent:26pt)
    }
    if has(s("appendix")){
      jump()
      counter(heading).update(0)
      set heading(numbering:(..n)=>[부록 #numbering("A.1",..n.pos())],supplement:none)
      s("appendix")
    }
    if named and has(s("declaration")){
      jump()
      align(center,front([연구 윤리 서약서]))
      s("declaration")
      v(24pt)
      if has(m("declaration_date")){align(center,m("declaration_date"))}
      v(20pt)
      let rows=(
        if has(m("degree_name")){([학 위 명:],m("degree_name"))}else{()},
        if has(m("department")){([학　　과:],m("department"))}else{()},
        if has(m("advisor")){([지도교수:],m("advisor"))}else{()},
        if names.len()>0{([성　　명:],[#name-text　(서명)])}else{()}
      ).flatten()
      if rows.len()>0{grid(columns:(95pt,1fr),gutter:8pt,row-gutter:12pt,align:left+top,..rows)}
      if has(m("department_head")){v(24pt);align(right,[#m("department_head") 귀하])}
    }
  }
}
