#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:[])
  let p(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ])
  let dash(x)=if has(x){x}else{[–]}
  let named=not meta.is_blind
  let author=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let kind=p("degree_type",default:"master-dissertation")
  let dissertation=kind in ("master-dissertation","doctoral-dissertation")
  let doctoral=kind in ("doctoral-dissertation","doctoral-thesis")
  let work=if dissertation{"Dissertation"}else{"Thesis"}
  let fulfil=if dissertation{"Partial Fulfilment"}else{"Fulfilment"}
  let degree=if has(p("degree_name")){p("degree_name")}else if doctoral{"Doctor of Philosophy"}else{"Master of Science"}
  let short=if has(p("short_degree")){p("short_degree")}else if doctoral{"PhD"}else{"M.Sc."}
  let lead=6pt
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set text(font:latin-serif,lang:"en",region:"GB",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead+10pt,justify:true)
  set page(paper:"a4",margin:(left:40mm,right:25mm,top:40mm,bottom:25mm),numbering:none)
  let centered(body,size:12pt,weight:"bold")=block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(center,text(size:size,weight:weight,body))
  })
  let title()={
    centered(upper(meta.title),size:14pt)
    if has(p("subtitle")){v(10pt);centered(p("subtitle"))}
  }
  title()
  v(1fr)
  centered(dash(author))
  v(1fr)
  centered([#short #work #linebreak() University of Dar es Salaam #linebreak() #dash(p("date"))])
  pagebreak()
  title()
  v(1fr)
  centered([By])
  centered(dash(author))
  v(1fr)
  centered([A #work Submitted in #fulfil of the Requirements for the Degree of #degree of the University of Dar es Salaam])
  v(1fr)
  centered([University of Dar es Salaam #linebreak() #dash(p("date"))])
  pagebreak()
  counter(page).update(1)
  set page(numbering:"i",header:context align(center,text(size:12pt,counter(page).display("i"))),header-ascent:50%,footer:none)
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set align(center)
  show heading:set block(sticky:true,above:0pt,below:lead+12pt)
  let section(title,body,listed:true)={
    pagebreak(weak:true)
    heading(level:1,numbering:none,outlined:listed,title)
    body
  }
  let sig(name)=block(width:100%,{
    set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
    line(length:58mm,stroke:.5pt)
    dash(name)
    parbreak()
    [(Supervisor)]
    parbreak()
    [Date: #line(length:35mm,stroke:.5pt)]
  })
  if named{
    section("CERTIFICATION",{
      set par(leading:12pt,spacing:12pt,justify:true)
      let stage=if p("submission_stage",default:"examination")=="acceptance"{"acceptance"}else{"examination"}
      if has(s("certification")){s("certification")}else{
        [The undersigned certify that they have read and hereby recommend for #stage by the University of Dar es Salaam a #lower(work) titled: #emph(meta.title)#if has(p("subtitle")){[, #emph(p("subtitle"))]}, in #lower(fulfil) of the requirements for the degree of #degree of the University of Dar es Salaam.]
      }
      v(38pt)
      sig(p("supervisor"))
      if has(p("supervisor_2")){v(28pt);sig(p("supervisor_2"))}
    })
    section([DECLARATION#linebreak()AND#linebreak()COPYRIGHT],{
      set par(leading:12pt,spacing:12pt,justify:true)
      if has(s("declaration")){s("declaration")}else{
        [I, #strong(dash(author)), declare that this #lower(work) is my own original work and that it has not been presented and will not be presented to any other University for a similar or any other degree award.]
      }
      v(48pt)
      [Signature #line(length:58mm,stroke:.5pt)]
      v(58pt)
      if has(s("copyright")){s("copyright")}else{
        [This #lower(work) is copyright material protected under the Berne Convention, the Copyright and Neighbouring Rights Act of 1999 and other international and national enactments, in that behalf, on intellectual property. It may not be reproduced by any means, in full or in part, except for short extracts in fair dealing; for research or private study, critical scholarly review or discourse with an acknowledgement, without the written permission of the Directorate of Postgraduate Studies, on behalf of both the author and the University of Dar es Salaam.]
      }
    })
  }
  if named and has(s("acknowledgements")){section("ACKNOWLEDGEMENTS",s("acknowledgements"))}
  if named and has(s("dedication")){section("DEDICATION",s("dedication"))}
  if has(s("abbreviations")){section("LIST OF ABBREVIATIONS",s("abbreviations"))}
  if has(s("abstract")){section("ABSTRACT",s("abstract"))}
  if has(s("abstract-sw")){
    section("IKISIRI",{set text(lang:"sw");s("abstract-sw")})
  }
  let words=("ONE","TWO","THREE","FOUR","FIVE","SIX","SEVEN","EIGHT","NINE","TEN","ELEVEN","TWELVE","THIRTEEN","FOURTEEN","FIFTEEN","SIXTEEN","SEVENTEEN","EIGHTEEN","NINETEEN","TWENTY")
  let chap(n)=[CHAPTER #if n<=words.len(){words.at(n - 1)}else{str(n)}]
  let hn(..ns)={
    let n=ns.pos()
    if n.len()==1{[#chap(n.first())#linebreak()]}
    else{numbering("1.1",..n)}
  }
  set heading(numbering:hn)
  show heading.where(level:1,numbering:hn):h=>upper(h)
  pagebreak(weak:true)
  heading(numbering:none,outlined:true)[TABLE OF CONTENTS]
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead+4pt,justify:false)
    block(width:100%,align(right,strong([Page])))
    v(8pt)
    show outline.entry:e=>{
      let h=e.element
      if h.func()==heading and h.numbering==hn and h.level==1{
        link(h.location(),e.indented([#strong(chap(counter(heading).at(h.location()).first())):],[#strong(upper(e.body())) #box(width:1fr,e.fill) #e.page()]))
      }else if h.func()==heading and h.numbering==none{
        let name=if h.body==[DECLARATION#linebreak()AND#linebreak()COPYRIGHT]{[Declaration and Copyright]}else{h.body}
        link(h.location(),e.indented([],[#name #box(width:1fr,e.fill) #e.page()]))
      }else{e}
    }
    outline(title:none,depth:4,indent:13pt)
  }
  let selector-root=<udsm-text-start>
  let listing(title,target)=context if query(target).len()>0{
    section(title,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead+4pt,justify:false)
      block(width:100%,align(right,strong([Page])))
      v(8pt)
      outline(title:none,target:target)
    })
  }
  listing("LIST OF TABLES",selector(figure.where(kind:table,outlined:true)).after(selector-root))
  listing("LIST OF FIGURES",selector(figure.where(kind:image,outlined:true)).after(selector-root))
  if has(s("accompanying-material")){section("LIST OF ACCOMPANYING MATERIAL",s("accompanying-material"))}
  pagebreak(weak:true)
  counter(page).update(1)
  set page(numbering:"1",header:context align(center,text(size:12pt,counter(page).display("1"))))
  [#metadata(none)<udsm-text-start>]
  show heading:set text(size:12pt,weight:"bold")
  show heading:set align(left)
  show heading:set block(sticky:true,above:lead+6pt,below:lead+6pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:0pt,below:lead+12pt)
  show figure.where(kind:image):set figure(numbering:"1",supplement:[Figure])
  show figure.where(kind:table):set figure(numbering:"1",supplement:[Table])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set math.equation(numbering:"(1)",supplement:none)
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading{
      if e.numbering==none{link(it.target,e.body)}
      else if e.level==1 and e.numbering==hn{link(it.target,chap(counter(heading).at(e.location()).first()))}
      else{it}
    }else if e!=none and e.func()==math.equation{
      link(it.target,numbering(e.numbering,..counter(math.equation).at(e.location())))
    }else{it}
  }
  counter(heading).update(0)
  {
    show heading.where(level:1,numbering:hn):h=>{pagebreak(weak:true);h}
    s("body")
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    section("REFERENCES",render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead+10pt,hanging-indent:15pt))
  }
  if has(s("appendix")){
    section("APPENDICES",{
      counter(heading).update(0)
      let ap(..ns)={
        let nn=ns.pos()
        if nn.len()==1{[Appendix #numbering("A",nn.first())]}else{numbering("A.1",..nn)}
      }
      set heading(numbering:ap)
      s("appendix")
    })
  }
}
