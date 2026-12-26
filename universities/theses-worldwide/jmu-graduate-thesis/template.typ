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
  let aw=(ms:"Master of Science",ma:"Master of Arts",mfa:"Master of Fine Arts",eds:"Educational Specialist",phd:"Doctor of Philosophy",psyd:"Doctor of Psychology",dma:"Doctor of Musical Arts",dnp:"Doctor of Nursing Practice",edd:"Doctor of Education",other:"")
  let degree=m("degree",d:"phd")
  let award=m("award_title",d:aw.at(degree,default:"Doctor of Philosophy"))
  let work-types=(thesis:"thesis",dissertation:"dissertation",research:"research project",dma:"Doctor of Musical Arts Document",clinical:"clinical research project")
  let auto-type=if degree=="eds"{"research"}else if degree=="dma"{"dma"}else if degree=="dnp"{"clinical"}else if degree in ("phd","psyd","edd") or award.starts-with("Doctor"){"dissertation"}else{"thesis"}
  let work=work-types.at(m("document_type",d:"auto"),default:work-types.at(auto-type))
  let members=if meta.is_blind{()}else{str(m("committee_members")).split("\n").filter(present)}
  let chair=if meta.is_blind{""}else{m("director")}
  let fs=if m("font_size",d:"12")=="10"{10pt}else if m("font_size",d:"12")=="11"{11pt}else{12pt}
  let lead=fs*1.3
  let family=if m("typeface",d:"serif")=="garamond"{("Garamond",)+latin-serif}else{latin-serif}
  let jump()=pagebreak(weak:true)
  show:oni-academic-defaults.with(repeat-caption:true,continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(Continued)]))})
  show:oni-figures
  set document(title:m("title"),author:names)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none)
  set text(font:family,size:fs,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:(amount:.5in,all:true))
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:fs,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:fs,weight:"bold")
  show heading.where(level:3):set text(size:fs,weight:"bold",style:"italic")
  if m("document_mode",d:"thesis")=="signature"{
    set text(font:latin-serif,size:11.5pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    [Approved and recommended for acceptance as a #work in partial fulfillment of the requirements for the degree of #award.]
    v(26pt)
    [Special committee directing the #work work of#if names.len()>0{[ #names.join(", ")]}.]
    v(100pt)
    align(right,block(width:66.7%,inset:(right:36pt),{
      set align(left)
      for person in ((chair,)+members+(if present(m("unit_head")) and not meta.is_blind{(m("unit_head"),)}else{()})).filter(present){
        line(length:100%,stroke:.5pt)
        grid(columns:(1fr,36pt),person,[Date])
        v(50.5pt)
      }
    }))
    v(1fr)
    align(center,{
      [Received by The Graduate School]
      linebreak()
      line(length:1.5in,stroke:.5pt)
      linebreak()
      [Date]
      v(12pt)
    })
  }else{
    align(center,{
      set text(font:latin-serif,size:12pt)
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      v(44pt)
      if present(m("title")){m("title")}
      if present(m("subtitle")){linebreak();m("subtitle")}
      if names.len()>0{linebreak();names.join(", ")}
      v(41.4pt)
      [A #work submitted to the Graduate Faculty of]
      linebreak()
      [JAMES MADISON UNIVERSITY]
      linebreak()
      [In]
      linebreak()
      [Partial Fulfillment of the Requirements]
      linebreak()
      [for the degree of]
      if present(award){linebreak();award}
      if present(m("department")){v(27.6pt);m("department")}
      if present(m("submission_date")){v(27.6pt);m("submission_date")}
      if present(chair) or members.len()>0{
        v(1fr)
        line(length:100%,stroke:.5pt)
        v(14pt)
        [FACULTY COMMITTEE:]
        if present(chair){linebreak();[Committee Chair: #chair]}
        if members.len()>0{
          linebreak()
          [Committee Members/ Readers:]
          for member in members{linebreak();member}
        }
        v(13pt)
      }
    })
    jump()
    set page(numbering:"i",number-align:bottom+center,footer-descent:2pt)
    counter(page).update(2)
    let front(title,body,listed:true)={
      jump()
      set heading(numbering:none,outlined:listed)
      heading(title)
      body
    }
    if not meta.is_blind and present(s("dedication")){front([Dedication],s("dedication"))}
    if not meta.is_blind and present(s("acknowledgements")){front([Acknowledgments],s("acknowledgements"))}
    if not meta.is_blind and present(s("preface")){front([Preface],s("preface"))}
    context if query(heading.where(outlined:true)).len()>0{
      front([Table of Contents],{
        set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
        outline(title:none,indent:.3in)
      },listed:false)
    }
    context for (kind,title) in ((table,[List of Tables]),(image,[List of Figures])){
      if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
        front(title,{
          set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
          outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
        })
      }
    }
    if present(s("abstract")){front([Abstract],s("abstract"))}
    if present(s("body")) or present(s("appendix")) or present(s("bibliography")) or present(s("glossary")) or present(s("endnotes")) or present(s("index")){
      jump()
      counter(page).update(1)
      set page(numbering:none,header:context grid(columns:(1fr,auto),m("running_head"),counter(page).display("1")),header-ascent:8pt,footer:none)
      counter(heading).update(0)
      let chapter-style=m("heading_numbers",d:"roman")
      set heading(numbering:if chapter-style=="roman"{(..ns)=>if ns.pos().len()==1{numbering("I.",ns.pos().first())}else{numbering("1.1",..ns.pos())}}else if chapter-style=="arabic"{"1.1"}else{none})
      show heading.where(level:1):set heading(supplement:[Chapter])
      let items(c)=if c.has("children"){c.children}else{(c,)}
      let major(c)=c.func()==heading and c.fields().at("depth",default:1)==1
      let output(c)={
        for x in items(c){
          if major(x){jump()}
          x
        }
      }
      set figure(gap:6pt,numbering:"1")
      show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      set math.equation(numbering:"(1)")
      if present(s("body")){output(s("body"))}
      if present(s("endnotes")){front([Endnotes],s("endnotes"))}
      if present(s("appendix")){
        jump()
        counter(heading).update(0)
        set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
        show heading.where(level:1):set heading(supplement:[])
        output(s("appendix"))
      }
      if present(s("glossary")){front([Glossary],s("glossary"))}
      if present(s("bibliography")){
        jump()
        heading(numbering:none,[References])
        render-bib(s("bibliography"),size:fs,leading:fs*.25,entry-spacing:lead,hanging-indent:.5in)
      }
      if present(s("index")){front([Index],s("index"))}
    }
  }
}
