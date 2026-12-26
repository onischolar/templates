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
  let surname=if names.len()==0{""}else{m("surname",d:names.first().split(" ").last())}
  let awards=(phd:"Doctor of Philosophy",edd:"Doctor of Education",de:"Doctor of Engineering",ms:"Master of Science",ma:"Master of Arts",other:m("award_title"))
  let award=awards.at(m("degree",d:"phd"),default:"Doctor of Philosophy")
  let doctoral=m("degree",d:"phd") in ("phd","edd","de") or award.starts-with("Doctor")
  let work=if doctoral{"Dissertation"}else{"Thesis"}
  let thesis-title=upper(m("title"))
  let members=if meta.is_blind{()}else{str(m("committee_members")).split("\n").filter(present)}
  let full=present(s("body")) or present(s("abstract")) or present(s("bibliography")) or present(s("appendix"))
  let blanks=full and m("final_blanks",d:"yes")=="yes"
  let jump()=pagebreak(weak:true)
  show:oni-academic-defaults.with(repeat-caption:true,continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(cont.)]))})
  show:oni-figures
  set document(title:m("title"),author:names)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:(amount:.5in,all:true))
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:15.6pt+6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  if blanks{pagebreak()}
  align(center,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    v(72pt)
    if present(thesis-title){thesis-title}
    if present(m("subtitle")){linebreak();upper(m("subtitle"))}
    v(82.8pt)
    [A #work]
    linebreak()
    [Presented to]
    linebreak()
    [The Faculty of the College of Graduate Studies]
    linebreak()
    [Lamar University]
    v(75pt)
    [In Partial Fulfillment]
    linebreak()
    [of the Requirements for the Degree]
    if present(award){linebreak();award}
    linebreak()
    [by]
    if names.len()>0{linebreak();names.join(", ")}
    if present(m("submission_date")){linebreak();m("submission_date")}
  })
  if not meta.is_blind and (present(m("director")) or members.len()>0 or present(m("department_chair")) or present(m("academic_dean")) or present(m("graduate_dean"))){
    jump()
    align(center,thesis-title)
    if names.len()>0{align(center,names.join(", "))}
    align(right,block(width:50%,{
      set align(left)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      [Approved:]
      for (name,role) in ((m("director"),"Supervising Professor"),)+members.map(n=>(n,"Committee Member")){
        if present(name){
          v(25pt)
          line(length:100%,stroke:.5pt)
          name
          linebreak()
          role
        }
      }
    }))
    for (name,role) in ((m("department_chair"),"Chair, Department of "+m("department")),(m("academic_dean"),"Dean, College of "+m("college")),(m("graduate_dean"),"Dean, College of Graduate Studies")){
      if present(name){
        v(25pt)
        block(width:50%,{
          set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
          line(length:100%,stroke:.5pt)
          name
          linebreak()
          role
        })
      }
    }
  }
  if not meta.is_blind and (present(s("copyright")) or present(m("copyright_text"))){
    jump()
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    if present(s("copyright")){s("copyright")}else{m("copyright_text")}
  }
  if present(s("abstract")){
    jump()
    align(center,{
      set par(first-line-indent:0pt)
      [ABSTRACT]
      if present(thesis-title){linebreak();thesis-title}
      if present(m("subtitle")){linebreak();upper(m("subtitle"))}
      if names.len()>0{linebreak();[by];linebreak();names.join(", ")}
    })
    set par(first-line-indent:0pt)
    s("abstract")
  }
  jump()
  set page(numbering:"i",number-align:bottom+center,footer-descent:18pt)
  counter(page).update(3)
  let front(title,body,listed:false)={
    jump()
    set heading(numbering:none,outlined:listed)
    heading(title)
    body
  }
  if not meta.is_blind and present(s("acknowledgements")){front([ACKNOWLEDGEMENTS],s("acknowledgements"))}
  context if query(heading.where(outlined:true)).len()>0{
    front([Table of Contents],{
      set par(first-line-indent:0pt,leading:15.6pt,spacing:21.6pt)
      grid(columns:(1fr,auto),[Chapter],[Page])
      show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),it.body()+h(1fr)+it.page()))
      outline(title:none,indent:.5in)
    })
  }
  context for (kind,title) in ((table,[List of Tables]),(image,[List of Figures])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      front(title,{
        set par(first-line-indent:0pt,leading:15.6pt,spacing:21.6pt)
        grid(columns:(1fr,auto),if kind==table{[Table]}else{[Figure]},[Page])
        show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),it.body()+h(1fr)+it.page()))
        outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
      },listed:true)
    }
  }
  if present(s("abbreviations")){front([List of Abbreviations],s("abbreviations"),listed:true)}
  if present(s("body")) or present(s("bibliography")) or present(s("appendix")) or present(s("vita")){
    jump()
    counter(page).update(1)
    set page(numbering:none,header:context align(right,[#if present(surname){surname+" "}#counter(page).display("1")]),header-ascent:12pt)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>numbering("1.1",..ns.pos()))
    show heading.where(level:1):set heading(supplement:[Chapter])
    let numbered-subs=m("chapter_numbers",d:"numeric")=="numeric"
    show heading.where(level:2):set heading(numbering:if numbered-subs{"1.1"}else{none})
    show heading.where(level:3):set heading(numbering:if numbered-subs{"1.1"}else{none})
    show heading.where(level:4):set heading(numbering:if numbered-subs{"1.1"}else{none})
    show heading.where(level:1):it=>align(center,if it.numbering==none{it.body}else{[Chapter #numbering(it.numbering,counter(heading).get().first())\ #it.body]})
    let items(c)=if c.has("children"){c.children}else{(c,)}
    let major(c)=c.func()==heading and c.fields().at("depth",default:1)==1
    let output(c)={
      for x in items(c){
        if major(x){jump()}
        x
      }
    }
    show figure:it=>{v(48pt);it;v(48pt)}
    set figure(gap:8pt,numbering:"1")
    show figure.caption:set align(left)
    show figure.caption:it=>block(width:100%,above:0pt,below:0pt,sticky:true,inset:(bottom:3pt),it)
    show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    set math.equation(numbering:"(1)")
    let chapter-figures=m("figure_numbers",d:"continuous")=="chapter"
    show heading.where(level:1):it=>{
      if chapter-figures and it.numbering!=none{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
      }
      it
    }
    show figure.where(kind:table):set figure(numbering:if chapter-figures{n=>numbering("1.1",counter(heading).get().first(default:1),n)}else{"1"})
    show figure.where(kind:image):set figure(numbering:if chapter-figures{n=>numbering("1.1",counter(heading).get().first(default:1),n)}else{"1"})
    set math.equation(numbering:if chapter-figures{n=>[(#numbering("1.1",counter(heading).get().first(default:1),n))]}else{"(1)"})
    if present(s("body")){output(s("body"))}
    if present(s("bibliography")){
      jump()
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:9pt,entry-spacing:15.6pt,hanging-indent:.5in)
    }
    if present(s("appendix")){
      jump()
      counter(heading).update(0)
      show heading.where(level:1):set heading(supplement:[])
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first()):]}else{numbering("A.1",..ns.pos())})
      show heading.where(level:2):set heading(numbering:if numbered-subs{"A.1"}else{none})
      show heading.where(level:3):set heading(numbering:if numbered-subs{"A.1"}else{none})
      show heading.where(level:4):set heading(numbering:if numbered-subs{"A.1"}else{none})
      show heading.where(level:1):it=>align(center,if it.numbering==none{it.body}else{[#numbering(it.numbering,counter(heading).get().first()) #it.body]})
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(default:1),n))
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(default:1),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(default:1),n))])
      output(s("appendix"))
    }
    if present(s("vita")){front([Biographical Note],s("vita"),listed:true)}
  }
  if blanks{
    jump()
    set page(header:none,footer:none,numbering:none)
    pagebreak()
  }
}
