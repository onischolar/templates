#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let fund=if meta.is_blind{""}else{meta.at("funding",default:"")}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:.75in,columns:2,numbering:none,header:none,footer:none)
  set columns(gutter:14.4pt)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:.8em,bottom-edge:-.2em)
  set par(justify:true,first-line-indent:(amount:14.4pt,all:true),leading:1pt,spacing:7pt)
  set heading(numbering:(..n)=>numbering(("I.","A.","1)","a)","i)").at(calc.min(n.pos().len(),5)-1),n.pos().last()))
  show heading.where(level:1):h=>context {
    let n=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location())) ]}
    block(width:100%,above:12pt,below:4pt,sticky:true,align(center,text(size:10pt,weight:"regular",smallcaps(n+h.body))))
  }
  show heading.where(level:2):h=>context {
    let n=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location())) ]}
    block(width:100%,above:8pt,below:4pt,sticky:true,text(size:10pt,weight:"regular",style:"italic",n+h.body))
  }
  show heading.where(level:3):set text(size:10pt,style:"italic")
  show heading.where(level:4):set text(size:10pt,style:"italic")
  show heading.where(level:5):set text(size:10pt,style:"italic")
  set math.equation(numbering:"(1)",number-align:end)
  show math.equation.where(block:true):set block(above:12pt,below:12pt)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1pt,spacing:2pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show table:set text(size:8pt)
  set table(inset:(x:3pt,y:2pt))
  show table.cell:set par(first-line-indent:0pt,leading:1pt,spacing:1pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1pt,spacing:1pt)
  place(top,scope:"parent",float:true,{
    set par(first-line-indent:0pt,justify:false,leading:2.4pt,spacing:2pt)
    if has(meta.title){v(18pt);block(width:100%,below:13pt,align(center,text(size:16pt,weight:"bold",meta.title)))}
    if authors.len()>0{
      block(width:100%,below:16pt,align(center,text(size:11pt,authors.map(a=>a.name).join([, ],last:[ and ]))))
    }
  })
  if has(fund){footnote(fund)}
  if has(s("abstract")){
    block(below:12pt,{
      set text(size:9pt,weight:"bold")
      set par(first-line-indent:10.1pt,leading:1.35pt,spacing:2pt)
      [#emph[Abstract—] #s("abstract")]
    })
  }
  s("body")
  if has(s("appendix")){
    heading(numbering:none)[Appendix]
    block(above:4pt,below:4pt)[The IEEE RFID poster-paper abstract has a one-page limit. Include only necessary material within that limit before submission.]
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  if (not meta.is_blind and has(s("acknowledgements"))) or has(s("ai-use")){
    heading(numbering:none)[Acknowledgment]
    if not meta.is_blind{s("acknowledgements")}
    if has(s("ai-use")){parbreak();s("ai-use")}
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:1pt,entry-spacing:2pt)}
    else{s("bib_manual")}
  }
}
