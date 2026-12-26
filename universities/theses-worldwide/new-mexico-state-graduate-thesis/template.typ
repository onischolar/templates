#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={
    let x=meta.at(k,default:d)
    if x in (none,""){d}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let present(x)=x not in (none,"",[],[ ],())
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name).filter(present)}
  let awards=(phd:"Doctor of Philosophy",ms:"Master of Science",ma:"Master of Arts",other:m("award_title",d:"Graduate Degree"))
  let award=awards.at(m("degree",d:"phd"),default:"Doctor of Philosophy")
  let doctoral=m("degree",d:"phd")=="phd"
  let work=if doctoral{"dissertation"}else{"thesis"}
  let fs=12pt
  let lead=16.9pt
  let family=if m("typeface",d:"serif")=="sans"{latin-sans}else{latin-serif}
  let jump()=pagebreak(weak:true)
  show:oni-academic-defaults.with(repeat-caption:true,continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(continued)]))})
  show:oni-figures
  set document(title:m("title"),author:names)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:family,size:fs,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:.31in,all:true))
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead+2pt,below:lead+7pt,sticky:true)
  show heading.where(level:1):set text(size:12pt,weight:"regular")
  show heading.where(level:1):set block(below:lead+11pt,sticky:true)
  show heading.where(level:1):it=>upper(it)
  show heading.where(level:2):set text(size:12pt,weight:"regular")
  show heading.where(level:3):set text(size:12pt,weight:"bold")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"bold")
  let front(title,body,listed:false,top:0pt)={
    jump()
    if top>0pt{v(top)}
    set heading(numbering:none,outlined:listed)
    align(center,heading(title))
    body
  }
  let signature-field(value,label)={
    if present(value){
      set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
      block(width:100%,{
        text(size:11pt,value)
        v(2pt)
        line(length:100%,stroke:.5pt)
        emph(label)
      })
    }
  }
  align(center,{
    set text(size:12pt,weight:"regular")
    set par(leading:6.9pt,spacing:6.9pt,first-line-indent:0pt,justify:false)
    v(48pt)
    if present(m("title")){upper(m("title"))}
    if present(m("subtitle")){linebreak();upper(m("subtitle"))}
    v(44.2pt)
    [BY]
    if names.len()>0{
      linebreak()
      names.join(", ")
      if present(m("academic_degrees")){[ (#m("academic_degrees"))]}
    }
    v(79.7pt)
    [A #work submitted to the Graduate School]
    linebreak()
    [in partial fulfillment of the requirements]
    linebreak()
    [for the degree]
    linebreak()
    award
    v(82.7pt)
    if present(m("department")){[Major Subject: #m("department")];parbreak()}
    if present(m("concentration")){[Concentration: #m("concentration")];parbreak()}
    if present(m("minor")){[Minor: #m("minor")];parbreak()}
    v(81.6pt)
    [NEW MEXICO STATE UNIVERSITY]
    linebreak()
    [LAS CRUCES, NEW MEXICO]
    if present(m("submission_date")){linebreak();m("submission_date")}
  })
  let has-copyright=not meta.is_blind and (present(s("copyright")) or present(m("copyright_text")))
  if has-copyright{
    jump()
    align(center+horizon,{
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      if present(s("copyright")){s("copyright")}else{m("copyright_text")}
    })
  }
  jump()
  set page(numbering:"i",number-align:bottom+center,footer-descent:18pt)
  counter(page).update(if has-copyright{3}else{2})
  if not meta.is_blind and (present(m("committee_chair")) or present(m("committee_members"))){
    set par(first-line-indent:0pt,leading:4pt,spacing:12pt,justify:false)
    signature-field(names.join(", "),[Candidate])
    v(20pt)
    signature-field(m("department"),[Major])
    v(17pt)
    [This #upper(work.at(0))#work.slice(1) is approved on behalf of the faculty of New Mexico State University, and it is acceptable in quality and form for publication:]
    parbreak()
    v(25pt)
    emph[Approved by the #work Committee:]
    v(5pt)
    signature-field(m("committee_chair"),[Chairperson])
    for n in str(m("committee_members")).split("\n"){if present(n){v(12pt);signature-field(n,[Committee Member])}}
    jump()
  }
  if not meta.is_blind and present(s("dedication")){front([DEDICATION],s("dedication"))}
  if not meta.is_blind and present(s("acknowledgements")){front([ACKNOWLEDGMENTS],s("acknowledgements"))}
  if not meta.is_blind and (present(s("vita")) or present(s("professional-societies")) or present(s("publications")) or present(m("major_field"))){
    front([VITA],{
      if present(s("vita")){s("vita")}
      if present(s("professional-societies")){parbreak();align(center,heading(level:2,numbering:none,outlined:false)[PROFESSIONAL AND HONORARY SOCIETIES]);s("professional-societies")}
      if present(s("publications")){parbreak();align(center,heading(level:2,numbering:none,outlined:false)[PUBLICATIONS]);s("publications")}
      if present(m("major_field")){parbreak();align(center,heading(level:2,numbering:none,outlined:false)[FIELD OF STUDY]);[Major Field: #m("major_field")]}
    })
  }
  if present(s("abstract")){
    front([ABSTRACT],{
      align(center,{
        set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
        v(36.4pt)
        if present(m("title")){upper(m("title"))}
        if present(m("subtitle")){linebreak();upper(m("subtitle"))}
        linebreak()
        [BY]
        if names.len()>0{linebreak();names.join(", ");if present(m("academic_degrees")){[, #m("academic_degrees")]}}
        v(47pt)
        award
        linebreak()
        [New Mexico State University]
        linebreak()
        [Las Cruces, New Mexico#if present(m("year")){[, #m("year")]}]
        if not meta.is_blind and present(m("advisor")){linebreak();m("advisor")}
        v(34.3pt)
      })
      s("abstract")
    })
  }
  {
    context if query(heading.where(outlined:true)).len()>0{
      front([CONTENTS],{
        set par(leading:lead,spacing:lead,first-line-indent:0pt)
        v(10pt)
        show outline.entry.where(level:1):it=>if it.element.numbering!=none{link(it.element.location(),it.indented(upper(it.prefix()),[#upper(it.body()) #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))}else{it}
        outline(title:none,target:heading.where(outlined:true),indent:1.4em)
      },listed:false,top:24pt)
    }
    context for (kind,title) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
        front(title,{
          set par(leading:lead,spacing:lead,first-line-indent:0pt)
          v(10pt)
          outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
        },listed:true,top:24pt)
      }
    }
    if present(s("abbreviations")){front([LIST OF ABBREVIATIONS],s("abbreviations"),listed:true)}
    if present(s("body")) or present(s("bibliography")) or present(s("appendix")){
      jump()
      counter(page).update(1)
      set page(numbering:"1",number-align:bottom+center,footer-descent:18pt)
      counter(heading).update(0)
      set heading(numbering:"1.1")
      let items(c)=if c.has("children"){c.children}else{(c,)}
      let major(c)=c.func()==heading and c.fields().at("depth",default:1)==1
      let output(c)={
        for x in items(c){
          if major(x){jump()}
          x
        }
      }
      set figure(gap:6pt)
      show figure.where(kind:table):set figure(numbering:"1")
      show figure.where(kind:image):set figure(numbering:"1")
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
      show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
      set math.equation(numbering:"(1)")
      show footnote.entry:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
      show quote.where(block:true):set par(leading:1.8pt,spacing:5pt,first-line-indent:0pt)
      if present(s("body")){output(s("body"))}
      if present(s("bibliography")){
        jump()
        heading(numbering:none,[REFERENCES])
        render-bib(s("bibliography"),size:fs,leading:3pt,entry-spacing:6pt,hanging-indent:.5in)
      }
      if present(s("appendix")){
        jump()
        counter(heading).update(0)
        set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(default:1),n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(default:1),n))
        set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(default:1),n))])
        output(s("appendix"))
      }
    }
  }
}
