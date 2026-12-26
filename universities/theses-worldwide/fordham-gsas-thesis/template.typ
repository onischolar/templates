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
  let awards=(phd:"Doctor of Philosophy",ms:"Master of Science",ma:"Master of Arts",mphil:"Master of Philosophy",other:m("award_title"))
  let award=awards.at(m("degree",d:"phd"),default:"Doctor of Philosophy")
  let doctoral=m("degree",d:"phd")=="phd" or award.starts-with("Doctor")
  let work=if doctoral{"Dissertation"}else{"Thesis"}
  let fs=if m("font_size",d:"12")=="10"{10pt}else if m("font_size",d:"12")=="11"{11pt}else{12pt}
  let lead=fs*1.3
  let jump()=pagebreak(weak:true)
  show:oni-academic-defaults.with(repeat-caption:true,continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(Continued)]))})
  show:oni-figures
  set document(title:m("title"),author:names)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:latin-serif,size:fs,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:(amount:.5in,all:true))
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(weight:"bold",size:fs)
  show heading.where(level:2):set text(weight:"bold",size:fs)
  show heading.where(level:3):set text(style:"italic",size:fs)
  let front(title,body,listed:true)={
    jump()
    set heading(numbering:none,outlined:listed)
    heading(title)
    body
  }
  align(center,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    v(25pt)
    if present(m("title")){upper(m("title"))}
    if present(m("subtitle")){linebreak();upper(m("subtitle"))}
    linebreak()
    [BY]
    if names.len()>0{linebreak();names.join(", ")}
    if not meta.is_blind and present(m("academic_degrees")){linebreak();m("academic_degrees")}
    if not meta.is_blind and present(m("masters_degree")){linebreak();m("masters_degree")}
    linebreak()
    upper(work)
    linebreak()
    [SUBMITTED IN PARTIAL FULFILLMENT OF THE REQUIREMENTS FOR THE]
    linebreak()
    [DEGREE OF #upper(award)]
    if present(m("department")){linebreak();[IN THE DEPARTMENT OF #upper(m("department")) AT]}
    linebreak()
    [FORDHAM UNIVERSITY]
    linebreak()
    [NEW YORK]
    if present(m("submission_date")){linebreak();upper(m("submission_date"))}
  })
  jump()
  set page(numbering:"i",number-align:bottom+center,footer-descent:4pt)
  counter(page).update(2)
  if not meta.is_blind and present(s("dedication")){front([Dedication],s("dedication"))}
  if not meta.is_blind and present(s("acknowledgements")){front([Acknowledgments],s("acknowledgements"))}
  context if query(heading.where(outlined:true)).len()>0{
    front([Table of Contents],{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show outline.entry:it=>if it.element.body in ([Abstract],[Vita]){
        link(it.element.location(),it.indented(it.prefix(),it.body()))
      }else{it}
      outline(title:none,indent:.5in)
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
  if present(s("preface")){front([Preface],s("preface"))}
  if present(s("body")) or present(s("introduction")) or present(s("conclusion")) or present(s("bibliography")) or present(s("appendix")){
    jump()
    counter(page).update(1)
    let chapter-first()=query(heading.where(level:1)).any(h=>h.location().page()==here().page())
    set page(numbering:none,
      header:context if not chapter-first(){align(right,counter(page).display("1"))},
      footer:context if chapter-first(){align(center,counter(page).display("1"))},
      header-ascent:8pt,
      footer-descent:4pt,
    )
    if present(s("introduction")){
      [#heading(numbering:none,[Introduction]) <sec:fordham-introduction>]
      set heading(numbering:none)
      s("introduction")
      jump()
    }
    counter(heading).update(0)
    set heading(numbering:"1.1")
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
    if present(s("conclusion")){
      jump()
      heading(numbering:none,[Conclusion])
      s("conclusion")
    }
    if present(s("bibliography")){
      jump()
      heading(numbering:none,[Bibliography])
      render-bib(s("bibliography"),size:fs,leading:fs*.3,entry-spacing:lead,hanging-indent:.5in)
    }
    if present(s("appendix")){
      jump()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[])
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(default:1),n))
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(default:1),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(default:1),n))])
      output(s("appendix"))
    }
  }
  if present(s("abstract")) or (not meta.is_blind and present(s("vita"))){
    jump()
    set page(header:none,footer:none,numbering:none)
    set heading(numbering:none)
    if present(s("abstract")){
      // The official G.2 sample begins with author information, not an additional printed title.
      show heading.where(level:1):it=>if it.body==[Abstract]{
        align(left,{
          set text(weight:"regular")
          set par(first-line-indent:0pt)
          if names.len()>0{names.join(", ")}
          if not meta.is_blind{
            let old=if present(m("abstract_degrees")){str(m("abstract_degrees")).split("\n")}else{()}
            for degree in old.filter(present){linebreak();h(.5in);degree}
          }
          if present(m("title")){parbreak();emph(m("title"))}
          if not meta.is_blind and present(m("director")){parbreak();[#work directed by #m("director")]}
        })
      }else{it}
      heading([Abstract])
      s("abstract")
    }
    if not meta.is_blind and present(s("vita")){
      jump()
      show heading.where(level:1):it=>if it.body==[Vita]{align(center,text(weight:"regular",[VITA]))}else{it}
      heading([Vita])
      s("vita")
    }
  }
}
