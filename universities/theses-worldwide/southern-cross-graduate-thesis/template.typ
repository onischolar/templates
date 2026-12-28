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
  let awards=(phd:"Doctor of Philosophy",masters:m("award_title",d:"Masters by Thesis"),other:m("award_title",d:"Research Degree"))
  let award=awards.at(m("degree",d:"phd"),default:"Doctor of Philosophy")
  let fs=12pt
  let lead=if m("line_spacing",d:"onehalf")=="double"{15.6pt}else{8.7pt}
  let family=if m("typeface",d:"serif")=="sans"{latin-sans}else{latin-serif}
  let indent=m("paragraph_style",d:"indented")=="indented"
  let publication=m("publication_mode",d:"traditional")=="publication"
  let num-align=if m("number_position",d:"header")=="footer"{bottom+right}else{top+right}
  let jump()=pagebreak(weak:true)
  show:oni-academic-defaults.with(repeat-caption:true,continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(continued)]))})
  show:oni-figures
  set document(title:m("title"),author:names)
  set page(paper:m("paper_size",d:"a4"),margin:(x:1in,y:1in),numbering:"i",number-align:num-align)
  set text(font:family,size:fs,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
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
    set heading(numbering:none,outlined:listed)
    heading(title)
    body
  }
  align(center,{
    set text(font:latin-serif,size:12pt)
    set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:false)
    v(65pt)
    if present(m("title")){strong(m("title"))}
    if present(m("subtitle")){linebreak();strong(m("subtitle"))}
    v(24.8pt)
    if m("degree",d:"phd")=="phd"{[PhD Thesis]}else if m("degree")=="masters"{[Masters by Thesis]}
    if names.len()>0{parbreak();names.join(", ")}
    if present(m("academic_degrees")){parbreak();m("academic_degrees")}
    if present(m("department")){parbreak();m("department")}
    parbreak()
    [Southern Cross University]
    if not meta.is_blind and present(m("supervisors")){
      v(24.8pt)
      [Supervisory Team:]
      parbreak()
      for n in str(m("supervisors")).split("\n"){if n!=""{n;parbreak()}}
    }
    v(47.2pt)
    [Thesis submitted in fulfilment of the requirements for the degree of #award]
    v(24.8pt)
    if present(m("submission_date")){m("submission_date")}
  })
  jump()
  if not meta.is_blind and (present(s("declaration")) or present(m("declaration_text"))){
    front([Thesis Declaration],if present(s("declaration")){s("declaration")}else{m("declaration_text")})
  }
  if present(s("abstract")){
    front([Abstract],{
      s("abstract")
      if present(m("keywords")){parbreak();[*Keywords:* #m("keywords")]}
    })
  }
  if not meta.is_blind and (present(s("acknowledgements")) or present(s("acknowledgement-of-country")) or present(s("dedication"))){
    front([Acknowledgements],{
      if present(s("acknowledgements")){s("acknowledgements")}
      if present(s("acknowledgement-of-country")){parbreak();heading(level:2,numbering:none)[Acknowledgement of Country];s("acknowledgement-of-country")}
      if present(s("dedication")){parbreak();heading(level:2,numbering:none)[Dedication];s("dedication")}
    })
  }
  if not meta.is_blind{
    if present(s("publications")){front([List of Publications],s("publications"))}
    if present(s("contribution")){front([Statement of Contribution of Others],s("contribution"))}
    if present(s("other-publications")){front([List of Additional Publications],s("other-publications"))}
  }
  {
    context if query(heading.where(outlined:true)).len()>0{
      front([Table of Contents],{
        set par(leading:3pt,spacing:5pt,first-line-indent:0pt)
        outline(title:none,target:heading.where(outlined:true),indent:1.4em)
      },listed:false)
    }
    context for (kind,title) in ((image,[List of Figures]),(table,[List of Tables])){
      if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
        front(title,{
          set par(leading:3pt,spacing:5pt,first-line-indent:0pt)
          outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
        })
      }
    }
    if present(s("abbreviations")){front([Abbreviations],s("abbreviations"))}
    if present(s("body")) or present(s("bibliography")) or present(s("appendix")) or present(s("co-authorship")){
      jump()
      counter(page).update(1)
      set page(numbering:"1",number-align:num-align)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Chapter #ns.pos().first():]}else{numbering("1.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[])
      let items(c)=if c.has("children"){c.children}else{(c,)}
      let major(c)=c.func()==heading and c.fields().at("depth",default:1)==1
      let output(c)={
        for x in items(c){
          if major(x){
            jump()
            counter(figure.where(kind:table)).update(0)
            counter(figure.where(kind:image)).update(0)
            counter(math.equation).update(0)
          }
          x
        }
      }
      set figure(gap:6pt)
      show figure.where(kind:table):set figure(numbering:n=>numbering("1.1",counter(heading).get().first(default:1),n))
      show figure.where(kind:image):set figure(numbering:n=>numbering("1.1",counter(heading).get().first(default:1),n))
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
      show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
      set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(default:1),n))])
      show footnote.entry:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
      show quote.where(block:true):set par(leading:1.8pt,spacing:5pt,first-line-indent:0pt)
      if present(s("body")){output(s("body"))}
      if present(s("bibliography")){
        jump()
        heading(numbering:none,[References])
        render-bib(s("bibliography"),size:fs,leading:3pt,entry-spacing:6pt,hanging-indent:.5in)
      }
      if not publication and not meta.is_blind and present(s("co-authorship")) {block(width:100%,above:6pt,below:6pt,[Statements of authorship are included in the thesis incorporating publications. Select that thesis mode.])}
      if publication and not meta.is_blind and present(s("co-authorship")){front([Appendix: Statements of Authorship],s("co-authorship"))}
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
