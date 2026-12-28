#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let selected=m("degree",d:"Doctor of Philosophy")
  let degree=if selected=="Other degree" and has(m("degree_title")){m("degree_title")}else{selected}
  let doctoral=selected=="Doctor of Philosophy" or (selected=="Other degree" and m("degree_level",d:"doctoral")=="doctoral")
  let work=if doctoral{"DISSERTATION"}else{"THESIS"}
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let author=upper(names.join(", "))
  let date=m("graduation_date")
  let year=if has(date){str(date).split(" ").last()}else{""}
  let margin=float(m("margin_size",d:"1"))*1in
  let body-font=if m("font_family",d:"serif")=="sans"{latin-sans}else{latin-serif}
  set document(title:m("title"),author:names)
  set text(font:body-font,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:margin,numbering:none,header-ascent:margin - 46pt,footer-descent:30%)
  set par(leading:15.6pt,spacing:15.6pt,justify:true,first-line-indent:.5in)
  let fresh()=pagebreak(weak:true)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:12pt,align(center,text(weight:"bold",upper(it.body))))
    heading(x)
  }
  align(center,{
    set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
    if has(m("title")){
      block(width:100%,{
        set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
        text(weight:"bold",upper(m("title")))
      })
    }
    if names.len()>0{[by];parbreak();strong(author);parbreak()}
    strong(work)
    parbreak()
    [Submitted to the Graduate School]
    parbreak()
    [of Wayne State University,]
    parbreak()
    [Detroit, Michigan]
    parbreak()
    [in partial fulfillment of the requirements]
    parbreak()
    [for the degree of]
    parbreak()
    strong(upper(degree))
    if has(year){parbreak();year}
    if named and names.len()>0{
      align(right,block(width:3.35in,{
        set align(left)
        if has(m("major")){[MAJOR: #upper(m("major"))#if has(m("specialization")){[ (#m("specialization"))]}]}
        if m("signature_lines",d:"yes")=="yes"{
          parbreak()
          [Approved By:]
          v(20pt)
          line(length:100%,stroke:.5pt)
          grid(columns:(1fr,auto),[Advisor],[Date])
          if doctoral{for _ in range(4){v(18pt);line(length:100%,stroke:.5pt)}}
        }
      }))
    }
  })
  if named and (has(s("copyright")) or (m("copyright",d:"no")=="yes" and names.len()>0)){
    fresh()
    align(center,{
      v(1fr)
      if has(s("copyright")){s("copyright")}else{
        set par(first-line-indent:0pt)
        strong([© COPYRIGHT BY])
        parbreak()
        strong(author)
        if has(year){parbreak();strong(year)}
        parbreak()
        strong([All Rights Reserved])
      }
      v(1fr)
    })
  }
  fresh()
  set page(numbering:"i",number-align:center+bottom)
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")){counter(page).update(2)}
  let front(x,body)=if has(body){fresh();front-title(x);body}
  if named{
    front([Dedication],s("dedication"))
    front([Acknowledgments],s("acknowledgements"))
    front([Preface],s("preface"))
  }
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents],listed:false)
    set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((table,[List of Tables]),(image,[List of Figures])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      set par(leading:0pt,spacing:12pt,first-line-indent:0pt,justify:false)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Abbreviations],s("abbreviations"))
  fresh()
  set page(numbering:"1",number-align:center+top)
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or has(s("abstract")) or has(s("vita")){
    counter(page).update(1)
    fresh()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{"Chapter "+str(ns.pos().first())}else{numbering("1.1",..ns.pos())})
    show heading:set block(sticky:true,above:12pt,below:12pt)
    show heading.where(level:1):it=>{
      block(width:100%,sticky:true,above:0pt,below:12pt,align(left,text(weight:"bold",upper(it))))
    }
    show heading.where(level:2):set text(weight:"bold")
    show heading.where(level:3):set text(weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set par(leading:0pt,spacing:0pt,first-line-indent:0pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
    show footnote.entry:set par(leading:1.53pt,spacing:1.53pt,first-line-indent:0pt)
    show quote.where(block:true):set par(leading:1.8pt,spacing:1.8pt)
    let seq(c)=if c.has("children"){c.children}else{(c,)}
    let major(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
    let flow(c)={for x in seq(c){if major(x){fresh()};x}}
    if has(s("body")){flow(s("body"))}
    if has(s("appendix")){
      fresh()
      counter(heading).update(0)
      let seq(c)=if c.has("children"){c.children}else{(c,)}
      let count=seq(s("appendix")).filter(x=>x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))).len()
      set heading(numbering:(..ns)=>if ns.pos().len()==1{if count<=1{"Appendix"}else{"Appendix "+numbering("A",ns.pos().first())}}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      show figure.where(kind:table):set figure(outlined:false)
      show figure.where(kind:image):set figure(outlined:false)
      show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:12pt,align(center,text(weight:"bold",upper(it))))
      flow(s("appendix"))
    }
    if has(s("bibliography")){
      fresh()
      front-title([References])
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)
    }
    if has(s("abstract")){
      fresh()
      front-title([Abstract])
      align(center,{
        set par(first-line-indent:0pt,justify:false)
        if has(m("title")){
          block(width:100%,{
            set par(leading:0pt,spacing:0pt)
            strong(upper(m("title")))
          })
        }
        if names.len()>0{[by];parbreak();strong(author)}
        if has(date){parbreak();strong([#date])}
      })
      if named and has(m("advisor")){[*Advisor:* #m("advisor")];parbreak()}
      if has(m("major")){[*Major:* #m("major")#if has(m("specialization")){[ (#m("specialization"))]}];parbreak()}
      [*Degree:* #degree]
      parbreak()
      s("abstract")
    }
    if named and has(s("vita")){
      fresh()
      front-title([Autobiographical Statement])
      s("vita")
    }
  }
}
