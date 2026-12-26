#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let blind=m("is_blind",d:false)
  let named=not blind
  let who=if named{m("authors",d:()).at(0,default:(:)).at("name",default:"")}else{""}
  let selection=m("degree",d:"Doctor of Philosophy")
  let degree=if selection.starts-with("Other"){m("other_degree")}else{selection}
  let work=if selection.starts-with("Master") or selection=="Other master's degree"{"thesis"}else{"dissertation"}
  let major=m("major")
  let year=m("graduation_year")
  let chairs=if named{m("major_professors").split(regex(";\\s*")).filter(has)}else{()}
  let members=if named{m("committee").split(regex(";\\s*")).filter(has)}else{()}
  let lead=15.6pt
  let lh=27.6pt
  let seq(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
  let continuation=(page,last)=>if page>0{context{
    let f=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if f!=none{
      block(width:100%,align(left,[#f.supplement #numbering(f.numbering,..f.counter.at(f.location())). Continued]))
      v(5pt)
    }
  }}
  show:oni-academic-defaults.with(continued:continuation,table-align:left)
  show:oni-figures.with(layout:p=>{
    set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
    p.words
    if p.above{
      block(width:100%,sticky:true,above:0pt,below:0pt,align(left,p.captions))
      v(5pt)
      block(width:100%,above:0pt,below:0pt,align(left,p.body))
    }else{
      align(center,p.body)
      block(width:100%,above:6pt,align(left,p.captions))
    }
    if p.note!=none{block(above:5pt,align(left,text(size:10pt,p.note)))}
    p.footnotes
  })
  set document(title:if has(m("title")){m("title")}else{"Thesis"},author:if has(who){(who,)}else{()})
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,header-ascent:24pt)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  let fresh()=pagebreak(weak:true)
  {
    set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
    align(center,{
      if has(m("title")){v(12pt);strong(m("title"))}
      if has(who){
        v(27pt)
        [by]
        v(27pt)
        strong(who)
        if has(m("record_name")){linebreak();[(#m("record_name"))]}
      }
      v(35pt)
      block([A #work submitted to the graduate faculty])
      v(12pt)
      block([in partial fulfillment of the requirements for the degree of])
      if has(degree){v(12pt);block(upper(degree))}
      if has(major){
        v(27pt)
        block([#(if m("co_majors",d:false){"Co-majors"}else{"Major"}): #major])
      }
      if chairs.len()+members.len()>0{
        v(27pt)
        [Academic Plan Committee:]
        for c in chairs{
          linebreak()
          [#c, #(if chairs.len()>1{"Co-major Professor"}else{"Major Professor"})]
        }
        for c in members{linebreak();c}
      }
      v(1fr)
      if has(who){
        block(width:100%,{
          set par(leading:1.8pt,first-line-indent:0pt,justify:false)
          [The student author, whose presentation of the scholarship herein was approved by the academic plan committee, is solely responsible for the content of this #work. The Graduate College will ensure this #work is globally accessible and will not permit alterations after a degree is conferred.]
        })
        v(20pt)
      }
      [Iowa State University]
      linebreak()
      [Ames, Iowa]
      if has(year){linebreak();year}
      if has(who) and has(year){
        v(18pt)
        [Copyright © #(if has(m("record_name")){m("record_name")}else{who}), #year. All rights reserved.]
      }
    })
  }
  let present=("body","abstract","dedication","preface","acknowledgements","nomenclature","bibliography","appendix").any(k=>has(s(k)))
  let section-title(label,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:set text(weight:"bold",size:12pt)
    show heading:set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set align(center)
    heading(label)
  }
  let top-folio(style)=context align(center,counter(page).display(style))
  if present{
    set page(numbering:"i",header:top-folio("i"),footer:none)
    fresh()
    if named and has(s("dedication")){section-title([DEDICATION],listed:false);s("dedication");fresh()}
    if has(s("preface")){section-title([PREFACE],listed:false);s("preface");fresh()}
    let toc=seq(s("body")).any(x=>x!=none and x.func() in (heading,figure)) or ("abstract","bibliography","appendix","nomenclature","acknowledgements").any(k=>has(s(k)))
    if toc{
      section-title([TABLE OF CONTENTS],listed:false)
      {
        set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
        align(right,[Page])
        show outline.entry:set text(weight:"regular",style:"normal")
        show outline.entry.where(level:1):set block(above:12pt,below:1.8pt)
        show outline.entry.where(level:1):it=>link(it.element.location(),it.indented(upper(it.prefix()),[#upper(it.body()) #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
        outline(title:none,depth:5,target:heading.where(outlined:true),indent:12pt)
      }
      fresh()
    }
    context{
      for (kind,label) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
        if query(figure.where(kind:kind,outlined:true)).len()>0{
          section-title(label)
          {
            set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
            align(right,[Page])
            show outline.entry:set text(weight:"regular",style:"normal")
            show outline.entry:set block(above:1.8pt,below:12pt)
            show outline.entry:it=>link(it.element.location(),it.indented([#it.prefix().],[#it.body() #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
            outline(title:none,target:figure.where(kind:kind,outlined:true))
          }
          fresh()
        }
      }
    }
    if has(s("nomenclature")){section-title([NOMENCLATURE]);s("nomenclature");fresh()}
    if named and has(s("acknowledgements")){section-title([ACKNOWLEDGMENTS]);s("acknowledgements");fresh()}
    if has(s("abstract")){section-title([ABSTRACT]);s("abstract");fresh()}
    set page(numbering:"1",header:top-folio("1"),footer:none)
    counter(page).update(1)
    fresh()
    show heading:set text(size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show heading:set block(sticky:true,above:lead+lh/2,below:lead)
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set block(above:0pt,below:lead)
    show heading.where(level:2):set align(center)
    show heading.where(level:3):set align(left)
    show heading.where(level:4):set align(left)
    show heading.where(level:4):set text(style:"italic")
    show heading.where(level:5):set align(left)
    show heading.where(level:5):set text(weight:"regular",style:"italic")
    show figure:set block(above:lead,below:lead)
    show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    show figure.caption:set align(left)
    set figure.caption(separator:[. ])
    set table(inset:(x:5pt,y:4pt),align:left+top)
    show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    show footnote.entry:set text(size:12pt)
    show quote.where(block:true):set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    if has(s("body")){
      set heading(numbering:(..n)=>if n.pos().len()==1{[CHAPTER #n.pos().first().]}else{numbering("1.1",..n.pos())},outlined:true)
      counter(heading).update(0)
      show heading.where(level:1):it=>{fresh();upper(it)}
      s("body")
    }
    if has(s("bibliography")){
      fresh()
      section-title([REFERENCES])
      render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")){
      fresh()
      let n=seq(s("appendix")).filter(x=>x!=none and x.func()==heading and x.fields().at("depth",default:1)==1).len()
      set heading(numbering:(..v)=>if v.pos().len()==1{
        if n < 2{[APPENDIX.]}else{[APPENDIX #numbering("A",v.pos().first()).]}
      }else{numbering("A.1",..v.pos())},supplement:[Appendix],outlined:true)
      counter(heading).update(0)
      show heading.where(level:1):it=>{fresh();upper(it)}
      s("appendix")
    }
  }
}
