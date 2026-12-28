#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("lang_code", default: "en") == "en" { "abstract-en" } else { none }
  if same-abstract-key != none {
    let primary-abstract = slots.at("abstract", default: none)
    let language-abstract = slots.at(same-abstract-key, default: none)
    if language-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == language-abstract {
        language-abstract
      } else {
        [#primary-abstract #parbreak() #language-abstract]
      })
      slots.insert(same-abstract-key, none)
    }
  }

  let appendix-mode=state("uky-appendix-mode",false)
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let chapter-numbering=m("figure_numbering",d:"chapter")=="chapter"
  let fig-num(n)=if chapter-numbering{
    let ch=calc.max(1,counter(heading).get().first())
    if appendix-mode.get(){[#{numbering("A",ch)}.#n]}else{[#ch.#n]}
  }else{str(n)}
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #fig-num(counter(figure.where(kind:table)).get().first()) (continued)]))
  })
  show: oni-figures
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let selected=m("degree",d:"Doctor of Philosophy")
  let degree=if selected=="Other degree" and has(m("degree_title")){m("degree_title")}else{selected}
  let doctoral=selected=="Doctor of Philosophy" or (selected=="Other degree" and m("degree_level",d:"doctoral")=="doctoral")
  let work=if doctoral{"Dissertation"}else{"Thesis"}
  let sz=int(m("body_size",d:"12"))*1pt
  let lead=if m("spacing",d:"2")=="1"{1.8pt}else if m("spacing",d:"2")=="1.5"{sz*.725}else{sz*1.3}
  let body-font=if m("font_family",d:"serif")=="serif"{latin-serif}else{latin-sans}
  set document(title:m("title"),author:names)
  set text(font:body-font,size:sz,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none,footer-descent:33%)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(weight:"regular",it.body)))
    heading(x)
  }
  align(center,{
    set par(leading:3pt,spacing:3pt)
    v(1.35in)
    if has(m("title")){
      let shown=if doctoral{m("title")}else{upper(m("title"))}
      set heading(numbering:none,outlined:false,bookmarked:true)
      show heading:it=>block(width:100%,text(weight:"regular",shown))
      heading([Title Page])
    }
    v(.45in)
    block(width:3.3in,stroke:(top:.5pt,bottom:.5pt),inset:(y:6pt),upper(work))
    v(10pt)
    [A #lower(work) submitted in partial fulfillment of the requirements for the degree of #degree#if has(m("school")){[ in the #m("school")]} at the University of Kentucky]
    v(.3in)
    if names.len()>0{[By];parbreak();names.join(", ");parbreak()}
    [Lexington, Kentucky]
    if named and has(m("directors")){
      v(8pt)
      [Director(s): #m("directors")]
      parbreak()
      [Lexington, Kentucky]
    }
    if has(m("copyright_year")){parbreak();[#m("copyright_year")]}
    v(.65fr)
    if named and names.len()>0{[Copyright © #names.join(", ")#if has(m("copyright_year")){[ #m("copyright_year")]}]}
    if has(m("orcid")){parbreak();m("orcid")}
    v(.3fr)
  })
  if has(s("abstract")){
    fresh()
    set par(leading:0pt,spacing:3pt)
    v(1.25in)
    front-title([ABSTRACT OF #upper(work)],listed:false)
    v(.6in)
    if has(m("title")){align(center,if doctoral{m("title")}else{upper(m("title"))});v(10pt)}
    s("abstract")
    if has(s("abstract-en")){v(8pt);s("abstract-en")}
    let kws=m("keywords")
    if has(kws){v(8pt);[KEYWORDS: #kws]}
    if has(s("additional-media")){v(5pt);s("additional-media")}
    if named and names.len()>0{
      v(.4in)
      align(right,block(width:3in,{
        names.join(", ")
        if has(m("submission_date")){parbreak();m("submission_date")}
      }))
    }
  }
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")){
    fresh()
    set par(leading:3pt,spacing:3pt)
    align(center,{
      v(1.9in)
      if has(m("title")){
        set heading(numbering:none,outlined:false,bookmarked:true)
        show heading:it=>block(width:100%,if doctoral{m("title")}else{upper(m("title"))})
        heading([Approval Page])
      }
      v(.22in)
      if names.len()>0{[By];parbreak();names.join(", ")}
      v(.75fr)
      if named{
        align(right,block(width:3.25in,{
          if has(m("directors")){m("directors");parbreak()}
          [Director of #work]
          v(16pt)
          if has(m("graduate_director")){m("graduate_director");parbreak()}
          [Director of Graduate Studies]
          if has(m("submission_date")){v(16pt);m("submission_date")}
        }))
      }
      v(.65fr)
    })
  }
  if named and has(s("dedication")){fresh();align(center,{v(1.5fr);s("dedication");v(1fr)})}
  fresh()
  set page(numbering:"i",number-align:center+bottom)
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")){counter(page).update(3)}
  let front(x,body)=if has(body){fresh();front-title(x);body}
  if named{front([ACKNOWLEDGMENTS],s("acknowledgements"))}
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([TABLE OF CONTENTS],listed:false)
    set par(leading:3pt,spacing:3pt)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([LIST OF ADDITIONAL FILES],s("additional-files"))
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or has(s("vita")){
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:"1.1")
    set par(spacing: lead + (lead + sz) / 2)
    show heading:set block(sticky:true,above: lead + ((lead + sz) / 2),below:lead)
    show heading.where(level:1):it=>{
      fresh()
      if chapter-numbering and it.numbering!=none{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
      }
      block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:sz,weight:"bold",it)))
    }
    show heading.where(level:2):set text(size:sz,weight:"bold")
    show heading.where(level:3):set text(size:sz,weight:"bold",style:"italic")
    show figure.where(kind:table):set figure(numbering:fig-num)
    show figure.where(kind:image):set figure(numbering:fig-num)
    set figure(gap:7pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:sz)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:if m("figure_caption",d:"bottom")=="top"{top}else{bottom})
    show table.cell:set text(size:sz)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:sz)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    show quote.where(block:true):set par(leading:0pt,spacing:0pt)
    if has(s("body")){s("body")}
    if has(s("appendix")){
      appendix-mode.update(true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
    if has(s("bibliography")){heading(numbering:none,[References]);render-bib(s("bibliography"),size:sz,leading:0pt,entry-spacing:lead,hanging-indent:.5in)}
    if named and has(s("vita")){heading(numbering:none,[VITA]);s("vita")}
  }
}
