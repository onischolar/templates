#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).filter(has)}else{()}
  let author=if names.len()>0{names.join(", ")}else{[]}
  let doctoral=m("degree_type") in ("dissertation","treatise","project")
  let work-name=if m("degree_type")=="treatise"{[Treatise]}else if m("degree_type")=="project"{[Evidence-Based Project]}else if doctoral{[Dissertation]}else{[Thesis]}
  let article=if m("degree_type")=="project"{[AN]}else{[A]}
  let degree-kind=if doctoral{"doctoral"}else if m("degree_type")=="licentiate"{"licentiate"}else{"master’s"}
  let readers=if named and has(m("readers")){m("readers").split(";").filter(has)}else{()}
  let approval=named and names.len()>0 and has(m("field")) and has(m("director")) and readers.len()>0
  let work=("abstract","approval","dedication","epigraph","acknowledgements","abbreviations","foreword","preface","body","appendix","bibliography","glossary","permissions","addenda").any(k=>has(s(k)))
  let next()=pagebreak(weak:true)
  let major(t,outlined:true)=align(center,heading(level:1,numbering:none,outlined:outlined,t))
  let chapter-page()=context counter(page).get().first()==1 or query(<cua-major-page>).any(x=>x.location().page()==here().page())
  let head()=context if counter(page).get().first()!=1 and not query(<cua-major-page>).any(x=>x.location().page()==here().page()){
    align(if m("top_folio")=="center"{center}else{right},counter(page).display("1"))
  }
  let foot(n,body:false)=context if not body or counter(page).get().first()==1 or query(<cua-major-page>).any(x=>x.location().page()==here().page()){
    align(center,counter(page).display(n))
  }
  let section(k,t,private:false)={
    if has(s(k)) and (not private or named){
      major(t)
      s(k)
      next()
    }
  }
  show: oni-academic-defaults
  show: oni-figures
  set document(title:if has(meta.title){meta.title}else{work-name},author:names)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:0.5in,all:true),justify:false)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set block(above:0pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(above:29.4pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(above:29.4pt,below:15.6pt,sticky:true)
  show heading.where(level:4):set block(above:29.4pt,below:15.6pt,sticky:true)
  align(center,{
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    par([THE CATHOLIC UNIVERSITY OF AMERICA])
    if has(meta.title){v(42pt);par(meta.title)}
    v(49pt)
    par([#article #upper(work-name)])
    v(30pt)
    par([Submitted to the Faculty of the])
    if has(m("department")){par([Department of #m("department")])}
    if has(m("school")){par([School of #m("school")])}
    par([Of The Catholic University of America])
    par([In Partial Fulfillment of the Requirements])
    par([For the Degree])
    if has(m("degree")){par(m("degree"))}
    if named and m("copyright")=="yes" and names.len()>0{
      v(20pt)
      par([©])
      par([Copyright])
      par([All Rights Reserved])
    }
    if names.len()>0{
      if m("copyright")!="yes"{v(15pt)}
      par([By])
      if m("copyright")!="yes"{v(15pt)}
      par(author)
    }
    par([Washington, D.C.])
    if has(m("year")){v(if doctoral{24pt}else{50pt});par(m("year"))}
  })
  if work{
    next()
    if has(s("abstract")){
      align(center,{
        set par(first-line-indent:0pt)
        if has(meta.title){par(meta.title)}
        if names.len()>0{par([#author#if has(m("degree_abbr")){[, #m("degree_abbr")]}])}
        if named and has(m("director")){par([Director: #m("director")])}
      })
      s("abstract")
      next()
    }
    set page(margin:(top:90pt,bottom:90pt,left:1in,right:1in),numbering:"i",number-align:bottom+center,header:none,footer:foot("i"),footer-descent:2pt)
    counter(page).update(if approval or (named and has(s("approval"))){2}else{3})
    if approval or (named and has(s("approval"))){
      if has(s("approval")){s("approval")}else{
        set par(first-line-indent:0pt)
        [This #lower(work-name) by #author fulfills the #if doctoral{[dissertation]}else{[thesis]} requirement for the #degree-kind degree in #m("field"), approved by #m("director") as Director, and by #readers.join(", and ") as #if readers.len()==1{[Reader]}else{[Readers]}.]
        v(36pt)
        align(right,{
          for (i,person) in ((m("director"),)+readers).enumerate(){
            block(width:3.2in,[
              #line(length:100%,stroke:.5pt)
              #align(left,[#person, #if i==0{[Director]}else{[Reader]}])
            ])
            v(24pt)
          }
        })
      }
      next()
    }
    section("dedication",[Dedication],private:true)
    section("epigraph",[Epigraph])
    context if query(heading.where(outlined:true)).len()>0{
      major([Table of Contents],outlined:false)
      set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
      outline(title:none,depth:3,indent:0.2in)
      if has(s("permissions")){par(link(query(<cua-permission>).first().location(),[Letters of Permission]))}
      if has(s("addenda")){par(link(query(<cua-addenda>).first().location(),[Addenda]))}
      next()
    }
    if doctoral{section("acknowledgements",[Acknowledgements],private:true)}
    context if query(figure.where(kind:image,outlined:true)).len()>0{
      major([List of Illustrations])
      set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
      outline(title:none,target:figure.where(kind:image,outlined:true))
      next()
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0{
      major([List of Tables])
      set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
      outline(title:none,target:figure.where(kind:table,outlined:true))
      next()
    }
    section("abbreviations",[List of Abbreviations])
    if not doctoral{section("acknowledgements",[Acknowledgements],private:true)}
    section("foreword",[Foreword])
    section("preface",[Preface])
    set page(numbering:"1",number-align:top+right,header:head(),header-ascent:5pt,footer:foot("1",body:true),footer-descent:2pt)
    counter(page).update(1)
    next()
    counter(heading).update(0)
    set heading(numbering:if m("chapter_number")=="none"{none}else{"1.1"},supplement:none)
    show heading.where(level:1):set align(center)
    show figure.caption:set text(size:12pt)
    show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set align(center)
    show figure.where(kind:table):set figure.caption(position:bottom)
    set figure(numbering:"1",gap:6pt)
    set math.equation(numbering:"(1)")
    set table(align:left+top,inset:4pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    if has(s("body")){
      show heading.where(level:1):h=>{
        next()
        [#metadata(none)<cua-major-page>]
        if m("footnotes")=="chapter"{counter(footnote).update(0)}
        h
      }
      s("body")
    }
    if ("appendix","glossary","bibliography","permissions","addenda").any(k=>has(s(k))){
      set page(header:none,footer:foot("1"),footer-descent:2pt)
      next()
      if has(s("appendix")){
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:[Appendix])
        show heading.where(level:1):h=>{next();h}
        s("appendix")
        next()
      }
      section("glossary",[Glossary])
      if has(s("bibliography")){
        major(m("refs_title"))
        render-bib(s("bibliography"),size:12pt,leading:0pt,entry-spacing:12pt,hanging-indent:0.5in)
        next()
      }
      set page(numbering:none,header:none,footer:none)
      if has(s("permissions")){
        [#metadata(none)<cua-permission>]
        major([Letters of Permission],outlined:false)
        s("permissions")
        next()
      }
      if has(s("addenda")){
        [#metadata(none)<cua-addenda>]
        major([Addenda],outlined:false)
        s("addenda")
      }
    }
  }
}
