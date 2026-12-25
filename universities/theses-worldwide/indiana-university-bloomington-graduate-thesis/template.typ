#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display() (Continued)]))
  })
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if x in ("",none){default}else{x}
  }
  let src(k)=slots.at(k,default:[])
  let has(x)=x not in ("",none,[],[ ])
  let present(k)=has(src(k))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let dtype=get("degree_type",default:"phd")
  let doctoral=dtype=="phd"
  let degree=(phd:"Doctor of Philosophy",ma:"Master of Arts",ms:"Master of Science").at(dtype,default:"Doctor of Philosophy")
  let department=get("department")
  let unit=if get("unit_type",default:"department")=="school"{"School"}else{"Department"}
  let graduation=get("graduation")
  let chair=if named{get("chair")}else{""}
  let members=if named{get("committee").split(regex("\\s*;\\s*")).filter(has)}else{()}
  let committee=(chair,).filter(has)+members.filter(m=>m!=chair)
  let defense=if named{get("defense_date")}else{""}
  let accepted=named and has(author) and committee.len()>0
  let cy=get("copyright_year")
  let copyright=named and get("copyright")=="on" and has(author) and has(cy)
  let bib=present("bibliography") or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let substantial=("dedication","acknowledgements","preface","abstract","abbreviations","symbols","glossary","introduction","body","conclusion","appendix","biography").any(present) or bib or accepted or copyright
  let next()=pagebreak(weak:true)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let size=int(get("font_size",default:"12"))*1pt
  let font=(times:("Times New Roman",)+latin-serif,arial:("Arial",)+latin-sans,bookman:("Bookman Old Style",)+latin-serif,calibri:("Calibri",)+latin-sans,cambria:("Cambria",)+latin-serif,lucida:("Lucida Bright",)+latin-serif).at(get("font",default:"times"),default:latin-serif)
  let title-size=int(get("title_size",default:"12"))*1pt
  let single=0.15*size
  let baseline=2.3*size
  let leading=baseline - size
  let left-margin=if get("left_margin",default:"1")=="1.5"{1.5in}else{1in}
  let margins=(left:left-margin,right:1in,top:1in,bottom:1in)
  let top-folio=get("folio_position",default:"bottom")=="top"
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:font,size:size,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:false),justify:false)
  show link:set text(fill:black)
  let compact(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  let double(c)={
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    c
  }
  set page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none,{
    align(center,compact({
      v(1fr)
      if has(meta.title){
        set par(leading:1.3*title-size,spacing:1.3*title-size,first-line-indent:0pt)
        text(size:title-size,upper(meta.title))
      }
      v(1fr)
      if has(author){author}
      v(1fr)
      [Submitted to the faculty of the Graduate School]
      linebreak()
      [in partial fulfillment of the requirements]
      linebreak()
      [for the degree]
      linebreak()
      degree
      if has(department){
        linebreak()
        [in the #unit of #department,]
      }
      linebreak()
      [Indiana University]
      if has(graduation){linebreak();graduation}
      v(1fr)
    }))
  })
  show heading:it=>block(width:100%,above:leading,below:leading,sticky:true,{
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    set text(size:size,weight:if it.numbering==none{"regular"}else{"bold"})
    align(if it.level==1{center}else{left},it)
  })
  let heading-title(t,listed:false)=heading(level:1,numbering:none,outlined:listed,t)
  let front(k,t,listed:false)=if present(k){heading-title(t,listed:listed);src(k);next()}
  let list(t,sel)=context if query(sel).len()>0{
    heading-title(t,listed:true)
    outline(title:none,target:sel)
    next()
  }
  if substantial{
    set page(numbering:"i",number-align:center+(if top-folio{top}else{bottom}),header:if top-folio{auto}else{none},footer:if top-folio{none}else{auto},header-ascent:36pt,footer-descent:24pt)
    counter(page).update(2)
    next()
    if accepted{
      compact({
        align(center,[Accepted by the Graduate Faculty, Indiana University, in partial fulfillment of the requirements for the degree of #degree.])
        v(if doctoral{2*baseline}else{3*baseline})
        grid(columns:(1fr,3.25in),align:(left+top,right+top),gutter:12pt,
          if doctoral{[Doctoral Committee]}else{[Master's Committee]},
          {
            let gap=if committee.len()<=3{3.5*baseline}else if committee.len()<=6{2*baseline}else{baseline}
            v(baseline+size/2)
            for (i,m) in committee.enumerate(){
              if i>0{v(gap)}
              line(length:100%,stroke:0.6pt)
              v(size)
              align(right,m)
            }
          }
        )
        if has(defense){v(2*baseline);[Date of Defense – #defense]}
      })
      next()
    }
    if copyright{
      v(1fr)
      align(center,double({[Copyright © #cy];linebreak();author}))
      v(1fr)
      next()
    }
    if named{
      if present("dedication"){
        v(1fr)
        align(center,double(src("dedication")))
        v(1fr)
        next()
      }
      front("acknowledgements",[ACKNOWLEDGMENTS])
    }
    front("preface",[PREFACE])
    if present("abstract"){
      v(48pt)
      align(center,double({
        if has(author){author}
        if has(meta.title){parbreak();upper(meta.title)}
      }))
      v(leading)
      src("abstract")
      next()
    }
    if ("introduction","body","conclusion","appendix","biography").any(present) or bib{
      heading-title([TABLE OF CONTENTS])
      {
        show outline.entry:it=>if it.element.func()==heading and it.element.numbering==none and it.element.body==[Curriculum Vitae]{
          link(it.element.location(),it.indented(it.prefix(),it.body()))
        }else{it}
        outline(title:none,target:heading.where(outlined:true),depth:5,indent:18pt)
      }
      next()
    }
    list([LIST OF TABLES],figure.where(kind:table,outlined:true))
    list([LIST OF FIGURES],figure.where(kind:image,outlined:true))
    front("abbreviations",[LIST OF ABBREVIATIONS],listed:true)
    front("symbols",[LIST OF SYMBOLS],listed:true)
    front("glossary",[GLOSSARY],listed:true)
    set page(numbering:"1")
    counter(page).update(1)
    next()
    set table(align:left+top)
    show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
    show quote.where(block:true):it=>pad(x:36pt,compact(it))
    show footnote.entry:it=>compact(it)
    set figure(gap:7pt)
    show figure:set block(above:leading,below:leading)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,compact(it)))
    let chapters(c)=for x in seq(c){
      if major(x){next()}
      x
    }
    set heading(numbering:(..n)=>if n.pos().len()==1{[Chapter #n.pos().first()]}else{numbering("1.1",..n.pos())},supplement:[Chapter])
    counter(heading).update(0)
    if present("introduction"){
      if not seq(src("introduction")).any(major){heading(level:1)[Introduction]}
      src("introduction")
      next()
    }
    if present("body"){chapters(src("body"))}
    if present("conclusion"){
      next()
      if not seq(src("conclusion")).any(major){heading(level:1)[Conclusion]}
      src("conclusion")
    }
    if present("appendix"){
      next()
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
      if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
      chapters(src("appendix"))
    }
    if bib{
      next()
      heading-title([REFERENCES],listed:true)
      render-bib(src("bibliography"),size:size,leading:leading,entry-spacing:leading,hanging-indent:36pt)
    }
    if named and present("biography"){
      set page(numbering:none,header:none,footer:none)
      next()
      heading-title([Curriculum Vitae],listed:true)
      set heading(numbering:none,outlined:false)
      src("biography")
    }
  }
}
