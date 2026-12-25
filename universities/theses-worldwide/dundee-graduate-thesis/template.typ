#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"") = {
    let x=meta.at(k,default:d)
    if x==none { d } else { x }
  }
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named {m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let degree=m("degree",d:"Doctor of Philosophy")
  if degree=="Other" {degree=m("other_degree")}
  let lead=6pt
  let fonts=if m("font_family",d:"Times New Roman")=="Arial" {("Arial",)+latin-sans}else{latin-serif}
  set document(title:m("title"),author:names)
  set text(font:fonts,size:12pt,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:40mm,right:20mm,top:20mm,bottom:20mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  align(center,{
    v(1fr)
    if has(m("title")) {block(width:100%,text(weight:"bold",m("title")))}
    v(.5fr)
    if names.len()>0 {names.join(", ")}
    v(1fr)
    align(right,{
      if has(degree) { degree;parbreak()}
      [University of Dundee]
      if has(m("award_date")) {parbreak();m("award_date")}
    })
  })
  fresh()
  set page(numbering:"i",number-align:center+top)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:12pt,weight:"bold",it.body))
    heading(x)
  }
  let front(x,body)=if has(body) {fresh();front-title(x);body}
  context if query(heading.where(outlined:true)).len()>0 {
    fresh()
    front-title([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,title) in ((table,[List of Tables]),(image,[List of Figures])) {
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption != none) {
      fresh()
      front-title(title)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  if named {
    front([Acknowledgements],s("acknowledgements"))
    if names.len()>0 and (has(s("body")) or has(s("abstract")) or has(m("candidate_date"))) {
      fresh()
      front-title([Candidate's Declaration])
      [I, #names.join(", "), declare that I am the author of this thesis; that the work of which this thesis is a record is my own, unless otherwise stated; that I have consulted all references cited herein; and that this thesis has not been previously accepted for a higher degree at this or any other university.]
      if has(s("contribution")) {parbreak();s("contribution")}
      v(1em)
      [Signature of candidate:]
      parbreak()
      [Date: #m("candidate_date")]
      fresh()
      front-title([Supervisor's Declaration])
      if has(m("supervisor")) {
        [I, #m("supervisor"), declare that the candidate has fulfilled the requirements appropriate for the degree of #degree at the University of Dundee, and that the candidate is qualified to submit this thesis in application for the degree of #degree.]
      }
      v(1em)
      [Signature of supervisor:]
      parbreak()
      [Date: #m("supervisor_date")]
      fresh()
      front-title([Electronic Publication of Thesis])
      [I grant permission to the University of Dundee Library to make this thesis available online; for its use in accordance with the assigned licence and University regulations; and understand that copyright will not be affected thereby. I understand that in making this thesis available online, a copy of the work will be electronically accessible for the purposes of personal use or research, and any other rights granted by the licence, after any requested embargo period has ended.]
      parbreak()
      [I have obtained all necessary third-party copyright permission required for the electronic publication of this thesis, or where such permission has not been obtained, I have or will provide the Library with an abridged version of the thesis or have requested an appropriate embargo to do so.]
      parbreak()
      [I declare that the Library has the right to update the electronic format of the thesis as required to ensure its long-term preservation and continued access.]
      v(1em)
      [Signature of candidate:]
      parbreak()
      [Date: #m("publication_date")]
      if has(s("research-declaration")) {
        fresh()
        front-title([Research Data])
        s("research-declaration")
        v(1em)
        [Signature of candidate:]
        parbreak()
        [Signature of supervisor:]
        parbreak()
        [Date: #m("data_date")]
      }
    }
  }
  front([Data Access Statement],s("data-access"))
  front([Summary],s("abstract"))
  front([List of Abbreviations],s("abbreviations"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    fresh()
    set page(numbering:"1")
    counter(page).update(1)
    fresh()
    counter(heading).update(0)
    set par(spacing: lead + 12pt*0.5)
    set heading(numbering:"1.1")
    show heading:set text(size:12pt,weight:"bold")
    show heading:set block(sticky:true,above:lead + 12pt,below:lead)
    show heading.where(level:1): it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,it)
    }
    show heading.where(level:4):set text(style:"italic")
    show quote.where(block:true):set par(leading:0pt,spacing:0pt)
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:10pt)
    show figure.caption:set par(leading:5pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:10pt)
    show table.cell:set par(leading:5pt,spacing:5pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    if has(s("body")) {s("body")}
    if has(s("bibliography")) {
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
  }
}
