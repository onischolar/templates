#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let degree=if m("degree",d:"Doctor of Philosophy")!="Doctor of Philosophy" and has(m("degree_title")){m("degree_title")}else{m("degree",d:"Doctor of Philosophy")}
  let sz=int(m("body_size",d:"11"))*1pt
  let lineheight=if m("spacing",d:"1.5")=="2"{sz*2}else{sz*1.5}
  let lead=lineheight - sz
  let fontfamily=if m("font_family",d:"sans")=="serif"{latin-serif}else{latin-sans}
  let joint=m("joint_mode",d:"no")
  set document(title:m("title"),author:names)
  set text(font:fontfamily,size:sz,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:38mm,right:19mm,top:19mm,bottom:19mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  let latrobe()={
    if has(m("school")){m("school");parbreak()}
    [La Trobe University]
    parbreak()
    [Victoria, Australia]
  }
  let partner()={
    if has(m("partner_school")){m("partner_school");parbreak()}
    if has(m("partner_university")){m("partner_university");parbreak()}
    if has(m("partner_country")){m("partner_country")}
  }
  let cover(partner_first:false)=align(center,{
    set text(font:latin-sans,size:12pt)
    set par(leading:5pt,spacing:5pt)
    v(.7fr)
    if has(m("title")){block(width:100%,m("title"))}
    v(.9fr)
    if names.len()>0{
      [Submitted by]
      v(.4fr)
      names.join(", ")
    }
    if named and has(m("qualifications")){
      v(.4fr)
      for item in str(m("qualifications")).split("; "){
        item
        parbreak()
      }
    }
    v(1fr)
    if joint!="no"{[A thesis jointly submitted in total fulfilment]}
    else if m("partial",d:"no")=="yes"{[A thesis submitted in partial fulfilment]}
    else{[A thesis submitted in total fulfilment]}
    parbreak()
    [of the requirements for the degree of]
    parbreak()
    degree
    v(.9fr)
    if partner_first and joint!="no"{partner();v(.25fr);latrobe()}
    else{latrobe();if joint!="no"{v(.25fr);partner()}}
    v(.65fr)
    if has(m("submission_date")){m("submission_date")}
    v(.3fr)
  })
  cover(partner_first:joint=="host")
  if joint!="no" and has(m("partner_university")) and (has(s("body")) or has(s("abstract"))){
    fresh()
    cover(partner_first:joint=="home")
  }
  fresh()
  set page(numbering:"i",number-align:center+bottom)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",it.body))
    heading(x)
  }
  let front(x,body)=if has(body){fresh();front-title(x);body}
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((table,[List of Tables]),(image,[List of Figures and Illustrations])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Symbols and Abbreviations],s("abbreviations"))
  front([Abstract],s("abstract"))
  if named and names.len()>0 and (has(s("body")) or has(s("abstract"))){
    fresh()
    front-title([Statement of Authorship])
    [Except where reference is made in the text of the thesis, this thesis contains no material published elsewhere or extracted in whole or in part from a thesis accepted for the award of any other degree or diploma. No other person’s work has been used without due acknowledgement in the main text of the thesis. The thesis has not been submitted for the award of any other degree or diploma in any other tertiary institution.]
    if has(s("authorship-contributions")){parbreak();s("authorship-contributions")}
    v(1em)
    names.join(", ")
    if has(m("signature_date")){parbreak();m("signature_date")}
  }
  if named and (m("rtp",d:"no")=="yes" or m("scholarship",d:"none")!="none" or has(s("financial-support"))){
    fresh()
    front-title([Acknowledgement of Financial Support])
    if m("rtp",d:"no")=="yes"{
      [This research was supported by the Commonwealth through an Australian Government Research Training Program Scholarship [DOI: #link("https://doi.org/10.82133/C42F-K220")].]
      parbreak()
    }
    if m("scholarship",d:"none")=="graduate"{[This research was supported by a La Trobe University Graduate Research Scholarship.]}
    if m("scholarship",d:"none")=="fees"{[This research was supported by a La Trobe University Full Fee Research Scholarship.]}
    if m("scholarship",d:"none")=="industry" and has(m("industry_partner")){[This research was supported by a La Trobe University and #m("industry_partner") Industry Scholarship.]}
    if has(s("financial-support")){parbreak();s("financial-support")}
  }
  if named{front([Acknowledgements],s("acknowledgements"))}
  front([Additional Declarations],s("additional-declarations"))
  front([COVID-19 Impact Statement],s("covid-impact"))
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    counter(page).update(1)
    counter(heading).update(0)
    set par(spacing: lead + sz*0.5)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead + sz,below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",it))
    }
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:2):set block(above:calc.max(0pt,lineheight - 14pt) + sz)
    show heading.where(level:3):set text(size:sz,weight:"bold")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:11pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    if has(s("body")){s("body")}
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
    if has(s("bibliography")){
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("index")){heading(numbering:none,[Index]);s("index")}
    if has(s("supplementary")){heading(numbering:none,[Supplementary Material]);s("supplementary")}
  }
}
