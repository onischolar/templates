#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let priv(k)=if named{get(k)}else{""}
  let dash(x)=if has(x){x}else{[—]}
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let category=get("degree",d:"research")
  let award=if has(get("award")){get("award")}else{(doctor:"Doctor of Philosophy",research:"Master of Philosophy",coursework:"Master of Education",diploma:"Postgraduate Diploma").at(category,default:"Master of Philosophy")}
  let kind=get("document_type",d:"thesis")
  let label-name=(thesis:"Thesis",dissertation:"Dissertation",project:"Project").at(kind,default:"Thesis")
  let fs=12pt
  let single=1.8pt
  let lead=15.6pt
  let pitch=27.6pt
  let para-gap=43.2pt
  let next()=pagebreak(weak:true)
  let school=[UNIVERSITY OF EDUCATION, WINNEBA]
  show: oni-academic-defaults.with(continued:(none,[Continued],[Continued]),repeat-caption:true,mark-first:true)
  set document(title:meta.title,author:if has(candidate){(candidate,)}else{()})
  set text(font:latin-serif,size:fs,lang:"en",region:"GB",top-edge:fs,bottom-edge:0pt,fill:black)
  set par(first-line-indent:0pt,leading:lead,spacing:para-gap,justify:true)
  set page(paper:"a4",margin:(left:40mm,right:25mm,top:25mm,bottom:25mm),numbering:none,header:none,footer:none)
  let logo()={
    if named and has(s("cover-logo")){
      show figure:set figure(numbering:none,outlined:false)
      show figure.caption:none
      show image:set image(width:25.4mm,height:25.4mm,fit:"contain")
      show figure:f=>{let p=oni-parts(f);if p==none{f}else{p.body}}
      s("cover-logo")
    }else{v(25.4mm)}
  }
  let cover-header(sz)=block(width:100%,height:38.1mm,{
    set par(leading:0pt,spacing:0pt,justify:false)
    align(center,text(size:sz,top-edge:sz,bottom-edge:0pt,weight:"bold",school))
    v(calc.max(0pt,12.7mm - sz))
    align(center,logo())
  })
  {
    set text(size:18pt,top-edge:18pt,bottom-edge:0pt,weight:"bold")
    set par(leading:2.7pt,spacing:2.7pt,justify:false)
    align(center,{
      cover-header(18pt)
      v(86mm)
      upper(meta.title)
      v(25.4mm)
      upper(candidate)
      v(25.4mm)
      [#upper(award) #upper(label-name)]
      v(1fr)
      upper(get("year"))
    })
  }
  pagebreak()
  // Official counted i, the flyleaf is blank.
  pagebreak()
  {
    set text(weight:"bold")
    set par(leading:single,spacing:single,justify:false)
    align(center,{
      cover-header(12pt)
      v(12.7mm)
      let title=upper(meta.title)
      title
      context v(calc.max(12pt,67.1mm - measure(title).height))
      upper(candidate)
      v(25.4mm)
      [A #lower(label-name) submitted to the School of Graduate Studies in partial fulfilment of the requirements for the award of the degree of]
      v(single)
      award
      if has(get("programme")){linebreak();[(#get("programme"))]}
      v(pitch)
      if has(get("department")){get("department");linebreak()}
      if has(get("faculty")){get("faculty")}
      v(1fr)
      upper([#get("month") #get("year")])
    })
  }
  next()
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
    if has(s("copyright")){s("copyright")}else{
      [All material contained within the #lower(label-name), including without limitation text, logos, icons, photographs and all other artwork, unless otherwise stated, is copyright material of University of Education, Winneba. Use may be made of any material contained within the #lower(label-name) for non-commercial purposes from the copyright holder. Commercial use of material may only be made with the express, prior, written permission of University of Education, Winneba.]
      v(pitch)
      [Copyright © University of Education, Winneba]
    }
  }
  next()
  set page(numbering:"i",number-align:bottom+center,header:none,footer:context align(center,counter(page).display("i")))
  counter(page).update(4)
  let front-h(title,listed:true)={
    show heading:set align(center)
    show heading:set text(size:12pt,weight:"bold")
    show heading:set block(above:0pt,below:lead,sticky:true)
    heading(level:1,numbering:none,outlined:listed,title)
  }
  let sign-line(label,date)={
    grid(columns:(auto,1fr),column-gutter:7pt,row-gutter:8pt,align:(left+top,left+top),
      [#label:],line(length:70%,stroke:.5pt),
      [Date:],if has(date){date}else{line(length:70%,stroke:.5pt)})
  }
  let dean-sign(role,k,date)=align(right,{
    line(length:50%,stroke:.5pt)
    linebreak()
    dash(priv(k))
    linebreak()
    [#role, School of Graduate Studies]
    linebreak()
    [University of Education, Winneba]
    linebreak()
    [Date: #dash(priv(date))]
  })
  if named{
    {
      set par(first-line-indent:0pt,leading:single,spacing:single,justify:true)
      show heading:set align(left)
      show heading:set text(size:fs,weight:"bold")
      show heading:set block(above:0pt,below:lead,sticky:true)
      heading(level:1,numbering:none,[STUDENT’S DECLARATION])
      if has(s("declaration")){s("declaration")}else{
        [I, #dash(candidate), declare that this #lower(label-name), with the exception of quotations and references contained in published works, which have all been identified and duly acknowledged, is entirely my original work, and it has not been submitted, either in part or whole, for another degree elsewhere.]
      }
      v(pitch)
      sign-line([SIGNATURE],priv("declaration_date"))
      v(1fr)
      heading(level:1,numbering:none,outlined:false,[SUPERVISOR’S DECLARATION])
      [I / We hereby declare that the preparation and presentation of this work was supervised in accordance with the guidelines for supervision of #lower(label-name) as laid down by the University of Education, Winneba.]
      v(pitch)
      [#dash(priv("supervisor")) (Principal Supervisor)]
      v(lead)
      sign-line([Signature],priv("supervisor_date"))
      v(pitch)
      [#dash(priv("co_supervisor")) (Co-Supervisor)]
      v(lead)
      sign-line([Signature],priv("co_date"))
      v(1fr)
    }
    next()
    if has(s("dedication")){
      front-h([DEDICATION])
      s("dedication")
      next()
    }
    if has(s("acknowledgements")){
      front-h([ACKNOWLEDGEMENTS])
      s("acknowledgements")
      next()
    }
    {
      set par(leading:single,spacing:lead,justify:true)
      front-h([Approval Sheet 1])
      if has(s("approval")){s("approval")}else{
        [I certify that a #label-name Examination Committee has met on #dash(priv("defence_date")) to conduct the final examination of #dash(candidate) on the #lower(label-name) entitled “#meta.title” in accordance with the School of Graduate Studies guidelines. The Committee recommends the award of #award.]
        v(pitch)
        [Members of the #label-name Examination Committee were as follows:]
        v(lead)
        [#dash(priv("chair"))\ (Chairman)]
        v(pitch)
        [#dash(priv("internal_examiner"))\ (Internal Examiner)]
        v(pitch)
        [#dash(priv("external_examiner"))\ (External Examiner)]
        v(1fr)
        dean-sign([Vice Dean],"vice_dean","vice_dean_date")
      }
    }
    next()
    {
      set par(leading:single,spacing:lead,justify:true)
      front-h([Approval Sheet 2])
      if has(s("approval-two")){s("approval-two")}else{
        [This #lower(label-name) was submitted to the Graduate Board of the University of Education, Winneba and accepted as fulfilment of the requirement for the degree of #award. The members of the Supervisory Committee were as follows:]
        v(pitch)
        [#dash(priv("committee_chair"))\ (Chairman)]
        v(pitch)
        [#dash(priv("member1"))\ (Member)]
        v(pitch)
        [#dash(priv("member2"))\ (Member)]
        v(1fr)
        dean-sign([Dean],"dean","dean_date")
      }
    }
    next()
  }
  front-h([TABLE OF CONTENTS])
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:lead,inset:(left:(e.level - 1)*3mm),{
      let row(a)=grid(columns:(1fr,auto),align:(left+top,right+top),column-gutter:8pt,a,e.page())
      if e.level==1 and e.element.func()==heading and e.element.numbering!=none and e.element.supplement==[Chapter]{
        row(strong(e.prefix()))
        v(lead)
        row(strong(upper(e.body())))
      }else{row([#e.prefix() #e.body()])}
    }))
    outline(title:none,depth:5)
  }
  next()
  let listing(title,target)=context if query(target).len()>0{
    front-h(title)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:lead,
      grid(columns:(1fr,auto),column-gutter:8pt,align:(left+top,right+top),strong([#e.prefix() #e.body()]),e.page())))
    outline(title:none,target:target)
    next()
  }
  listing([LIST OF TABLES],figure.where(kind:table))
  listing([LIST OF FIGURES],figure.where(kind:image))
  listing([LIST OF APPENDICES],heading.where(level:1,supplement:[Appendix]))
  if has(s("abbreviations")){
    front-h([LIST OF ABBREVIATIONS])
    s("abbreviations")
    next()
  }
  if has(s("glossary")){
    front-h([GLOSSARY])
    s("glossary")
    next()
  }
  if has(s("abstract")){
    front-h([ABSTRACT])
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
    s("abstract")
    if meta.keywords_list.len()>0{
      v(lead)
      [#strong[Keywords:] #meta.keywords_list.join(", ")]
    }
    next()
  }
  set page(numbering:"1",number-align:bottom+center,header:none,footer:context{
    if not query(metadata.where(value:"uew-first-body")).any(m=>m.location().page()==here().page()){
      align(center,counter(page).display("1"))
    }
  })
  counter(page).update(1)
  metadata("uew-first-body")
  counter(heading).update(0)
  let words=("ONE","TWO","THREE","FOUR","FIVE","SIX","SEVEN","EIGHT","NINE","TEN","ELEVEN","TWELVE","THIRTEEN","FOURTEEN","FIFTEEN","SIXTEEN","SEVENTEEN","EIGHTEEN","NINETEEN","TWENTY")
  let hnum(..ns)={
    let n=ns.pos()
    if n.len()==1{[CHAPTER #words.at(n.first() - 1,default:str(n.first()))]}else{numbering("1.1",..n)}
  }
  set heading(numbering:hnum,supplement:[Chapter])
  show heading:set text(weight:"bold",size:fs)
  show heading:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show heading:set block(above:para-gap,below:lead,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:1):h=>block(width:100%,sticky:true,above:0pt,below:lead,{
    if h.numbering!=none{
      v(25.8mm)
      align(center,text(size:14pt,top-edge:14pt,bottom-edge:0pt,weight:"bold",context counter(heading).display(h.numbering)))
      v(lead)
      align(center,upper(h.body))
    }else{align(center,upper(h.body))}
  })
  show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering!=none and r.element.supplement==[Chapter] and r.element.level==1{
    link(r.element.location(),[Chapter #counter(heading).at(r.element.location()).first()])
  }else{r}
  let fig-num=n=>[#counter(heading).get().first().#n]
  set figure(numbering:fig-num,gap:single)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    align(left,[#if c.numbering!=none{strong([#c.supplement #c.counter.display(c.numbering). ])}#c.body])
    if c.position==top{v(4pt)}
  })
  show: oni-figures.with(layout:p=>{
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    if p.above{p.captions;p.body}else{p.body;p.captions}
    if p.note!=none{block(width:100%,above:single,align(left,text(size:fs,p.note)))}
    p.footnotes
  })
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show footnote.entry:set text(size:fs)
  show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single,justify:true)
  show quote.where(block:true):q=>block(inset:(left:1.27cm),above:lead,below:lead,{
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:true)
    q.body
    if q.attribution!=none{align(right,q.attribution)}
  })
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Equation])
  let groups(body)={
    let out=()
    let h=none
    let pre=()
    let tail=()
    let empty(x)=x in ([],[ ]) or x.func()==parbreak
    for x in body.at("children",default:(body,)){
      if x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1{
        let k=tail.enumerate().filter(p=>not empty(p.last())).last(default:none)
        let m=if k!=none and k.last().func()==(context []).func(){tail.slice(k.first())}else{()}
        if m.len()>0{tail=tail.slice(0,k.first())}
        if h!=none or tail.any(x=>not empty(x)){out.push((h,pre,tail))}
        h=x
        pre=m
        tail=()
      }else{tail.push(x)}
    }
    if h!=none or tail.len()>0{out.push((h,pre,tail))}
    out
  }
  let reset()={
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    counter(footnote).update(0)
  }
  if has(s("body")){
    for (i,(h,pre,b)) in groups(s("body")).enumerate(){
      if h!=none{
        if i>0{next()}
        reset()
        pre.join()
        h
      }
      b.join()
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    heading(level:1,numbering:none,supplement:none,[REFERENCES])
    render-bib(s("bibliography"),size:fs,leading:single,entry-spacing:lead,hanging-indent:.5in)
  }
  if has(s("appendix")){
    next()
    {
      let collection=groups(s("appendix"))
      let sole=collection.len()==1
      counter(heading).update(0)
      set par(first-line-indent:1.27cm,leading:single,spacing:single,justify:true)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{if sole{[Appendix]}else{[Appendix #numbering("A",ns.pos().first())]}}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
      show heading.where(level:1):h=>block(width:100%,sticky:true,above:0pt,below:lead,{
        align(center,context counter(heading).display(h.numbering))
        align(center,h.body)
      })
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first())#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first())#n)])
      for (i,(h,pre,b)) in collection.enumerate(){
        if i>0{next()}
        reset()
        pre.join()
        if h!=none{h}else{heading(level:1,[])}
        b.join()
      }
    }
  }
  if named and has(s("publications")){
    next()
    heading(level:1,numbering:none,supplement:none,[LIST OF PUBLICATIONS])
    s("publications")
  }
}
