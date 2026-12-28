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
  let side=if get("margin")=="wide"{1.25in}else{1in}
  let pagem=(left:side,right:side,top:1in,bottom:1in)
  set page(paper:"us-letter",margin:pagem,numbering:none)
  align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    v(2*pitch)
    context {
      let title=upper(meta.title)
      let height=measure(block(width:8.5in - 2*side, title)).height
      block(width:100%,height:calc.max(6*pitch - 2.4pt,height),above:0pt,below:0pt,align(top+center,title))
    }
    [A #kind]
    if has(get("department")){parbreak();[Submitted to #get("department")]}
    else{parbreak();[Submitted to the Faculty]}
    v(3*pitch)
    [Duquesne University]
    v(pitch)
    if has(get("degree")){
      [In partial fulfillment of the requirements for]
      parbreak()
      [the degree of #get("degree")]
    }
    if has(name){v(pitch);[By];parbreak();name}
    if has(get("date")){v(pitch);get("date")}
  }))
  if work{
    pagebreak(weak:true)
    if get("copyright_mode")!="none" and ((has(name) and has(get("copyright_year"))) or has(at("copyright"))){
      v(6.5in + pitch)
      align(center,block(width:100%,{
        set par(first-line-indent:0pt)
        if has(name) and has(get("copyright_year")){[Copyright by];parbreak();name;v(pitch);get("copyright_year")}
        if has(at("copyright")){parbreak();at("copyright")}
      }))
      pagebreak(weak:true)
    }else{
      // The university explicitly requires a counted blank copyright page.
      box(width:1pt,height:1pt)
      pagebreak()
    }
    counter(page).update(3)
    set page(numbering:"i",footer:context align(center,counter(page).display("i")))
    {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      v(2*pitch)
      context{
        let title=upper(meta.title)
        let height=measure(block(width:8.5in - 2*side,title)).height
        block(width:100%,height:calc.max(5*pitch - 2.4pt,height),above:0pt,below:0pt,align(top+center,title))
      }
      if has(name){align(center,[By]);align(center,name)}
      if has(get("approval_date")){align(center,[Approved #get("approval_date")])}
      let sig(n,t)=block(width:100%,{
        set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
        v(30pt)
        line(length:100%,stroke:.5pt)
        if has(n){for part in n.split("|"){part;parbreak()}}
        if has(t){t}
      })
      let members=if has(get("committee")){get("committee").split(";").map(str.trim).filter(has)}else{()}
      grid(columns:(1fr,1fr),column-gutter:20pt,row-gutter:34pt,
        sig(get("advisor"),[(Committee Chair)]),
        sig(members.at(0,default:""),[(Committee Member)]),
        sig(members.at(1,default:""),[(Committee Member)]),
        sig(members.at(2,default:""),[(Committee Member)]),
        sig(get("dean"),[Dean]),
        sig(get("department_head"),[Department Chair]))
      if members.len()>3{for n in members.slice(3){sig(n,[(Committee Member)])}}
    }
    if has(at("abstract")){
      front([ABSTRACT],{
        align(center,block(width:100%,{
          set par(first-line-indent:0pt)
          upper(meta.title)
          if has(name){v(pitch);[By];parbreak();name}
          if has(get("date")){parbreak();get("date")}
        }))
        if has(get("advisor")){v(15.6pt);block(width:100%,[#kind supervised by #get("advisor").split("|").first()])}
        at("abstract")
      })
    }
    if has(at("dedication")){front([DEDICATION],at("dedication"))}
    if has(at("acknowledgements")){front([ACKNOWLEDGMENT],at("acknowledgements"))}
    context{
      if query(heading.where(outlined:true)).len()>0{front([TABLE OF CONTENTS],{
        set par(first-line-indent:0pt)
        show outline.entry.where(level:1):set block(above:15.6pt,below:0pt)
        outline(title:none,depth:5,indent:.35in)
      },listed:false)}
      for (t,k) in (([LIST OF TABLES],table),([LIST OF FIGURES],image)){
        if query(figure.where(kind:k)).len()>=5{front(t,{set par(first-line-indent:0pt);outline(title:none,target:figure.where(kind:k))})}
      }
    }
    if has(at("abbreviations")){front([LIST OF ABBREVIATIONS],at("abbreviations"))}
    if has(at("introduction")){front([INTRODUCTION],at("introduction"))}
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",footer:context align(center,counter(page).display("1")))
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
