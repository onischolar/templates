#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).filter(has)}else{()}
  let name-text=if names.len()>0{names.join(", ")}else{[]}
  let degree=m("degree")
  let doctoral=degree in ("DOCTOR OF PHILOSOPHY","DOCTOR OF EDUCATION")
  let kind=if doctoral{[Dissertation]}else{[Thesis]}
  let abbr=if has(m("current_degree_abbr")){m("current_degree_abbr")}else{(
    "DOCTOR OF PHILOSOPHY":"Ph.D.","DOCTOR OF EDUCATION":"Ed.D.",
    "MASTER OF ARTS":"M.A.","MASTER OF BUSINESS ADMINISTRATION":"M.B.A.",
    "MASTER OF EDUCATION":"M.Ed.","MASTER OF FINE ARTS":"M.F.A.","MASTER OF SCIENCE":"M.S."
  ).at(degree,default:"")}
  let nums=if m("chapter_numbers")=="roman"{"I"}else{"1"}
  let work=("abstract","dedication","acknowledgements","abbreviations","body","appendix","endnotes","bibliography").any(k=>has(s(k)))
  let next()=pagebreak(weak:true)
  let margins=1in
  let footer(n)=context align(center,move(dy:-12pt,counter(page).display(n)))
  let date=if has(m("year")){[#m("month") #m("year")]}else{[]}
  let presentation()={
    par([A #kind Presented])
    if names.len()>0{par([by]);par(upper(name-text))}
  }
  let signature(name,role,extra:none)=block(width:100%,breakable:false,{
    line(length:100%,stroke:.5pt)
    par(name)
    par(role)
    if has(extra){par(extra)}
  })
  show: oni-academic-defaults
  show: oni-figures
  set document(title:if has(meta.title){meta.title}else{kind},author:names)
  set page(paper:"us-letter",margin:margins,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:12pt,spacing:12pt,justify:false)
  align(center,{
    v(44pt)
    if has(meta.title){block(upper(meta.title))}
    v(42pt)
    presentation()
    v(40pt)
    {
      set par(leading:0pt,spacing:0pt)
      par([Submitted to the Office of Graduate Studies,])
      par([University of Massachusetts Boston,])
      par([in partial fulfillment of the requirements for the degree of])
    }
    v(52pt)
    if has(degree){par(degree)}
    if has(date){par(date)}
    v(52pt)
    if has(m("program")){par(m("program"))}
  })
  if work{
    if named and names.len()>0 and has(m("year")){
      next()
      align(center+horizon,{
        set par(leading:0pt,spacing:0pt)
        par([© #m("year") by #name-text])
        par([All rights reserved])
      })
    }
    if named and names.len()>0 and (has(m("advisor_name")) or has(m("committee")) or has(m("program_director")) or has(m("chair"))){
      next()
      align(center,{
        v(30pt)
        if has(meta.title){block(upper(meta.title))}
        v(12pt)
        presentation()
        v(12pt)
        par([Approved as to style and content by:])
      })
      v(12pt)
      set par(leading:0pt,spacing:0pt,justify:false)
      let committee=if has(m("committee")){m("committee").split(";").filter(has)}else{()}
      let rows=(
        if has(m("advisor_name")){(signature([#m("advisor_name")#if has(m("advisor_rank")){[, #m("advisor_rank")]}],[Chairperson of Committee]),)}else{()},
        ..committee.map(x=>signature(x,[Member]))
      ).flatten()
      for row in rows{block(width:55%,row);v(24pt)}
      if has(m("program_director")){
        align(right,block(width:55%,signature([#m("program_director"), Program Director],m("program"))))
        v(24pt)
      }
      if has(m("chair")){
        align(right,block(width:55%,signature([#m("chair"), Chair],m("department"))))
      }
    }
    next()
    set page(margin:(top:1in,left:1in,right:1in,bottom:1in+15pt),numbering:"i",footer:footer("i"),footer-descent:15pt)
    counter(page).update(4)
    set par(first-line-indent:(amount:0.5in,all:true),leading:12pt,spacing:12pt)
    show heading:set text(weight:"regular",style:"normal",size:12pt)
    show heading:set par(first-line-indent:0pt)
    show heading:set block(above:20pt,below:12pt,sticky:true)
    let front-title(t,outlined:true)=align(center,heading(level:1,numbering:none,outlined:outlined,t))
    if has(s("abstract")){
      front-title([ABSTRACT],outlined:false)
      v(36pt)
      {
        set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
        align(center,{
          if has(meta.title){block(upper(meta.title))}
          v(12pt)
          if has(date){par(date)}
          v(12pt)
          set par(leading:0pt,spacing:0pt)
          let previous=if named and has(m("previous_degrees")){m("previous_degrees").split(";").filter(has)}else{()}
          if names.len()>0{
            if previous.len()>0{par([#name-text, #previous.first()])}else{par(name-text)}
          }
          for d in previous.slice(calc.min(1,previous.len())){par(d)}
          if has(abbr){par([#abbr, University of Massachusetts Boston])}
          if named and has(m("advisor_name")){
            v(12pt)
            par([Directed by #m("advisor_rank") #m("advisor_name")])
          }
        })
      }
      v(12pt)
      s("abstract")
      next()
    }
    [#metadata(none)<umb-prefatory-start>]
    if named and has(s("dedication")){
      front-title([DEDICATION])
      s("dedication")
      next()
    }
    if named and has(s("acknowledgements")){
      front-title([ACKNOWLEDGEMENTS])
      s("acknowledgements")
      next()
    }
    let column-header(first)=grid(columns:(1fr,auto),align:(left,right),first,[Page])
    let toc-entry(e)=link(e.element.location(),block(width:100%,breakable:false,above:if e.level==1{12pt}else{0pt},below:0pt,
      e.indented(e.prefix(),[#if e.level==1{upper(e.body())}else{e.body()} #box(width:1fr,repeat([.],gap:.12em)) #e.page()])
    ))
    let list-entry(e)=link(e.element.location(),block(width:100%,breakable:false,above:12pt,below:0pt,
      e.indented([#numbering(e.element.numbering,..e.element.counter.at(e.element.location())).],[#e.body() #box(width:1fr,repeat([.],gap:.12em)) #e.page()])
    ))
    context if query(heading.where(outlined:true)).len()>0{
      set page(header:context if query(<umb-toc-page>).len()>0 and here().page()>query(<umb-toc-page>).first().location().page(){column-header([CHAPTER])},header-ascent:10pt)
      [#metadata(none)<umb-toc-page>]
      front-title([TABLE OF CONTENTS],outlined:false)
      {
        set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
        show outline.entry:toc-entry
        outline(title:none,target:selector(heading.where(outlined:true)).after(<umb-prefatory-start>).before(<umb-main-start>),depth:1)
        v(16pt)
        column-header([CHAPTER])
        outline(title:none,target:selector(heading.where(outlined:true)).after(<umb-main-start>),depth:5,indent:0.5in)
      }
      next()
    }
    context if query(figure.where(kind:image,outlined:true)).len()>0{
      set page(header:context if query(<umb-fig-page>).len()>0 and here().page()>query(<umb-fig-page>).first().location().page(){column-header([Figure])},header-ascent:10pt)
      [#metadata(none)<umb-fig-page>]
      front-title([LIST OF FIGURES])
      show outline.entry:list-entry
      set par(first-line-indent:0pt,leading:0pt,spacing:12pt)
      column-header([Figure])
      outline(title:none,target:figure.where(kind:image,outlined:true))
      next()
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0{
      set page(header:context if query(<umb-tab-page>).len()>0 and here().page()>query(<umb-tab-page>).first().location().page(){column-header([Table])},header-ascent:10pt)
      [#metadata(none)<umb-tab-page>]
      front-title([LIST OF TABLES])
      show outline.entry:list-entry
      set par(first-line-indent:0pt,leading:0pt,spacing:12pt)
      column-header([Table])
      outline(title:none,target:figure.where(kind:table,outlined:true))
      next()
    }
    if has(s("abbreviations")){
      front-title([LIST OF ABBREVIATIONS])
      set par(first-line-indent:0pt)
      s("abbreviations")
      next()
    }
    set page(numbering:"1",footer:footer("1"),footer-descent:15pt)
    counter(page).update(1)
    next()
    [#metadata(none)<umb-main-start>]
    counter(heading).update(0)
    set heading(numbering:nums+".",supplement:[Chapter])
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    show heading.where(level:2):set text(weight:"bold")
    show heading.where(level:3):set text(style:"italic")
    set figure(gap:6pt)
    show figure.caption:set block(width:100%,sticky:true,below:6pt)
    show figure.caption:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    show figure.caption:set align(left)
    set table(align:left+top,inset:4pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    show footnote.entry:set text(size:12pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    if has(s("body")){
      show heading.where(level:1):h=>context{
        next()
        v(1in)
        align(center,block(width:100%,above:0pt,below:36pt,sticky:true,{
          [CHAPTER #numbering(nums,counter(heading).at(h.location()).first())]
          linebreak()
          upper(h.body)
        }))
      }
      s("body")
    }
    if has(s("appendix")){
      next()
      counter(heading).update(0)
      set heading(numbering:(..n)=>[APPENDIX #numbering("A",n.pos().first()):],supplement:none)
      s("appendix")
    }
    if has(s("endnotes")){
      next()
      heading(level:1,numbering:none,[ENDNOTES])
      s("endnotes")
    }
    if has(s("bibliography")){
      next()
      heading(level:1,numbering:none,[REFERENCES])
      show par.where(hanging-indent:2em):set block(breakable:false)
      render-bib(s("bibliography"),size:12pt,leading:0pt,entry-spacing:12pt,hanging-indent:0.5in)
    }
  }
}
