#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let selected=m("degree",d:"Doctor of Philosophy")
  let degree=if selected=="Other degree" and has(m("degree_title")){m("degree_title")}else{selected}
  let doctoral=selected=="Doctor of Philosophy" or (selected=="Other degree" and m("degree_level",d:"doctoral")=="doctoral")
  let work=if doctoral{"Dissertation"}else{"Thesis"}
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let science=m("discipline",d:"science")=="science"
  let capcase(x)=if m("heading_case",d:"headline")=="upper"{upper(x)}else{x}
  let chapter-figures=science and m("figure_numbering",d:"chapter")=="chapter"
  let appendix-mode=state("lsu-appendix-mode",false)
  let fig-num(n)=if chapter-figures{
    let ch=calc.max(1,counter(heading).get().first())
    if appendix-mode.get(){[#{numbering("A",ch)}.#n]}else{[#ch.#n]}
  }else{str(n)}
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(table cont’d.)]))})
  show: oni-figures
  let lead=if m("spacing",d:"2")=="1"{1.8pt}else{15.6pt}
  let body-font=if m("font_family",d:"serif")=="sans"{latin-sans}else{latin-serif}
  set document(title:m("title"),author:names)
  set text(font:body-font,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none,footer-descent:30%)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:.5in)
  let fresh()=pagebreak(weak:true)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:12pt,align(center,text(size:14pt,weight:"bold",capcase(it.body))))
    heading(x)
  }
  align(center,{
    set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
    if has(m("title")){text(size:16pt,weight:"bold",upper(m("title")))}
    v(1fr)
    [A #work]
    v(12pt)
    [Submitted to the Graduate Faculty of the#linebreak()Louisiana State University and#linebreak()Agricultural and Mechanical College#linebreak()in partial fulfillment of the#linebreak()requirements for the degree of#linebreak()#degree]
    if has(m("department")){
      v(12pt)
      [in]
      v(12pt)
      m("department")
    }
    v(1fr)
    if names.len()>0{
      [by]
      parbreak()
      names.join(", ")
      let prior=m("prior_degrees")
      if has(prior){for line in str(prior).split("\n"){parbreak();line}}
    }
    if has(m("graduation_date")){parbreak();[#m("graduation_date")]}
  })
  fresh()
  set page(numbering:"i",number-align:center+bottom)
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")){counter(page).update(2)}
  if named{
    if has(s("copyright")) or (has(m("copyright_year")) and names.len()>0){
      fresh()
      align(center,{v(1fr);if has(s("copyright")){s("copyright")}else{[© #m("copyright_year") #names.join(", ") #linebreak() All rights reserved]};v(1fr)})
    }
    if has(s("dedication")){fresh();align(center,{v(1fr);s("dedication");v(1fr)})}
    if has(s("epigraph")){fresh();align(center,{v(1fr);s("epigraph");v(1fr)})}
    if has(s("acknowledgements")){fresh();front-title([Acknowledgments]);s("acknowledgements")}
  }
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents],listed:false)
    set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
    show outline.entry.where(level:1):set block(above:12pt)
    outline(title:none,target:heading.where(outlined:true),depth:2,indent:.5in)
  }
  if m("discipline",d:"science")!="finearts"{
    context for (kind,label) in ((table,[List of Tables]),(image,[List of Figures])){
      if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
        fresh()
        front-title(label)
        set par(leading:0pt,spacing:12pt,first-line-indent:0pt)
        outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
      }
    }
  }else if m("mfa_layout",d:"woven")=="woven"{
    context if query(figure.where(kind:image,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title([List of Images])
      set par(leading:0pt,spacing:12pt,first-line-indent:0pt)
      outline(title:none,target:figure.where(kind:image,outlined:true),indent:0pt)
    }
  }
  if has(s("nomenclature")){fresh();front-title([Nomenclature]);s("nomenclature")}
  if has(s("abstract")){fresh();front-title([Abstract]);s("abstract")}
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or has(s("vita")){
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:if science{(..ns)=>if ns.pos().len()==1{"Chapter "+str(ns.pos().first())+"."}else{numbering("1.1.",..ns.pos())}}else{none})
    show heading:set block(sticky:true,above:12pt,below:12pt)
    show heading:set text(size:12pt,weight:"bold")
    show heading.where(level:1):it=>{
      fresh()
      if chapter-figures and it.numbering!=none{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
      }
      block(width:100%,sticky:true,above:0pt,below:12pt,align(center,text(size:14pt,it)))
    }
    show heading.where(level:3):set text(style:"italic")
    show figure.where(kind:table):set figure(numbering:fig-num)
    show figure.where(kind:image):set figure(numbering:fig-num)
    set figure(gap:6pt)
    show figure:set block(above:12pt,below:12pt)
    show figure.caption:set text(size:12pt,weight:"regular")
    show figure.caption:set par(leading:0pt,spacing:0pt,first-line-indent:0pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top,separator:[. ])
    show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
    show table.cell:set text(size:12pt,weight:"regular")
    show table.cell:set par(leading:0pt,spacing:0pt,first-line-indent:0pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
    show quote.where(block:true):set par(leading:0pt,spacing:0pt)
    if has(s("body")){s("body")}
    if has(s("exhibition")){heading(numbering:none,[Works in the Exhibition]);s("exhibition")}
    if has(s("appendix")){
      fresh()
      appendix-mode.update(true)
      counter(heading).update(0)
      let seq(c)=if c.has("children"){c.children}else{(c,)}
      let count=seq(s("appendix")).filter(x=>x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))).len()
      set heading(numbering:(..ns)=>if ns.pos().len()==1{if count<=1{"Appendix."}else{"Appendix "+numbering("A",ns.pos().first())+"."}}else{numbering("A.1.",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
    if has(s("bibliography")){heading(numbering:none,[List of References]);render-bib(s("bibliography"),size:12pt,leading:0pt,entry-spacing:12pt,hanging-indent:.5in)}
    if named and has(s("vita")){heading(numbering:none,[Vita]);s("vita")}
  }
}
