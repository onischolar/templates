#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let phd=get("degree",d:"masters")=="phd"
  let degree=if phd{"DOCTOR OF PHILOSOPHY"}else{"MASTER OF SCIENCE"}
  let kind=if phd{"dissertation"}else{"thesis"}
  let title=meta.title
  let major=get("major")
  let month=get("degree_date")
  let has-main= (
    filled(s("body")) or filled(s("abstract")) or filled(s("abstract-ar")) or filled(s("bibliography")) or filled(s("appendix"))
    or filled(s("funding"))
    or filled(s("abbreviations"))
    or filled(s("nomenclature"))
    or (not meta.is_blind and (filled(s("dedication")) or filled(s("acknowledgements")) or filled(s("vita"))))
  )
  let top-gap=27.6pt
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(end,[Continued]);v(4pt)})},repeat-caption:true)
  set document(title:if filled(title){title}else{"Graduate thesis"},author:if filled(candidate){(candidate,)}else{()})
  set page(paper:"us-letter",margin:(inside:108pt,outside:72pt,top:72pt,bottom:72pt),numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:true,leading:15.6pt,spacing:27.6pt)
  let center-text(x,size:12pt,bold:false)=if filled(x){align(center,text(size:size,hyphenate:false,weight:if bold{"bold"}else{"regular"},x))}
  // Plain title page from the current official Word. Official green binding card is supplied by CGIS.
  v(12pt)
  center-text(upper(title),size:16pt,bold:true)
  v(80pt)
  center-text(upper(candidate),size:14pt,bold:true)
  v(1fr)
  center-text(degree,size:14pt,bold:true)
  center-text(upper(major),size:14pt,bold:true)
  v(35pt)
  center-text(upper(month),size:14pt,bold:true)
  v(115pt)
  if has-main{
    pagebreak()
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    center-text([KING FAHD UNIVERSITY OF PETROLEUM & MINERALS])
    center-text([DHAHRAN-31261, SAUDI ARABIA])
    center-text([COLLEGE OF GRADUATE AND INTERDISCIPLINARY STUDIES],bold:true)
    v(10pt)
    [This #kind, written by #strong(candidate) under the direction of the #kind advisor and approved by the #kind committee, has been presented and accepted by the Dean, College of Graduate and Interdisciplinary Studies, in partial fulfillment of the requirements for the degree of #strong(degree) #if filled(major){strong([IN #upper(major)])}.]
    v(35pt)
    // Official signature columns; no signature or institutional acceptance is fabricated.
    let sign(name,role)={set par(leading:2pt,spacing:0pt);line(length:100%,stroke:.5pt);v(5pt);if filled(name){name;linebreak()};text(size:11pt,role)}
    grid(columns:(1fr,1fr),column-gutter:52pt,align:left+top,
      {
        v(30pt)
        sign(if named{get("chairman")}else{""},[Department Chairman])
        v(20pt)
        sign(if named{get("dean")}else{""},[Dean, College of Graduate and Interdisciplinary Studies])
        v(20pt)
        sign(if named{get("approval_date")}else{""},[Date])
      },
      {
        sign(if named{get("advisor")}else{""},[(Advisor)])
        v(16pt)
        sign(if named{get("co_advisor")}else{""},[(Co-Advisor/Member)])
        v(16pt)
        sign(if named{get("member")}else{""},[(Member)])
        if phd or filled(get("member2")){v(16pt);sign(if named{get("member2")}else{""},[(Member)])}
      },
    )
    pagebreak()
    set page(numbering:"i",number-align:center+bottom,footer-descent:0pt,footer:context {
      let p=here().page()
      let arab=query(<kfupm-abstract-ar>).any(e=>e.location().page()==p)
      let dx=if calc.odd(p){-18pt}else{18pt}
      align(center,move(dx:if arab{-dx}else{dx},dy:-11pt,text(size:12pt,numbering("i",p))))
    })
    set heading(numbering:none)
    show heading:set text(size:16pt,top-edge:16pt,weight:"bold")
    show heading:set align(center)
    show heading:set block(above:0pt,below:27.6pt,sticky:true)
    v(220pt)
    if named and filled(candidate){center-text([© #candidate])}
    if filled(get("copyright_year")){center-text(get("copyright_year"))}
    if filled(s("dedication")) and named{
      pagebreak()
      v(240pt)
      align(center,emph(s("dedication")))
    }
    let front(t,content,listed:true)={
      pagebreak(weak:true)
      heading(level:1,numbering:none,outlined:listed,t)
      content
    }
    front([ACKNOWLEDGMENTS],if named{s("acknowledgements");if filled(s("funding")){parbreak();s("funding")}},listed:false)
    front([TABLE OF CONTENTS],{
      set text(size:12pt,top-edge:12pt)
      set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
      show outline.entry:set block(above:8pt,below:0pt)
      show outline.entry.where(level:1):set text(weight:"bold")
      show outline.entry.where(level:1): e=>if e.element.func()==heading and e.element.numbering!=none{
        block(width:100%,link(e.element.location(),{
          if e.element.supplement==[Appendix]{[APPENDIX]}else{[CHAPTER]}
          h(.4em);e.prefix();h(.4em);upper(e.body());box(width:1fr,repeat[.]);e.page()
        }))
      }else{e}
      outline(title:none,depth:4,target:heading.where(outlined:true))
    },listed:false)
    front([LIST OF TABLES],context{
      if query(figure.where(kind:table)).len()>0{
        set text(size:12pt,top-edge:12pt)
        show outline.entry:set block(above:6pt,below:0pt)
        outline(title:none,target:figure.where(kind:table))
      }
    })
    front([LIST OF FIGURES],context{
      if query(figure.where(kind:image)).len()>0{
        set text(size:12pt,top-edge:12pt)
        show outline.entry:set block(above:6pt,below:0pt)
        outline(title:none,target:figure.where(kind:image))
      }
    })
    // The current Word adds a separate abbreviations list before the abstract.
    if filled(s("abbreviations")){front([LIST OF ABBREVIATIONS],s("abbreviations"))}
    if filled(s("abstract")) {front([ABSTRACT],{
      set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
      grid(columns:(108pt,10pt,1fr),align:left+top,
        [Full Name],[:],candidate,
        [#if phd{[Dissertation]}else{[Thesis]} Title],[:],title,
        [Major Field],[:],major,
        [Date of Degree],[:],month,
      )
      v(14pt)
      set par(first-line-indent:0pt,leading:15.6pt,spacing:27.6pt,justify:true)
      s("abstract")
    })}
    if filled(s("abstract-ar")) {
      pagebreak(weak:true)
      set text(lang:"ar",font:latin-serif,size:12pt,top-edge:12pt)
      [#metadata(none) <kfupm-abstract-ar>]
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:true)
      heading(level:1,numbering:none,outlined:true,upper([ملخص الرسالة]))
      grid(columns:(112pt,10pt,1fr),align:right+top,
        [الاسم الكامل],[:],if named{get("author_ar")}else{""},
        [عنوان الرسالة],[:],get("title_ar"),
        [التخصص],[:],get("major_ar"),
        [تاريخ الدرجة العلمية],[:],get("degree_date_ar"),
      )
      v(14pt)
      s("abstract-ar")
    }
    // Update page before the break; the first unheaded body page is still logical page 1.
    counter(page).update(0)
    pagebreak(weak:true)
  }
  let chapter-page()=context {
    let p=here().page()
    query(heading.where(level:1)).any(e=>e.numbering!=none and e.location().page()==p)
  }
  let special-marker=label("kfupm-non-folio")
  // The current written official guide, rather than the inconsistent current Word folio, governs placement.
  set page(margin:(inside:108pt,outside:72pt,top:99pt,bottom:99pt),
    numbering:if has-main{"1"}else{none},number-align:right+top,header-ascent:28pt,footer-descent:0pt,
    header:if has-main{context{
      let p=here().page()
      let chapter=query(heading.where(level:1)).any(e=>e.numbering!=none and e.location().page()==p)
      let suppressed=query(special-marker).any(e=>e.location().page()==p)
      if not chapter and not suppressed{align(right,move(dx:if calc.even(p){36pt}else{0pt},text(size:12pt,counter(page).display("1"))))}
    }}else{none},
    footer:if has-main{context{
      let p=here().page()
      let chapter=query(heading.where(level:1)).any(e=>e.numbering!=none and e.location().page()==p)
      if chapter{align(center,move(dx:if calc.odd(p){-18pt}else{18pt},dy:16pt,text(size:12pt,counter(page).display("1"))))}
    }}else{none},
  )
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:27.6pt,justify:true)
  set heading(numbering:"1.1",supplement:[Chapter])
  show heading.where(level:2):set heading(supplement:[Section])
  show heading.where(level:3):set heading(supplement:[Section])
  show heading.where(level:4):set heading(supplement:[Section])
  show heading.where(level:5):set heading(supplement:[Section])
  show heading:set block(above:29.4pt,below:29.4pt,sticky:true)
  show heading:set text(size:12pt,top-edge:12pt,weight:"regular")
  show heading.where(level:1):it=>{
    pagebreak(weak:true)
    v(42.73pt)
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    align(center,text(size:16pt,top-edge:16pt,weight:"bold",[CHAPTER #counter(heading).display("1")]))
    v(25.4pt)
    align(center,text(size:16pt,top-edge:16pt,weight:"bold",upper(it.body)))
    v(1.8pt)
  }
  show heading.where(level:2):it=>{v(1.8pt);align(center,[#counter(heading).display("1.1") #it.body]);v(1.8pt)}
  // Preserve semantic heading elements; show formatting only.
  show heading.where(level:3):it=>{v(1.8pt);align(left,underline([#counter(heading).display("1.1") #it.body]));v(1.8pt)}
  show heading.where(level:4):it=>block(inset:(left:30pt),underline([#counter(heading).display("1.1") #it.body]))
  show heading.where(level:5):it=>underline([#counter(heading).display("1.1") #it.body. ])
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption:set text(size:9pt,top-edge:9pt,weight:"bold")
  set figure(gap:7pt)
  set figure.caption(separator:[ ])
  set table(align:left+top,inset:(x:4pt,top:3pt,bottom:7pt))
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show heading.where(level:1):it=>{
    counter(math.equation).update(0)
    it
  }
  if filled(s("body")){oni-run-in-headings(s("body"),levels:(5,))}
  if filled(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      v(42.73pt)
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
      align(center,text(size:16pt,top-edge:16pt,weight:"bold",[APPENDIX #counter(heading).display("A")]))
      v(25.4pt)
      align(center,text(size:16pt,top-edge:16pt,weight:"bold",upper(it.body)))
      v(1.8pt)
    }
    s("appendix")
  }
  if filled(s("nomenclature")){
    pagebreak(weak:true)
    {
      show heading.where(level:1):it=>align(center,text(size:16pt,weight:"bold",it.body))
      heading(level:1,numbering:none,outlined:true,[NOMENCLATURE])
      s("nomenclature")
    }
  }
  if filled(s("bibliography")){
    pagebreak(weak:true)
    [ #metadata(none) #special-marker ]
    {
      set heading(numbering:none)
      show heading.where(level:1):it=>align(left,text(size:16pt,weight:"bold",it.body))
      heading(level:1,numbering:none,[REFERENCES])
      set par(first-line-indent:0pt,leading:1.8pt,spacing:13.8pt,justify:false)
      render-bib(s("bibliography"))
    }
  }
  if has-main{
    pagebreak(weak:true)
    set page(numbering:none,header:none,footer:none)
    {
      show heading.where(level:1):it=>align(center,text(size:16pt,weight:"bold",it.body))
      heading(level:1,numbering:none,[VITAE])
      if named{
        grid(columns:(116pt,10pt,1fr),align:left+top,row-gutter:15.6pt,
          [Name],[:],candidate,
          [Nationality],[:],get("nationality"),
          [Date of Birth],[:],get("birth_date"),
          [Email],[:],get("email"),
          [Address],[:],get("address"),
          [Academic Background],[:],s("vita")
        )
      }
    }
  }
}
