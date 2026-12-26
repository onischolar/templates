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
  let awards=(
    phd:"Doctor of Philosophy",integrated:"Doctor of Philosophy (Integrated)",year1:"Doctor of Philosophy (Integrated), Year 1 Thesis",
    mres:"Master of Research",mar:"Master of Applied Research",other:m("award_title",d:"Research Degree")
  )
  let award=awards.at(m("degree",d:"phd"),default:"Doctor of Philosophy")
  let fs=if m("font_size",d:"12")=="11"{11pt}else{12pt}
  let lead=if m("line_spacing",d:"onehalf")=="double"{fs*1.3}else{fs*.725}
  let family=if m("typeface",d:"serif")=="sans"{("Arial",)+latin-sans}else{latin-serif}
  let indent=m("paragraph_style",d:"spaced")=="indented"
  let publication=m("publication_mode",d:"traditional")=="publication"
  let jump()=pagebreak(weak:true)
  show:oni-academic-defaults.with(repeat-caption:true,continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(continued)]))})
  show:oni-figures
  set document(title:m("title"),author:names)
  set page(paper:"a4",margin:(x:30mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:family,size:fs,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+6pt,justify:false,first-line-indent:if indent{(amount:.5in,all:true)}else{0pt})
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:16pt,weight:"bold")
  show heading.where(level:2):set text(size:14pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"bold")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"bold")
  let front(title,body,listed:true)={
    jump()
    set heading(numbering:none,outlined:listed)
    heading(title)
    body
  }
  align(center,{
    set text(font:family,size:12pt,weight:"bold")
    set par(leading:7pt,spacing:7pt,first-line-indent:0pt,justify:false)
    v(91pt)
    if present(m("title")){m("title")}
    if present(m("subtitle")){parbreak();m("subtitle")}
    v(101pt)
    if names.len()>0{
      names.join(", ")
      if present(m("academic_degrees")){linebreak();text(weight:"regular",m("academic_degrees"))}
    }
    v(80pt)
    [Thesis submitted for the fulfilment of the requirements for the degree of #award]
    v(76pt)
    [Victoria University, Australia]
    if present(m("department")){linebreak();m("department")}
    v(82pt)
    if present(m("submission_date")){m("submission_date")}
  })
  jump()
  if m("front_order",d:"policy")=="sample" and present(s("abstract")){front([Abstract],s("abstract"))}
  if not meta.is_blind and (present(s("declaration")) or present(m("declaration_text")) or present(s("gen-ai-statement")) or present(s("ethics")) or present(m("rtp_statement"))){
    front([Declaration of Authenticity],{
      if present(s("declaration")){s("declaration")}else if present(m("declaration_text")){m("declaration_text")}
      if present(s("ethics")){parbreak();strong[Ethics Declaration];parbreak();s("ethics")}
      if present(s("gen-ai-statement")){parbreak();strong[Generative Artificial Intelligence (AI)];parbreak();s("gen-ai-statement")}
      if present(m("rtp_statement")){parbreak();m("rtp_statement")}
    })
  }
  if m("front_order",d:"policy")!="sample" and present(s("abstract")){front([Abstract],s("abstract"))}
  if not meta.is_blind and present(s("acknowledgements")){front([Acknowledgements],s("acknowledgements"))}
  if not meta.is_blind and present(s("dedication")){front([Dedication],s("dedication"),listed:false)}
  if not meta.is_blind and present(s("publications")){front([Details of Included Papers],s("publications"))}
  if present(s("abbreviations")){front([List of Abbreviations],s("abbreviations"))}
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
    if present(s("body")) or present(s("bibliography")) or present(s("appendix")) or present(s("co-authorship")) or present(s("publications")){
      jump()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Chapter #ns.pos().first():]}else{numbering("1.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[])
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
        heading(numbering:none,[Bibliography])
        render-bib(s("bibliography"),size:fs,leading:3pt,entry-spacing:6pt,hanging-indent:.5in)
      }
      if publication and not meta.is_blind and present(s("co-authorship")){front([Declaration of Co-Authorship and Co-Contribution],s("co-authorship"))}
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
