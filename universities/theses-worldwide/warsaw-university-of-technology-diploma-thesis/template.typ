#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let p(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let author=if not meta.is_blind and meta.authors.len()>0 {meta.authors.map(a=>a.name).join(", ")} else {""}
  let degree=p("degree",d:"magisterska")
  let san=("Arial",)+latin-sans
  let slab=("Adagio Slab",)+latin-serif
  let linebox(body,size:12pt,font:san,weight:"regular") = block(width:100%,{
    set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
    align(center,text(font:font,size:size,weight:weight,body))
  })
  set text(lang:"pl",font:san,size:11pt,top-edge:1em,bottom-edge:0pt)
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set par(leading:3.55pt,spacing:7.55pt,justify:true,first-line-indent:0pt)
  set page(paper:"a4",binding:left,margin:(inside:30mm,outside:20mm,top:25mm,bottom:25mm),numbering:none)
  {
    set par(justify:false,first-line-indent:0pt)
    v(9mm)
    if has(s("logo")) {
      grid(columns:(1fr,25mm),column-gutter:4mm,align:(center,center),{
        linebox("Politechnika Warszawska",font:slab,size:24pt)
        if has(p("faculty")){linebox(upper(p("faculty")),font:slab,size:12pt)}
      },{
        show image:set image(alt:"Godło Politechniki Warszawskiej")
        show figure.where(kind:image):it=>{let q=oni-parts(it);if q==none{it}else{q.body}}
        show figure.where(kind:image):set figure(numbering:none,outlined:false)
        s("logo")
      })
    }else{
      linebox("Politechnika Warszawska",font:slab,size:24pt)
      if has(p("faculty")){linebox(upper(p("faculty")),font:slab,size:12pt)}
    }
    v(18mm)
    if has(p("unit")){linebox(p("unit"))}
    v(8mm)
    linebox([Praca dyplomowa #linebreak()#degree],size:43pt,font:slab,weight:"light")
    v(7mm)
    if has(p("program")){linebox([na kierunku #p("program")])}
    if has(p("specialization")){linebox([w specjalności #p("specialization")])}
    v(12mm)
    linebox(meta.title,size:14pt)
    v(8mm)
    if has(p("thesis_id")) and not meta.is_blind{linebox([numer pracy według wydziałowej ewidencji prac #p("thesis_id")])}
    if has(author){linebox(author,size:21pt)}
    if has(p("student_id")) and not meta.is_blind{linebox([numer albumu #p("student_id")])}
    v(6mm)
    if not meta.is_blind and has(p("supervisor")){linebox([promotor #linebreak()#p("supervisor")])}
    if not meta.is_blind and has(p("consultant")){v(4mm);linebox([konsultacje #linebreak()#p("consultant")])}
    v(1fr)
    linebox(upper([#p("place",d:"Warszawa") #p("year")]))
    v(6mm)
  }
  if ("abstract","abstract-en","introduction","body","conclusion","bibliography","abbreviations","appendix").any(k=>has(s(k))){pagebreak(weak:true)}
  set page(footer:context align(if calc.odd(counter(page).get().first()){right}else{left},counter(page).display("1")))
  set heading(numbering:"1.1")
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1" {
      link(it.target,[Załącznik #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  show heading:set text(font:san,size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:3.55pt)
  show heading:set block(sticky:true,above:12pt,below:7pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:13pt)
  show heading.where(level:4):set text(size:11pt,style:"italic")
  let section(title,body,newpage:true,listed:true) = {
    if newpage {pagebreak(weak:true)}
    heading(level:1,numbering:none,outlined:listed,title)
    body
  }
  if has(s("abstract")){
    set text(size:12pt)
    set par(leading:1.8pt,spacing:5.8pt,justify:true)
    section("Streszczenie",{
      if has(meta.title){strong(meta.title);parbreak()}
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();[Słowa kluczowe: #meta.keywords_list.join(", ")]}
    },newpage:false,listed:false)
  }
  if has(s("abstract-en")){
    set text(lang:"en",size:12pt)
    set par(leading:1.8pt,spacing:5.8pt,justify:true)
    section("Abstract",{
      if has(p("title_en")){strong(p("title_en"));parbreak()}
      s("abstract-en")
      if p("keywords_en",d:()).len()>0 {parbreak();[Keywords: #p("keywords_en",d:())]}
    },listed:false)
  }
  if ("introduction","body","conclusion","bibliography","abbreviations","appendix").any(k=>has(s(k))){
    pagebreak(weak:true)
    outline(title:[Spis treści],depth:3)
  }
  show figure.where(kind:image):set figure(supplement:[Rysunek])
  show figure.where(kind:table):set figure(supplement:[Tabela])
  show figure.caption:set text(font:san,size:9pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:2pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,sticky:true,above:4pt,below:4pt)
  set table(align:left+top)
  show table:set par(justify:false,first-line-indent:0pt,leading:2pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  if has(s("introduction")){section("Wstęp",s("introduction"))}
  {
    show heading.where(level:1,numbering:"1.1"):h=>{pagebreak(weak:true);h}
    s("body")
  }
  if has(s("conclusion")){section("Zakończenie",s("conclusion"))}
  if has(s("bibliography")) or has(s("bib_manual")){
    section("Bibliografia",{
      s("bibliography")
    })
  }
  if has(s("abbreviations")){section("Wykaz symboli i skrótów",s("abbreviations"))}
  let figsel=selector(figure.where(kind:image,outlined:true)).before(<pw-appendix>)
  let tabsel=selector(figure.where(kind:table,outlined:true)).before(<pw-appendix>)
  context if query(figsel).len()>0 {section("Spis rysunków",outline(title:none,target:figsel))}
  context if query(tabsel).len()>0 {section("Spis tabel",outline(title:none,target:tabsel))}
  if has(s("appendix")) {
    section("Spis załączników",outline(title:none,target:heading.where(level:1,numbering:"A.1")))
  }
  [#metadata(none)<pw-appendix>]
  if has(s("appendix")){
    section("Załączniki",{
      counter(heading).update(0)
      set heading(numbering:"A.1")
      let app-num(n)=[#numbering("A",counter(heading).get().first()).#n]
      show figure.where(kind:image):set figure(numbering:app-num)
      show figure.where(kind:table):set figure(numbering:app-num)
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      show heading.where(level:1,numbering:"A.1"):h=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        h
      }
      s("appendix")
    })
  }
}
