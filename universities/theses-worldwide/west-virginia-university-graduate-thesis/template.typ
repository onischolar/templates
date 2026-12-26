#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let blind=m("is_blind",d:false)
  let who=if not blind{m("authors",d:()).at(0,default:(:)).at("name",default:"")}else{""}
  let degree=if m("degree")=="Other degree"{m("other_degree")}else{m("degree",d:"Doctor of Philosophy")}
  let work=if m("document_type",d:"auto")=="auto"{if degree.starts-with("Doctor"){ "Dissertation" }else{"Thesis"}}else{m("document_type")}
  let size=int(m("body_size",d:"12"))*1pt
  let lh=size*float(m("line_spacing",d:"1.5"))
  let lead=lh - size
  let kw=m("keywords_list",d:())
  let committee=if not blind{((m("chair"),)+m("committee").split(regex(";\\s*"))).filter(has)}else{()}
  let section-present=("abstract","dedication","acknowledgements","body","appendix","bibliography","abbreviations","symbols","multimedia","preface","vita").any(k=>has(s(k)))
  let family=if m("font_family")=="sans"{latin-sans}else{latin-serif}
  show:oni-academic-defaults
  show:oni-figures.with(layout: parts=>{
    if parts.above{
      parts.words
      parts.captions
      v(2pt)
      parts.body
    }else{
      parts.body
      parts.words
      parts.captions
    }
    if parts.note!=none{block(above:.35em,align(left,text(size:.85em,parts.note)))}
    parts.footnotes
  })
  set document(title:if has(m("title")){m("title")}else{"Thesis"},author:if has(who){(who,)}else{()})
  set page(paper:"us-letter",margin:(left:float(m("binding",d:"1"))*1in,right:1in,y:1in),numbering:none,header:none,footer:none,header-ascent:18pt,footer-descent:18pt)
  set text(font:family,size:size,fill:black,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  let fresh()=pagebreak(weak:true)
  let title-page={
    set par(leading:2pt,spacing:2pt,first-line-indent:0pt,justify:false)
    align(center,{
      if has(m("title")){block(m("title"),sticky:true)}
      if has(who){v(18pt);who}
      v(24pt)
      [#work submitted#if has(m("college")){[ to the #m("college")]}]
      linebreak()
      [at West Virginia University]
      linebreak()
      [in partial fulfillment of the requirements for the degree of]
      if has(degree){linebreak();[#degree#if has(m("department")) or has(m("concentration")){[ in]}]}
      if has(m("department")) or has(m("concentration")){
        linebreak()
        if has(m("concentration")){m("concentration")}else{m("department")}
      }
      if committee.len()>0{
        v(18pt)
        for n in committee{block(n)}
      }
      if has(m("department")){v(18pt);[Department of #m("department")]}
      parbreak()
      [Morgantown, West Virginia]
      if has(m("graduation_year")){linebreak();m("graduation_year")}
      if kw.len()>0{v(18pt);[Keywords: #kw.join(", ")]}
      if not blind and has(who) and has(m("graduation_year")){
        v(18pt)
        [Copyright #m("graduation_year") #who]
      }
    })
  }
  let section-title(label,listed:false)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:calc.max(lead,6pt),align(center,text(weight:"bold",it.body)))
    heading(label)
  }
  let pre-folio=context if counter(page).get().first()>=3{align(right,counter(page).display("i"))}
  let main-folio(style,position)=context align(position,counter(page).display(style))
  title-page
  if has(s("abstract")){
    fresh()
    {
      set par(leading:0pt,spacing:size,first-line-indent:0pt)
      section-title([ABSTRACT])
      if has(m("title")){align(center,m("title"));parbreak()}
      if has(who){align(center,who);parbreak()}
      v(size)
      s("abstract")
    }
  }
  if section-present and ("body","appendix","bibliography","dedication","acknowledgements","abbreviations","symbols","multimedia","preface","vita").any(k=>has(s(k))){
    set page(numbering:"i",header:pre-folio,footer:none)
    fresh()
    if not blind and has(s("dedication")){
      section-title([Dedication])
      s("dedication")
      fresh()
    }
    if not blind and has(s("acknowledgements")){
      section-title([Acknowledgments])
      s("acknowledgements")
      fresh()
    }
    if has(s("preface")){section-title([Preface]);s("preface");fresh()}
    let seq(c)=if c==none{()}else if c.has("children"){c.children}else{(c,)}
    let toc=seq(s("body")).any(x=>x!=none and x.func() in (heading,figure)) or ("appendix","bibliography","abbreviations","symbols","multimedia","preface","vita").any(k=>has(s(k)))
    if toc{
      section-title([Table of Contents])
      {
        set par(leading:0pt,spacing:0pt,first-line-indent:0pt,justify:false)
        outline(title:none,depth:5,target:heading.where(outlined:true))
      }
      fresh()
    }
    context{
      for (kind,label) in ((table,[List of Tables]),(image,[List of Figures])){
        if query(figure.where(kind:kind,outlined:true)).len()>0{
          section-title(label,listed:true)
          set par(leading:0pt,spacing:0pt)
          outline(title:none,target:figure.where(kind:kind,outlined:true))
          fresh()
        }
      }
    }
    for (k,label) in (("symbols",[List of Symbols]),("abbreviations",[List of Abbreviations]),("multimedia",[List of Multimedia Objects])){
      if has(s(k)){section-title(label,listed:true);s(k);fresh()}
    }
    let pos=m("footer_position",d:"bottom-center")
    set page(numbering:"1",header:if pos=="top-right"{main-folio("1",right)}else if pos=="top-center"{main-folio("1",center)}else{none},footer:if pos=="bottom-center"{main-folio("1",center)}else{none})
    counter(page).update(1)
    fresh()
    set par(leading:lead,spacing:lead+lh,first-line-indent:0pt,justify:false)
    show heading:set text(size:size,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show heading:set block(sticky:true,above:lead + lh/2,below:lead)
    show heading.where(level:1):set align(center)
    show quote.where(block:true):it=>pad(x:.5in,{
      set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
      it
    })
    show figure:set block(above:lead+4pt,below:lead+4pt)
    set figure(gap:5pt)
    show figure.caption:set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
    set table(align:left+top,inset:(x:5pt,y:4pt))
    show footnote.entry:set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
    show footnote.entry:set text(size:10pt)
    let chapter-num(n)=numbering("1.1",calc.max(counter(heading).get().first(),1),n)
    show figure.where(kind:table):set figure(numbering:chapter-num)
    show figure.where(kind:image):set figure(numbering:chapter-num)
    set math.equation(numbering:n=>[(#chapter-num(n))])
    let reset()={
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
    }
    if has(s("body")){
      set heading(numbering:"1.1",outlined:true)
      counter(heading).update(0)
      show heading.where(level:1):it=>{
        fresh()
        reset()
        it
      }
      s("body")
    }
    if has(s("bibliography")){
      fresh()
      section-title([References],listed:true)
      set par(leading:0pt,spacing:size,first-line-indent:0pt)
      render-bib(s("bibliography"),size:size,leading:0pt,entry-spacing:size,hanging-indent:.5in)
    }
    if has(s("appendix")){
      fresh()
      set heading(numbering:"A.1",outlined:true,supplement:[Appendix])
      counter(heading).update(0)
      let app-num(n)=numbering("A.1",calc.max(counter(heading).get().first(),1),n)
      show figure.where(kind:table):set figure(numbering:app-num)
      show figure.where(kind:image):set figure(numbering:app-num)
      set math.equation(numbering:n=>[(#app-num(n))])
      show heading.where(level:1):it=>{fresh();reset();it}
      s("appendix")
    }
    if not blind and has(s("vita")){fresh();section-title([Curriculum Vitae],listed:true);s("vita")}
  }
}
