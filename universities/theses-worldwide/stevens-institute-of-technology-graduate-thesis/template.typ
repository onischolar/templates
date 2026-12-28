#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).filter(has)}else{()}
  let author=if names.len()>0{names.join(", ")}else{[]}
  let doctoral=m("degree_type")=="dissertation"
  let work-name=if doctoral{[DISSERTATION]}else{[THESIS]}
  let work=("abstract","dedication","acknowledgements","body","appendix","bibliography","vita").any(k=>has(s(k)))
  let next()=pagebreak(weak:true)
  let title(t,outlined:true)=align(center,heading(level:1,numbering:none,outlined:outlined,t))
  let folio(n)=context align(right,counter(page).display(n))
  let member(person,role:none,date:true)=block(width:3in,breakable:false,{
    line(length:100%,stroke:.5pt)
    grid(columns:(1fr,auto),column-gutter:7pt,align:left+top,[
      #person#if role!=none{[, #role]}
    ],if date{[Date]}else{[]})
  })
  let section(k,t,private:false)={
    if has(s(k)) and (not private or named){title(t);s(k);next()}
  }
  show: oni-academic-defaults.with(continued:(none,[(Continued) #v(4pt)],[(Continued) #v(4pt)]),repeat-caption:true)
  show: oni-figures
  set document(title:if has(meta.title){meta.title}else{work-name},author:names)
  set page(paper:"us-letter",margin:(left:1.5in,top:1.5in,right:1in,bottom:1in),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:0.5in,all:true),justify:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set block(above:0pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(above:29.4pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(above:29.4pt,below:15.6pt,sticky:true)
  show heading.where(level:4):set block(above:29.4pt,below:15.6pt,sticky:true)
  show heading.where(level:5):set block(above:29.4pt,below:15.6pt,sticky:true)
  align(center,{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    if has(meta.title){par(upper(meta.title))}
    if names.len()>0{
      v(13.8pt)
      par([by])
      v(13.8pt)
      par(author)
    }
    v(13.8pt)
    par([A #work-name])
    v(13.8pt)
    par([Submitted to the Faculty of the Stevens Institute of Technology])
    par([in partial fulfillment of the requirements for the degree of])
    if has(m("degree")){
      v(13.8pt)
      par(upper([#m("degree")#if not doctoral and has(m("department")){[ – #m("department")]}]))
    }
  })
  if named and (names.len()>0 or has(m("advisor")) or has(m("chair")) or has(m("committee"))){
    v(28pt)
    align(right,{
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
      if names.len()>0{member(author,role:[Candidate],date:false)}
      if has(m("chair")) or has(m("advisor")) or has(m("committee")){
        v(10pt)
        block(width:3in,align(left,underline([ADVISORY COMMITTEE])))
        v(12pt)
        if has(m("chair")){member(m("chair"),role:if m("chair")==m("advisor"){[Chairperson and Advisor]}else{[Chairperson]});v(12pt)}
        if has(m("advisor")) and m("advisor")!=m("chair"){member(m("advisor"),role:[Advisor]);v(12pt)}
        if has(m("committee")){
          for person in m("committee").split(regex(";\s*")).filter(has){member(person);v(12pt)}
        }
      }
    })
  }
  v(1fr)
  align(center,{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    par([STEVENS INSTITUTE OF TECHNOLOGY])
    par([Castle Point on Hudson])
    par([Hoboken, NJ 07030])
    if has(m("year")){par(m("year"))}
  })
  v(if doctoral{21.2pt}else{7.4pt})
  if work{
    next()
    if named and names.len()>0 and has(m("year")){
      align(center+bottom,text(size:10pt,font:("Arial",)+latin-sans,[© #m("year"), #author. All rights reserved.]))
    }else{block(height:0pt,width:0pt)}
    set page(numbering:"i",number-align:top+right,header:folio("i"),header-ascent:61pt,footer:none)
    counter(page).update(3)
    next()
    if has(s("abstract")){
      if has(meta.title){
        align(center,{set par(justify:false,first-line-indent:0pt);upper(meta.title)})
        v(15.6pt)
      }
      title([ABSTRACT])
      s("abstract")
      v(20pt)
      {
        set par(first-line-indent:0pt,justify:false,spacing:22.7pt)
        if names.len()>0{par([Author: #author])}
        if named and has(m("advisor")){par([Advisor: #m("advisor")])}
        if has(m("date")){par([Date: #m("date")])}
        if has(m("department")){par([Department: #m("department")])}
        if has(m("degree")){par([Degree: #m("degree")])}
      }
      next()
    }
    section("dedication",[DEDICATION],private:true)
    section("acknowledgements",[ACKNOWLEDGMENTS],private:true)
    context if query(heading.where(outlined:true)).len()>0{
      title([TABLE OF CONTENTS],outlined:false)
      set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
      outline(title:none,depth:3,indent:0.2in)
      next()
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0{
      title([LIST OF TABLES])
      set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
      outline(title:none,target:figure.where(kind:table,outlined:true))
      next()
    }
    context if query(figure.where(kind:image,outlined:true)).len()>0{
      title([LIST OF FIGURES])
      set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
      outline(title:none,target:figure.where(kind:image,outlined:true))
      next()
    }
    set page(numbering:"1",number-align:top+right,header:folio("1"),header-ascent:61pt,footer:none)
    counter(page).update(1)
    next()
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:none)
    show heading.where(level:1):set align(center)
    set figure(numbering:"1",gap:6pt)
    set math.equation(numbering:"(1)")
    show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set align(center)
    set table(align:left+top,inset:4pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    if has(s("body")){
      show heading.where(level:1):h=>{next();h}
      s("body")
    }
    if has(s("appendix")){
      next()
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>{next();h}
      s("appendix")
    }
    if has(s("bibliography")){
      next()
      title(m("ref_title"))
      render-bib(s("bibliography"),size:12pt,leading:0pt,entry-spacing:12pt,hanging-indent:0.5in)
    }
    if not doctoral and named and has(s("vita")){block(width:100%,above:6pt,below:6pt,[The vita is printed in the dissertation format. Select Dissertation if this is your degree requirement.])}
    if doctoral and named and has(s("vita")){
      next()
      title([VITA])
      s("vita")
    }
  }
}
