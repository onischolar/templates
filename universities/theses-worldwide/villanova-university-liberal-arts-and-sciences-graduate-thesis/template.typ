#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let work = ("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","abbreviations","endnotes").any(k => has(at(k)))
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  let phd=get("document_kind")=="dissertation"
  let kind=if phd{[Dissertation]}else{[Thesis]}
  let sz=12pt
  let pitch=27.6pt
  let work=("body","abstract","dedication","acknowledgements","preface","introduction","appendix","bibliography","bib_manual","vita","copyright","abbreviations","glossary","index").any(k=>has(at(k)))
  set text(font:("Times New Roman",)+latin-serif,lang:"en",size:sz,top-edge:1em,bottom-edge:0pt)
  set par(leading:pitch - sz,spacing:pitch - sz,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:sz,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:31.2pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set figure(gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
  let front(t,b,listed:true)={
    pagebreak(weak:true)
    heading(level:1,numbering:none,outlined:listed,t)
    b
  }
  let refs()=front(if has(get("reference_title")){get("reference_title")}else{[REFERENCES]},{
    if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:3pt,entry-spacing:15.6pt)}else{at("bib_manual")}
  })
  let printed=get("submission")=="bound"
  let margins=(left:1.5in,right:1in,top:1in,bottom:1in)
  set page(paper:"us-letter",margin:margins,numbering:none)
  align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    v(1.7in)
    upper(meta.title)
    v(1fr)
    [A #kind Presented to the Faculty of]
    parbreak()
    if has(get("department")){[the Department of #get("department")];parbreak()}
    [Villanova University]
    v(1fr)
    if has(get("degree")){
      [In Partial Fulfillment of the]
      parbreak()
      [Requirements for the Degree of]
      parbreak();get("degree")
    }
    if has(get("program")){parbreak();[in #get("program")]}
    v(1fr)
    if has(name){[by];parbreak();name}
    if has(get("date")){parbreak();get("date")}
    if has(get("advisor")){v(pitch);[Under the Direction of];parbreak();get("advisor")}
  }))
  if work{
    pagebreak(weak:true)
    counter(page).update(2)
    set page(numbering:"i",footer:context align(center,counter(page).display("i")))
    if printed{
      heading(level:1,numbering:none,outlined:false,[APPROVAL FORM])
      {
        set par(first-line-indent:0pt,leading:5pt,spacing:6pt)
        if has(name){[Student Full Name: #name];parbreak()}
        if has(get("department")){[Department: #get("department")];parbreak()}
        [Full Title of #kind: #meta.title]
        v(18pt)
        let sign(t,n)=block(width:100%,{
          v(30pt)
          grid(columns:(3fr,1fr),column-gutter:18pt,align:left,
            line(length:100%,stroke:.5pt),line(length:100%,stroke:.5pt),
            [#t #if has(n){[(#n)]}],[Date])
        })
        sign([Faculty Advisor],get("advisor"))
        sign([Chairperson of Department],get("department_head"))
        sign([Dean Graduate Studies],get("dean"))
        sign([Student Signature],name)
        if has(get("approval_date")){v(15pt);[Date Submitted: #get("approval_date")]}
      }
    }
    if has(at("copyright")){pagebreak(weak:true);align(center,block(width:100%,at("copyright")))}
    if has(at("dedication")){front([DEDICATION],at("dedication"))}
    if has(at("acknowledgements")){front([ACKNOWLEDGMENTS],at("acknowledgements"))}
    if has(at("preface")){front([PREFACE],at("preface"))}
    context {
      if query(heading.where(outlined:true)).len()>0{front([TABLE OF CONTENTS],{
        set par(first-line-indent:0pt)
        show outline.entry.where(level:1):set block(above:15.6pt,below:0pt)
        outline(title:none,depth:5,indent:.35in)
      },listed:false)}
      for (t,k) in (([LIST OF TABLES],table),([LIST OF FIGURES],image)){
        if query(figure.where(kind:k)).len()>0{front(t,{set par(first-line-indent:0pt);outline(title:none,target:figure.where(kind:k))})}
      }
    }
    if has(at("abbreviations")){front([LIST OF ABBREVIATIONS],at("abbreviations"))}
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",footer:context align(center,counter(page).display("1")))
    if has(at("abstract")){front([ABSTRACT],at("abstract"))}
    counter(heading).update(0)
    set heading(numbering:"1.1",outlined:true)
    show heading.where(level:1):h=>{pagebreak(weak:true);h}
    at("body")
    if has(at("bibliography")) or has(at("bib_manual")){refs()}
    if has(at("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1")
      show heading.where(level:1):set heading(numbering:n=>[APPENDIX #numbering("A",n)],supplement:[Appendix])
      let raw=at("appendix")
      let children=if raw.has("children"){raw.children}else{(raw,)}
      if not children.any(x=>x.func()==heading and x.depth==1){
        heading(level:1,numbering:none,supplement:[Appendix],[APPENDIX])
      }
      raw
    }
    if has(at("vita")){front([VITA],at("vita"))}
  }
}
