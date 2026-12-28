#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let name=if named{meta.authors.map(a=>a.name).first(default:"")}else{""}
  let sheet=(paper:"us-letter",margin:19mm)
  let active=("certificate-of-examination","abstract","preface","acknowledgements","dedication","body","bibliography","bib_manual","appendix").any(k=>has(at(k)))
  let face=if get("font_choice")=="Arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  set document(title:meta.title,author:if has(name){(name,)}else{()},keywords:meta.keywords_list)
  set page(..sheet,numbering:none)
  set text(font:face,size:12pt,lang:"en",region:"CA",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:0.5in,all:true),justify:false)
  let next()=pagebreak(weak:true)
  let centre(x)=if has(x){block(width:100%,{set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt);align(center,x)})}
  centre(upper(meta.title))
  v(24pt)
  if has(name){centre([by]);v(18pt);centre(upper(name))}
  if named and has(get("prior_degrees")){
    v(12pt)
    centre(get("prior_degrees"))
  }
  v(1fr)
  centre([A THESIS SUBMITTED IN PARTIAL FULFILLMENT OF THE \ REQUIREMENTS FOR THE DEGREE OF])
  v(18pt)
  centre(upper(get("degree",d:"Master of Education")))
  v(24pt)
  centre([in])
  v(24pt)
  centre([THE SCHOOL OF GRADUATE STUDIES])
  v(1fr)
  centre([NIPISSING UNIVERSITY])
  v(1fr)
  if has(name) or has(get("completion_year")){centre([© #name #get("completion_year")])}
  if active{
    next()
    let folio(n)=context align(right,counter(page).display(n))
    set page(..sheet,numbering:"i",footer:folio("i"),footer-descent:12pt)
    counter(page).update(2)
    show heading:set text(size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:7pt,spacing:0pt)
    show heading:set block(width:100%,above:19pt,below:15.6pt,sticky:true)
    let part(t,b,listed:true)=if has(b){
      next()
      heading(level:1,numbering:none,outlined:listed,t)
      b
    }
    if named and has(at("certificate-of-examination")){
      part([Certificate of Examination],at("certificate-of-examination"),listed:false)
    }
    part([Abstract],at("abstract"))
    if named{part([Preface],at("preface"));part([Acknowledgements],at("acknowledgements"));part([Dedication],at("dedication"))}
    let anchor=<oni-local-body-start>
    let nodes(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
    {
      show outline.entry:e=>link(e.element.location(),e.indented(e.prefix(),[
        #e.body() #h(.25em)#box(width:1fr,e.fill)#h(.25em)#context{
          let start=query(anchor).first(default:none)
          numbering(if start!=none and e.element.location().page()>=start.location().page(){"1"}else{"i"},..counter(page).at(e.element.location()))
        }
      ]))
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      if nodes(at("body")).any(x=>x.func()==heading){part([Table of Contents],outline(title:none,depth:3))}
      for (t,k) in (([List of Tables],table),([List of Figures],image)){
        context if query(figure.where(kind:k)).any(x=>x.outlined){part(t,outline(title:none,target:figure.where(kind:k)))}
      }
      if has(at("appendix")){
        part([List of Appendices],context{
          let hs=query(heading.where(level:1,numbering:"A.1"))
          for h0 in hs{
            let ns=counter(heading).at(h0.location())
            link(h0.location(),[Appendix #numbering("A",ns.first()): #h0.body #box(width:1fr,repeat[.]) #numbering("1",..counter(page).at(h0.location()))])
            parbreak()
          }
        })
      }
    }
    next()
    set page(..sheet,numbering:"1",footer:folio("1"),footer-descent:12pt)
    counter(page).update(1)
    [#metadata(none)<oni-local-body-start>]
    counter(heading).update(0)
    let num(..ns)={
      let n=ns.pos()
      if n.len()==1{[Chapter #n.first()]}else{numbering("1.1",..n)}
    }
    set heading(numbering:num,supplement:[Section])
    show heading.where(level:1):set heading(supplement:[Chapter])
    let after-heading=state("nipissing-after-heading",false)
    show heading.where(level:1):h=>{next();h;after-heading.update(true)}
    show heading.where(level:3):set text(style:"italic")
    show heading.where(level:4):set text(weight:"regular",style:"italic")
    show heading.where(level:5):set text(weight:"regular",style:"italic")
    show quote.where(block:true):set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    set figure(numbering:"1",gap:6pt)
    show figure.caption:set text(size:12pt)
    show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    show figure.where(kind:image):set figure.caption(position:top)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure(placement:none)
    show figure.where(kind:table):set figure(placement:none)
    let visual(f)=context{
      if not after-heading.get(){next()}
      f
      after-heading.update(false)
      next()
    }
    set table(align:left+top)
    show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    {
    show figure.where(kind:image):visual
    show figure.where(kind:table):visual
    let waiting=false
    for item in nodes(at("body")){
      if item.func()==heading and item.depth==1{waiting=true}
      else if waiting and item.func() in (text,heading,ref,link,strong,emph,raw,quote,list,enum,math.equation){
        after-heading.update(false)
        waiting=false
      }
      item
    }
    }
    if has(at("bibliography")) or has(at("bib_manual")){
      next()
      heading(level:1,numbering:none)[References]
      if has(at("bibliography")){render-bib(at("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)}
      else{at("bib_manual")}
    }
    if has(at("appendix")){
      next()
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):h=>context{
        next()
        block(width:100%,above:0pt,below:15.6pt,sticky:true,strong([Appendix #numbering("A",counter(heading).get().first()): #h.body]))
      }
      if not nodes(at("appendix")).any(x=>x.func()==heading and x.depth==1){heading(level:1)[Supplementary material]}
      at("appendix")
    }
  }
}
