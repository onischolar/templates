#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let bare-app=[Appendix#metadata("oni-bare-appendix")]
  show: oni-academic-defaults
  let get(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let doctor=get("degree",d:"master")=="doctor"
  let part=get("study_mode",d:"full")=="part"
  let degree=if has(get("degree_name")){upper(get("degree_name"))}else if doctor{[DOCTOR OF PHILOSOPHY]}else{[MASTER'S DEGREE]}
  let thesis=if doctor{"thesis"}else{"dissertation"}
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let fs=12pt
  let single=fs*.15
  let lead=fs*.725
  let pitch=fs+lead
  let next()=pagebreak(weak:true)
  let margin=(left:3.7cm,right:2.5cm,y:2.5cm)
  set document(title:meta.title,author:if has(candidate){(candidate,)}else{()})
  set text(font:latin-serif,size:fs,lang:"en",region:"GB",top-edge:fs,bottom-edge:0pt,fill:black)
  set par(first-line-indent:0pt,leading:lead,spacing:pitch,justify:true)
  set page(paper:"a4",margin:margin,numbering:none)
  // The cover is the black-text artwork for the physical green and gold bound cover; no official logo is used.
  {
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    align(center,{
      v(1fr)
      upper(meta.title)
      v(1fr)
      upper(candidate)
      if named and has(get("student_id")){linebreak();strong[Matric. No.: #get("student_id")]}
      v(1.4fr)
    })
  }
  next()
  // Only the Secretary can complete the reserved flyleaf. Do not simulate the official signature.
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(center,{
      v(2fr)
      [Reserved for the Secretary, Postgraduate College]
      v(1.2fr)
      [Faculty: #get("faculty")]
      v(6pt)
      [Degree: #degree]
      v(8pt)
      [Date: #if named{get("award_date")}]
      v(18pt)
      line(length:55%,stroke:.5pt)
      [Signature of the Secretary]
      v(2fr)
    })
  }
  next()
  metadata("ibadan-title")
  {
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    set text(weight:if part{"regular"}else{"bold"})
    align(center,{
      strong(upper(meta.title))
      v(.75fr)
      strong[BY]
      v(.7fr)
      upper(candidate)
      if named and has(get("qualification")){linebreak();get("qualification")}
      if named and has(get("student_id")){linebreak();strong[Matric. No.: #get("student_id")]}
      v(.7fr)
      [A #if doctor{[Thesis]}else{[Dissertation]} #if has(get("department")){[in the Department of #get("department")]}]
      linebreak()
      [Submitted #if has(get("faculty")){[to the Faculty of #get("faculty")]} in partial fulfilment of the requirement for the Degree of]
      v(.55fr)
      degree
      v(.65fr)
      [of the]
      linebreak()
      [UNIVERSITY OF IBADAN]
      v(.9fr)
      if named and has(get("external_institution")){
        grid(columns:(1fr,1fr),align:(left+top,right+bottom),get("external_institution"),if part{get("date")}else{upper(get("date"))})
      }else{
        if part{get("date")}else{upper(get("date"))}
      }
    })
  }
  next()
  set page(numbering:"i",number-align:bottom+center,header:[],footer-descent:12pt,footer:context{
    let first=query(metadata.where(value:"ibadan-first-prelim")).any(m=>m.location().page()==here().page())
    align(center,text(size:fs,if first{[ii]}else{counter(page).display("i")}))
  })
  counter(page).update(2)
  metadata("ibadan-first-prelim")
  let front-h(c,listed:true)={
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show heading:set align(center)
    show heading:set text(size:14pt,weight:"bold")
    show heading:set block(above:0pt,below:lead,sticky:true)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show heading:set align(center)
    show heading:set text(size:fs,weight:"regular")
    show heading:set block(above:0pt,below:lead,sticky:true)
    v(1fr)
    heading(level:1,numbering:none,[Certification Page])
    v(.7fr)
    align(center,if named and has(s("declaration")){s("declaration")}else{
      [I certify that this work was carried out by #candidate#if named and has(get("student_id")){[, Matriculation Number #get("student_id")]}, #if has(get("department")){[in the Department of #get("department"), ]}University of Ibadan.]
    })
    v(1fr)
    let sign(k,details)=align(center,{
      line(length:53%,stroke:(paint:black,thickness:.5pt,dash:"dotted"))
      [Supervisor]
      if named and has(get(k)){linebreak();get(k)}
      if named and has(get(details)){linebreak();get(details)}
    })
    sign("supervisor","supervisor_details")
    if named and has(get("cosupervisor")){v(2*fs);sign("cosupervisor","cosupervisor_details")}
    v(1fr)
  }
  next()
  if named and has(s("dedication")){
    front-h([DEDICATION])
    s("dedication")
    next()
  }
  if named and has(s("acknowledgements")){
    front-h([ACKNOWLEDGEMENT])
    s("acknowledgements")
    next()
  }
  if has(s("abstract")){
    front-h([ABSTRACT])
    s("abstract")
    if meta.keywords_list.len()>0{
      v(lead)
      [#strong[Keywords:] #meta.keywords_list.join(", ")]
    }
    next()
  }
  if has(s("abbreviations")) or has(s("symbols")){
    front-h([LIST OF ABBREVIATIONS])
    if has(s("abbreviations")){s("abbreviations")}
    if has(s("abbreviations")) and has(s("symbols")){parbreak()}
    if has(s("symbols")){s("symbols")}
    next()
  }
  if has(s("glossary")){
    front-h([GLOSSARY])
    s("glossary")
    next()
  }
  front-h([TABLE OF CONTENTS])
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    context{
      let t=query(metadata.where(value:"ibadan-title")).first()
      link(t.location(),grid(columns:(1fr,auto),align:(left+top,right+top),[TITLE PAGE],[i]))
    }
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:lead,inset:(left:(e.level - 1)*7mm),{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      grid(columns:(1fr,auto),align:(left+top,right+top),column-gutter:6pt,
        [#e.prefix() #if e.element.func()==heading and e.element.body==bare-app{[]}else if e.element.func()==heading and e.level==1 and e.element.numbering!=none{strong(upper(e.body()))}else{e.body()}],e.page())
    }))
    outline(title:none,depth:4)
  }
  next()
  let listing(c,target)=context if query(target).len()>0{
    front-h(c)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    outline(title:none,target:target)
    next()
  }
  listing([LIST OF TABLES],figure.where(kind:table))
  listing([LIST OF FIGURES],figure.where(kind:image))
  listing([LIST OF PLATES],figure.where(kind:"plate"))
  set page(numbering:"1",number-align:bottom+center,header:[],footer:context{
    let first=query(metadata.where(value:"ibadan-body-start")).any(m=>m.location().page()==here().page())
    align(center,text(size:fs,if first{[1]}else{counter(page).display("1")}))
  },footer-descent:12pt)
  counter(page).update(1)
  metadata("ibadan-body-start")
  counter(heading).update(0)
  set heading(numbering:"1.1")
  show heading:set text(size:fs,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:pitch,below:lead,sticky:true)
  show heading.where(level:1):set heading(supplement:[Chapter])
  show heading.where(level:1):set block(above:0pt,below:lead,sticky:true)
  show heading.where(level:1):h=>block(width:100%,sticky:true,{
    v(2.5cm)
    align(center,text(size:14pt,context [CHAPTER #counter(heading).display("1")]))
    v(fs)
    align(center,text(size:14pt,upper(h.body)))
    v(lead)
  })
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:single)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:"plate"):set figure(supplement:[Plate])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:"plate"):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    align(left,[#if c.numbering!=none{strong([#c.supplement #c.counter.display(c.numbering).])} #c.body])
  })
  show figure:f=>{
    let p=oni-parts(f)
    if p==none{f}else{
      pagebreak(weak:true)
      if p.above{p.captions;p.body}else{p.body;p.captions}
      if p.note!=none{block(width:100%,above:single,align(left,text(size:10pt,p.note)))}
      p.footnotes
      pagebreak(weak:true)
    }
  }
  set table(align:left+top,inset:(x,y)=>if y==0{(x:6pt,y:(15mm - fs)/2)}else{(x:6pt,y:3pt)})
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  show quote.where(block:true):q=>block(inset:(x:2cm),above:pitch,below:pitch,{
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
    counter(figure.where(kind:"plate")).update(0)
    counter(math.equation).update(0)
    counter(footnote).update(0)
  }
  if has(s("body")){
    for (i,(h,pre,body)) in groups(s("body")).enumerate(){
      if h!=none{
        if i>0{next()}
        reset()
        pre.join()
        h
      }
      body.join()
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    {
      show heading.where(level:1):h=>h.body
      front-h([REFERENCES])
      set par(first-line-indent:0pt,leading:single,spacing:lead,justify:true)
      render-bib(s("bibliography"),size:fs,leading:single,entry-spacing:lead,hanging-indent:0pt)
    }
  }
  if has(s("appendix")){
    next()
    {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:none)
      show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,context [#upper(counter(heading).display(h.numbering)) #if h.body!=bare-app{upper(h.body)}]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      for (i,(h,pre,b)) in groups(s("appendix")).enumerate(){
        if i>0{next()}
        reset()
        pre.join()
        if h!=none{h}else{heading(level:1,bare-app)}
        b.join()
      }
    }
  }
}
