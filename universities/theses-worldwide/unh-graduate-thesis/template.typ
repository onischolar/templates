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
  let awards=(phd:"Doctor of Philosophy",ms:"Master of Science",ma:"Master of Arts",med:"Master of Education",mfa:"Master of Fine Arts",other:m("award_title",d:"Research Degree"))
  let award=awards.at(m("degree",d:"phd"),default:"Doctor of Philosophy")
  let doctoral=m("degree",d:"phd")=="phd"
  let work=if doctoral{"dissertation"}else{"thesis"}
  let fs=if m("font_size",d:"12")=="10"{10pt}else if m("font_size",d:"12")=="11"{11pt}else{12pt}
  let lead=fs*1.3
  let family=if m("typeface",d:"serif")=="sans"{("Arial",)+latin-sans}else{latin-serif}
  let indent=m("paragraph_style",d:"spaced")=="indented"
  let members=if meta.is_blind{()}else{(m("director"),)+str(m("committee_members")).split("\n")}.filter(present)
  let jump()=pagebreak(weak:true)
  show:oni-academic-defaults.with(repeat-caption:true,continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(continued)]))})
  show:oni-figures
  set document(title:m("title"),author:names)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:family,size:fs,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+6pt,justify:false,first-line-indent:if indent{(amount:.5in,all:true)}else{0pt})
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:14pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"bold")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"bold")
  let front(title,body,listed:true)={
    jump()
    v(36pt)
    set heading(numbering:none,outlined:listed)
    heading(title)
    body
  }
  if m("document_mode",d:"thesis")=="signature"{
    set text(font:latin-serif,size:10pt)
    set par(leading:7.2pt,spacing:7.2pt,first-line-indent:0pt,justify:false)
    align(center,{
      v(111pt)
      if present(m("title")){strong(m("title"))}
      if present(m("subtitle")){linebreak();strong(m("subtitle"))}
      v(34.5pt)
      [By]
      v(17.25pt)
      if names.len()>0{names.join(", ")}
    })
    v(23pt)
    [This #work has been examined and approved.]
    v(32pt)
    align(right,block(width:61.5%,{
      set align(left)
      set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
      for member in members{
        v(22pt)
        line(length:100%,stroke:.5pt)
        v(1pt)
        member
      }
      v(24pt)
      align(right,block(width:85%,{
        line(length:100%,stroke:.5pt)
        [Date]
      }))
    }))
  }else{
    align(center,{
      set text(font:latin-serif,size:10pt)
      set par(leading:7.25pt,spacing:7.25pt,first-line-indent:0pt,justify:false)
      v(91.4pt)
      if present(m("title")){strong(m("title"))}
      if present(m("subtitle")){linebreak();strong(m("subtitle"))}
      v(if doctoral{34.5pt}else{51.75pt})
      [By]
      v(34.5pt)
      if names.len()>0{names.join(", ")}
      if present(m("academic_degrees")){linebreak();m("academic_degrees")}
      if doctoral and present(m("masters_degree")){linebreak();m("masters_degree")}
      v(if doctoral{17.25pt}else{51.75pt})
      upper(work)
      v(if doctoral{17.25pt}else{34.5pt})
      [Submitted to the University of New Hampshire]
      linebreak()
      [in Partial Fulfillment of]
      linebreak()
      [the Requirements for the Degree of]
      v(34.5pt)
      award
      linebreak()
      [in]
      if present(m("department")){linebreak();m("department")}
      if present(m("submission_date")){v(17.25pt);m("submission_date")}
    })
    jump()
    set page(numbering:"i",number-align:bottom+center,footer-descent:2pt)
    counter(page).update(2)
    // The current Committee Page sample expressly puts copyright, when purchased, before Committee.
    if not meta.is_blind and (present(s("copyright")) or present(m("copyright_text"))){
      jump()
      align(center+horizon,if present(s("copyright")){s("copyright")}else{m("copyright_text")})
    }
    if not meta.is_blind and members.len()>0{
      jump()
      set text(font:latin-serif,size:10pt)
      set par(leading:13pt,spacing:13pt,first-line-indent:0pt,justify:false)
      v(112pt)
      [This #work was examined and approved in partial fulfillment of the requirements for the degree of]
      linebreak()
      [#award#if present(m("department")){[ in #m("department")]} by:]
      v(47pt)
      align(right,block(width:61.5%,{
        set align(left)
        set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
        for (i,member) in members.enumerate(){
          if i>0{v(if i==1{34pt}else{11.5pt})}
          if i==0{[#upper(work.at(0))#work.slice(1) Director, #member]}else{member}
        }
        if present(m("defense_date")){v(23pt);align(center,[On #m("defense_date")])}
      }))
      v(39pt)
      [Approval signatures are on file with the University of New Hampshire Graduate School.]
      jump()
    }
    if not meta.is_blind and present(s("dedication")){front([DEDICATION],s("dedication"))}
    if not meta.is_blind and (present(s("acknowledgements")) or present(s("funding"))){
      front([ACKNOWLEDGEMENTS],{
        if present(s("acknowledgements")){s("acknowledgements")}
        if present(s("funding")){parbreak();s("funding")}
      })
    }
    if not meta.is_blind and present(s("preface")){front([PREFACE],s("preface"))}
  {
    context if query(heading.where(outlined:true)).len()>0{
      front([TABLE OF CONTENTS],{
        set par(leading:3pt,spacing:5pt,first-line-indent:0pt)
        outline(title:none,target:heading.where(outlined:true),indent:1.4em)
      },listed:false)
    }
    context for (kind,title) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
        front(title,{
          set par(leading:3pt,spacing:5pt,first-line-indent:0pt)
          outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
        })
      }
    }
    if present(s("abbreviations")){front([LIST OF ABBREVIATIONS],s("abbreviations"))}
    if present(s("abstract")){front([Abstract],s("abstract"))}
    if present(s("body")) or present(s("introduction")) or present(s("bibliography")) or present(s("appendix")) or present(s("endnotes")){
      jump()
      counter(page).update(1)
      set page(numbering:"1",number-align:bottom+center,footer-descent:2pt)
      if present(s("introduction")){
        v(36pt)
        {
          set heading(numbering:none)
          [#heading(numbering:none)[INTRODUCTION] <sec:unh-introduction>]
          s("introduction")
        }
        jump()
      }
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Chapter #numbering("I",ns.pos().first()):]}else{numbering("1.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[])
      show heading.where(level:1):it=>upper(it)
      let items(c)=if c.has("children"){c.children}else{(c,)}
      let major(c)=c.func()==heading and c.fields().at("depth",default:1)==1
      let output(c)={
        for x in items(c){
          if major(x){jump();v(36pt)}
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
      if present(s("endnotes")){front([REFERENCE NOTES],s("endnotes"))}
      let print-bib()={
        if present(s("bibliography")){
          jump()
          v(36pt)
          heading(numbering:none,[REFERENCES])
          render-bib(s("bibliography"),size:fs,leading:fs*.15,entry-spacing:lead,hanging-indent:.5in)
        }
      }
      if m("appendix_order",d:"after")=="after"{print-bib()}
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
      if m("appendix_order",d:"after")=="before"{print-bib()}
    }
  }
  }
}
