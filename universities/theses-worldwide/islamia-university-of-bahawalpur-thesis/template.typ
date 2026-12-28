#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let bare-app=[Appendix#metadata("oni-bare-appendix")]
  let get(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let synopsis=get("kind",d:"thesis")=="synopsis"
  let hardbound=get("version",d:"final")=="final"
  let degree-code=get("degree",d:"phd")
  let degree=(bs:"BS (Hons)",ms:"MS",mphil:"MPhil",phd:"PhD").at(degree-code,default:"PhD")
  let field=get("field")
  let degree-name=[#degree#if has(field){[ #field]}]
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let private(k)=if named{get(k)}else{""}
  let dash(x)=if has(x){x}else{[—]}
  let fs=12pt
  let lead=fs*.3225
  let pitch=fs+lead
  let single=fs*.15
  let widelead=fs*.725
  let next()=pagebreak(weak:true)
  show: oni-academic-defaults.with(continued:(none,[Continued],[Continued]),repeat-caption:true,mark-first:true)
  set document(title:meta.title,author:if has(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:(left:1.5in,right:.75in,y:.75in),numbering:none)
  set text(font:latin-serif,size:fs,lang:"en",region:"GB",top-edge:fs,bottom-edge:0pt,fill:black)
  set par(first-line-indent:0pt,leading:lead,spacing:lead+6pt,justify:true)
  let place-school(year:true)={
    if has(get("department")){get("department");linebreak()}
    if has(get("faculty")){get("faculty");linebreak()}
    [The Islamia University of Bahawalpur]
    linebreak()
    [Pakistan]
    if year and has(get("year")){linebreak();get("year")}
  }
  {
    set par(first-line-indent:0pt,leading:16pt*.3225,spacing:16pt*.3225,justify:false)
    set text(size:16pt,weight:"bold")
    align(center,{
      meta.title
      v(.8fr)
      if named and has(s("cover-logo")){
        show figure:set figure(numbering:none,outlined:false)
        show figure.caption:none
        show image:set image(width:3cm,height:3.2cm,fit:"contain")
        show figure:f=>{let p=oni-parts(f);if p==none{f}else{p.body}}
        s("cover-logo")
      }else{v(3.2cm)}
      v(.65fr)
      text(size:14pt,candidate)
      if named and has(private("student_id")){linebreak();text(size:14pt,private("student_id"))}
      v(.65fr)
      if synopsis{[Research Synopsis for #degree-name]}else{degree-name}
      v(1fr)
      place-school()
    })
  }
  next()
  set page(numbering:"i",number-align:bottom+center,footer:context{align(center,text(font:latin-sans,size:11pt,counter(page).display("i")))})
  let front-h(c,listed:false)={
    show heading:set align(center)
    show heading:set text(size:16pt,weight:"bold")
    show heading:set block(above:0pt,below:pitch,sticky:true)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  if not synopsis{
    {
      set par(first-line-indent:0pt,leading:16pt*.3225,spacing:16pt*.3225,justify:false)
      set text(size:16pt,weight:"bold")
      align(center,{
        meta.title
        v(.8fr)
        text(size:12pt,[A Thesis Submitted by])
        v(12pt)
        text(size:14pt,candidate)
        if named and has(private("student_id")){linebreak();text(size:14pt,private("student_id"))}
        v(.6fr)
        text(size:12pt,[in Partial Fulfilment of the Requirements for the Degree of])
        linebreak()
        degree-name
        v(.55fr)
        text(size:14pt,[Supervised by])
        linebreak()
        text(size:14pt,private("supervisor"))
        if has(private("supervisor_designation")){linebreak();text(size:14pt,private("supervisor_designation"))}
        v(1fr)
        place-school(year:false)
      })
    }
    next()
    if named{
      {
        set par(first-line-indent:0pt,leading:widelead,spacing:widelead+6pt,justify:true)
        front-h([Student’s Declaration])
        v(pitch)
        if has(s("declaration")){s("declaration")}else{
          [I, #dash(candidate), child of #dash(private("father_name")), declare that the thesis “#meta.title” presents my own research. Material incorporated from references or standard models, equations, formulae and protocols has been acknowledged to the best of my knowledge. This work has not been submitted for any other diploma or degree.]
        }
        v(2fr)
        align(right,strong([#dash(candidate)\ #dash(private("student_id"))]))
        v(2fr)
      }
      next()
      {
        set par(first-line-indent:0pt,leading:widelead,spacing:widelead+6pt,justify:true)
        front-h([Supervisor’s Declaration])
        v(pitch)
        [I certify that the research work presented by #dash(candidate) in the thesis “#meta.title” was conducted under my supervision. In my opinion, its scope and quality are adequate for the degree of #degree-name in #dash(get("department")), The Islamia University of Bahawalpur.]
        v(2fr)
        align(right,strong(dash(private("supervisor"))))
        v(2fr)
      }
      next()
      if hardbound{
        {
          set par(first-line-indent:0pt,leading:widelead,spacing:widelead+6pt,justify:true)
          front-h([Certificate])
          v(pitch)
          if has(s("approval")){s("approval")}else{
            [The thesis “#meta.title” presented by #dash(candidate), child of #dash(private("father_name")), has been defended and is accepted in its present form as satisfying the requirements for the degree of #degree-name, #dash(get("department")), #dash(get("faculty")), The Islamia University of Bahawalpur.]
          }
          v(2*pitch)
          let sig(k,l)=(
            l,
            block(width:100%,{line(length:100%,stroke:.5pt);dash(private(k))})
          )
          grid(columns:(.8fr,1fr),align:left+top,column-gutter:10mm,row-gutter:14pt,
            ..sig("supervisor",[1. Supervisor]),
            ..sig("cosupervisor",[2. Co-Supervisor]),
            ..sig("examiner1",[3. External Examiner]),
            ..sig("examiner2",[4. External Examiner]),
            ..sig("chair",[5. Chairman/Director]))
        }
        next()
      }
      for (key,title) in (("dedication",[Dedication]),("acknowledgements",[Acknowledgements])){
        if has(s(key)){
          set par(first-line-indent:0pt,leading:widelead,spacing:widelead+6pt,justify:true)
          front-h(title)
          s(key)
          next()
        }
      }
    }
  }
  front-h([Table of Contents])
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:lead,inset:(left:(e.level - 1)*3mm),{
      set par(leading:lead,spacing:lead,justify:false)
      grid(columns:(1fr,auto),align:(left+top,right+top),column-gutter:3pt,
        [#if e.level==1{strong([#e.prefix() #if e.element.body!=bare-app{e.body()}])}else{[#e.prefix() #e.body()]} #box(width:1fr,repeat[.])],e.page())
    }))
    outline(title:none,depth:4)
  }
  next()
  let listing(c,target)=context if query(target).len()>0{
    front-h(c)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
    show outline.entry: e=>if e.element.func()==heading and e.element.body==bare-app { link(e.element.location(), e.indented(e.prefix(), [#text(" ")#box(width:1fr,e.fill) #text("\u{2060}")#e.page()])) } else { e }
    outline(title:none,target:target)
    next()
  }
  listing([List of Tables],figure.where(kind:table))
  listing([List of Figures],figure.where(kind:image))
  if has(s("abbreviations")){
    front-h([List of Abbreviations/Key Working Definitions])
    s("abbreviations")
    next()
  }
  listing([List of Appendices],heading.where(level:1,supplement:[Appendix]))
  if has(s("abstract")){
    front-h([Abstract])
    s("abstract")
    if meta.keywords_list.len()>0{
      v(lead)
      [#strong[Keywords:] #meta.keywords_list.join(", ")]
    }
    next()
  }
  set page(numbering:"1",number-align:bottom+center,footer:context{align(center,text(font:latin-sans,size:11pt,counter(page).display("1")))})
  counter(page).update(1)
  counter(heading).update(0)
  set heading(numbering:if synopsis{none}else{(..ns)=>if ns.pos().len()==1{[Chapter #ns.pos().first()]}else{numbering("1.1",..ns.pos())}},supplement:none)
  show ref:r=>if synopsis and r.element!=none and r.element.func()==heading and r.element.numbering==none{
    link(r.element.location(),r.element.body)
  }else{r}
  show heading:set text(weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
  show heading:set block(above:lead+6pt,below:lead+6pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:13pt)
  show heading.where(level:1):h=>block(width:100%,sticky:true,below:lead+6pt,{
    set text(size:16pt,weight:"bold")
    set par(leading:16pt*.3225,spacing:16pt*.3225,justify:false)
    align(center,{
      if not synopsis and h.numbering!=none{context [Chapter #counter(heading).display("1")];linebreak()}
      h.body
    })
  })
  let chapter=no=>[#counter(heading).get().first().#no]
  set figure(numbering:if synopsis{"1"}else{chapter},gap:single)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:11pt*.15,spacing:11pt*.15,justify:true)
    if c.numbering!=none{align(left,strong([#c.supplement #c.counter.display(c.numbering):]))}
    align(left,c.body)
  })
  show: oni-figures.with(layout:p=>{
    if p.above{p.captions;p.body}else{p.body;p.captions}
    if p.note!=none{block(width:100%,above:single,align(left,text(size:10pt,p.note)))}
    p.footnotes
  })
  set table(align:center+horizon,inset:3pt,stroke:.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,justify:true)
  set math.equation(numbering:if synopsis{"(1)"}else{n=>[(#counter(heading).get().first().#n)]},supplement:[Equation])
  show quote.where(block:true):q=>block(width:100%,align(center,emph(q.body)))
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
  }
  if has(s("body")){
    for (i,(h,pre,b)) in groups(s("body")).enumerate(){
      if h!=none{
        if i>0{next()}
        if not synopsis{reset()}
        pre.join()
        h
      }
      b.join()
    }
  }
  if named and has(s("publications")){
    next()
    heading(level:1,numbering:none,[List of Publications])
    s("publications")
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    heading(level:1,numbering:none,[Literature Cited])
    render-bib(s("bibliography"),size:fs,leading:lead,entry-spacing:lead+6pt,hanging-indent:0.5in)
  }
  if has(s("appendix")){
    next()
    {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("I",ns.pos().first())]}else{numbering("I.1",..ns.pos())},supplement:[Appendix])
      show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,context [#counter(heading).display(h.numbering) #if h.body!=bare-app{h.body}]))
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
