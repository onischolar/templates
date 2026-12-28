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
  let advisor-en=if named{g("advisor_en")}else{""}
  let phd=g("degree_type",d:"masters")=="doctorate"
  let degree=if phd{"박사"}else{"석사"}
  let science=g("heading_scheme",d:"humanities")=="science"
  let print=g("print_cover",d:"no")=="yes"
  let school=[단국대학교 대학원]
  let size=11pt
  let pitch=float(g("line_spacing",d:"1.6"))*size
  let lead=pitch - size
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:30mm,numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"ko",region:"KR",size:size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:(amount:1em,all:true))
  let c(x,z:15pt,a:center,w:"regular")=block(width:100%,{
    set text(size:z,weight:w)
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:3pt)
    align(a,x)
  })
  let title()={
    c(meta.title,z:20pt,w:"bold")
    if g("subtitle")!=""{v(3pt);c([– #g("subtitle") –],z:15pt)}
    if g("title_en")!=""{v(6mm);c(g("title_en"),z:13pt)}
    if g("subtitle_en")!=""{v(3pt);c(g("subtitle_en"),z:12pt)}
  }
  let dept()={
    if g("department")!=""{c(g("department"),z:14pt)}
    if g("major")!=""{v(4mm);c(g("major"),z:14pt)}
  }
  let cover()={
    c([#degree#("학위논문")],z:13pt,a:right)
    v(12mm)
    title()
    v(1fr)
    if names.len()>0 or advisor!=""{
      align(center,block(width:78%,{
        set text(size:13pt)
        set par(first-line-indent:0pt,justify:false,leading:4pt)
        grid(columns:(auto,auto,1fr),column-gutter:2mm,row-gutter:5mm,align:left+top,
          ..(if names.len()>0{([제출자],[:],author)}else{()}),
          ..(if advisor!=""{([지도교수],[:],advisor)}else{()})
        )
      }))
    }
    v(1fr)
    c(g("conferral_date"),z:15pt)
    v(10mm)
    dept()
    v(6mm)
    c(school,z:15pt)
  }
  cover()
  if print{
    pagebreak()
    box(height:1pt)
    pagebreak()
  }else{next()}
  cover()
  next()
  v(8mm)
  title()
  v(1fr)
  c([이 논문을 #degree#("학위논문으로 제출함")],z:15pt)
  v(8mm)
  c(g("submission_date"))
  v(1fr)
  c(school)
  v(5mm)
  dept()
  if names.len()>0{v(7mm);c(author)}
  next()
  v(24mm)
  c([#if names.len()>0{[#author#("의 ")]}#degree#("학위 논문을")],z:20pt)
  c([합격으로 판정함],z:20pt)
  v(15mm)
  if g("approval_date")!=""{c([심사일 : #g("approval_date")],z:14pt)}
  v(1fr)
  align(center,block(width:72%,{
    set text(size:14pt)
    set par(first-line-indent:0pt,justify:false,leading:3pt)
    grid(columns:(auto,1fr,auto),column-gutter:5mm,row-gutter:11mm,align:left+bottom,
      ..range(if phd{5}else{3}).map(i=>(
        if i==0{[심사 위원장]}else{[심사 위원]},
        line(length:100%,stroke:.5pt),
        [인]
      )).flatten()
    )
  }))
  v(1fr)
  c(school,z:20pt)
  next()
  set page(numbering:"i",footer-descent:50%,footer:context align(center,text(size:10pt,counter(page).display("i"))))
  counter(page).update(1)
  set heading(numbering:(..n)=>{
    let a=n.pos()
    if a.len()==1{numbering("I.",a.first())}
    else if science{a.map(str).join(".")}
    else if a.len()==2{numbering("1.",a.last())}
    else{a.slice(1).map(str).join(".")}
  })
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):it=>align(center,it)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:14pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:14pt)
  let chapter-num=n=>[#counter(heading).get().first()-#n]
  show figure.where(kind:table):set figure(supplement:if science{[Table]}else{[표]},numbering:if science{chapter-num}else{"1"})
  show figure.where(kind:image):set figure(supplement:if science{[Figure]}else{[그림]},numbering:if science{chapter-num}else{"1"})
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:11pt,weight:"bold")
  show figure.caption.where(position:top):it=>block(width:100%,sticky:true,align(left,it))
  set figure(gap:6pt)
  set math.equation(numbering:n=>[식 (#n)],supplement:none)
  set table(align:left+top)
  set footnote(numbering:"1)")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
  show link:set text(fill:black)
  let part(t,x)={
    next()
    heading(numbering:none,t)
    x
  }
  context if query(heading.where(outlined:true)).len()>0{
    heading(numbering:none,outlined:false,[차례])
    outline(title:none,indent:1em)
  }
  let list-page(t,k)=context{
    let target=figure.where(kind:k)
    if query(target).any(f=>f.outlined){part(t,outline(title:none,target:target))}
  }
  list-page(if science{[List of Tables]}else{[표 차례]},table)
  list-page(if science{[List of Figures]}else{[그림 차례]},image)
  if "abstract" in slots{
    part([국문 초록],{
      set text(size:12pt)
      set par(leading:7.2pt,spacing:7.2pt)
      c(meta.title,z:20pt,w:"bold")
      v(2*pitch)
      align(right,{
        set text(size:14pt)
        set par(first-line-indent:0pt,justify:false)
        school
        linebreak()
        if g("department")!=""{g("department");linebreak()}
        if g("major")!=""{g("major");linebreak()}
        if names.len()>0{author;linebreak()}
        if advisor!=""{[지도교수 : #advisor]}
      })
      v(2*pitch)
      s("abstract")
      if meta.keywords.len()>0{v(pitch);[주제어: #meta.keywords]}
    })
  }
  if named and "acknowledgements" in slots{part([감사의 글],s("acknowledgements"))}
  next()
  set page(numbering:"1",footer:context align(center,text(size:10pt,counter(page).display("1"))))
  counter(page).update(1)
  {
    show heading.where(level:1):it=>{
      next()
      if science{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
      }
      align(center,it)
    }
    slots.body
  }
  if slots.bibliography not in (none,[],[ ]){part([참고문헌],render-bib(slots.bibliography,hanging-indent:2em))}
  if "appendix" in slots{
    part([부록],{
      counter(heading).update(0)
      set heading(numbering:"A.1", supplement: [부록])
      if science{
        show heading.where(level:1):it=>{
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          align(center,it)
        }
        let app=n=>[#numbering("A",counter(heading).get().first())-#n]
        show figure.where(kind:table):set figure(numbering:app)
        show figure.where(kind:image):set figure(numbering:app)
        s("appendix")
      }else{s("appendix")}
    })
  }
  if "index" in slots{part([색인],s("index"))}
  if "abstract-en" in slots{
    part([Abstract],{
      set text(size:12pt,lang:"en",region:"US")
      set par(leading:6pt,spacing:6pt)
      c(g("title_en",d:meta.title),z:20pt,w:"bold")
      if g("subtitle_en")!=""{c(g("subtitle_en"),z:15pt)}
      v(2*pitch)
      align(right,{
        set text(size:14pt)
        set par(first-line-indent:0pt,justify:false)
        if names.len()>0{en-author;linebreak()}
        if g("major_en")!=""{g("major_en");linebreak()}
        if g("department_en")!=""{g("department_en");linebreak()}
        [Graduate School#linebreak()Dankook University]
        if advisor-en!=""{linebreak();[Advisor: #advisor-en]}
      })
      v(2*pitch)
      s("abstract-en")
      if g("keywords_en")!=""{v(pitch);[Keywords: #g("keywords_en")]}
    })
  }
  if print{
    set page(numbering:none,footer:none)
    box(height:1pt)
    pagebreak()
    box(height:1pt)
  }
}
