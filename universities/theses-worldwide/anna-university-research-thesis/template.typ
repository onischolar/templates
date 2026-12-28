#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let bare-app=[Appendix#metadata("oni-bare-appendix")]
  let continued(p,last)=if p>0{
    context{
      let prev=query(figure.where(kind:table).before(here())).last(default:none)
      if prev!=none{
        block(width:100%,align(center,[#prev.supplement #prev.counter.display(prev.numbering) (continued)]))
      }
    }
  }
  show: oni-academic-defaults.with(continued:continued)
  show: oni-figures.with(layout:p=>{
    if p.above{p.captions;p.body}else{p.body;p.captions}
    if p.note!=none{block(width:100%,above:4pt,align(left,text(size:11pt,p.note)))}
    p.footnotes
  })
  let get(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let degree=if get("degree",d:"phd")=="ms"{"M.S. (BY RESEARCH)"}else{"DOCTOR OF PHILOSOPHY"}
  let fs=13pt
  let single=fs*.15
  let lead=fs*.725
  let pitch=fs+lead
  let margin=(left:37.5mm,right:22.5mm,top:35mm,bottom:27.5mm)
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:if has(candidate){(candidate,)}else{()})
  set text(font:latin-serif,size:fs,lang:"en",region:"IN",top-edge:fs,bottom-edge:0pt,fill:black,hyphenate:false)
  set par(leading:lead,spacing:fs*2.45,first-line-indent:(amount:20mm,all:true),justify:true)
  set page(paper:"a4",margin:margin,numbering:none)
  let cover()={
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,{
      text(size:18pt,top-edge:18pt,weight:"bold",upper(meta.title))
      v(.75fr)
      text(size:14pt,weight:"bold",[A THESIS])
      v(.65fr)
      text(size:14pt,weight:"bold",emph[Submitted by])
      v(8pt)
      text(size:16pt,weight:"bold",upper(candidate))
      v(.7fr)
      text(size:14pt,weight:"bold",emph[in partial fulfillment of the requirements for the degree of])
      v(9pt)
      text(size:16pt,weight:"bold",degree)
      v(.45fr)
      if named and has(s("cover-logo")){
        show figure:set figure(numbering:none,outlined:false)
        show figure.caption:none
        show image:set image(width:34mm,height:34mm,fit:"contain")
        show figure:f=>{
          let parts=oni-parts(f)
          if parts==none{f}else{parts.body}
        }
        s("cover-logo")
      }else{v(32mm)}
      v(.45fr)
      text(size:16pt,weight:"bold",{
        if has(get("faculty")){upper(get("faculty"));linebreak()}
        [ANNA UNIVERSITY \
        CHENNAI 600 025]
      })
      v(.7fr)
      text(size:14pt,weight:"bold",upper(get("date")))
    })
  }
  cover()
  next()
  cover()
  next()
  set page(numbering:"i",number-align:top+right,footer:[],header-ascent:15mm,header:context{
    let first=query(metadata.where(value:"anna-first-prelim")).any(m=>m.location().page()==here().page())
    align(right,text(size:fs,if first{[ii]}else{counter(page).display("i")}))
  })
  counter(page).update(2)
  metadata("anna-first-prelim")
  let front-h(c,listed:true)={
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    show heading:set text(size:fs,weight:"bold")
    show heading:set align(center)
    show heading:set block(above:0pt,below:4*fs,sticky:true)
    v(15mm)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  if named and get("stage",d:"evaluation")=="final"{
    if has(s("viva-certificate")){s("viva-certificate");next()}
    if has(s("viva-minutes")){s("viva-minutes");next()}
  }
  {
    set par(first-line-indent:0pt,leading:fs*1.3,spacing:fs*1.3,justify:true)
    {
      set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt,justify:false)
      align(center,text(size:16pt,weight:"bold",[ANNA UNIVERSITY \
      CHENNAI 600 025]))
      v(5pt)
      align(center,text(size:14pt,weight:"bold",[BONAFIDE CERTIFICATE]))
    }
    v(3*fs)
    if named and has(s("declaration")){s("declaration")}else{
      [The research in this thesis entitled #strong(upper(meta.title)) was carried out#if named and has(get("research_place")){[ at #get("research_place")]}else{[ by the candidate]}. It is original and has not been used for another degree or award.]
      parbreak()
      [I declare that the thesis and publications are my own work, except where explicitly acknowledged, and have not been previously submitted for assessment.]
    }
    v(.4cm)
    align(left,{
      line(length:45%,stroke:.5pt)
      if named{candidate}
      linebreak()
      [RESEARCH SCHOLAR]
    })
    v(.3cm)
    [Counter signed by]
    v(.2cm)
    let sign(k,detail,role)={
      set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
      line(length:95%,stroke:.5pt)
      if named and has(get(k)){strong(get(k));linebreak()}
      role
      if named and has(get(detail)){linebreak();get(detail)}
    }
    grid(columns:(1fr,1fr),column-gutter:10mm,align:left+top,
      if named and has(get("joint_advisor")){sign("joint_advisor","joint_details",[JOINT SUPERVISOR])}else{[]},
      sign("advisor","advisor_details",[SUPERVISOR]))
  }
  next()
  if has(s("abstract")){
    front-h([ABSTRACT])
    s("abstract")
    next()
  }
  if named and has(s("acknowledgements")){
    front-h([ACKNOWLEDGEMENT],listed:false)
    s("acknowledgements")
    v(1fr)
    align(right,{line(length:42%,stroke:.45pt);upper(candidate)})
    next()
  }
  let outline-row(e)=link(e.element.location(),block(width:100%,above:0pt,below:lead,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    let app-entry=e.element.func()==heading and e.level==1 and e.element.supplement==[Appendix]
    let main=e.element.func()==heading and e.level==1 and e.element.numbering!=none and not app-entry
    let prefix=e.prefix()
    let label=if app-entry{strong([APPENDIX #prefix #if e.element.body!=bare-app{upper(e.body())}])}else if main{strong(upper(e.body()))}else if e.level==1{strong(e.body())}else{[#prefix #e.body()]}
    grid(columns:(33mm,1fr,23mm),column-gutter:5pt,align:(center+top,left+top,center+bottom),
      if main{strong(prefix)}else{[]},
      block(width:100%,inset:(left:if e.level>1{(e.level - 2)*6mm}else{0pt}),label),
      e.page())
  }))
  front-h([TABLE OF CONTENTS],listed:false)
  {
    grid(columns:(33mm,1fr,23mm),align:center+top,column-gutter:5pt,strong[CHAPTER NO.],strong[TITLE],strong[PAGE NO.])
    v(12.75pt)
    show outline.entry:e=>outline-row(e)
    outline(title:none,depth:5)
  }
  next()
  let listing(title,target,no)=context if query(target).len()>0{
    front-h(title)
    grid(columns:(33mm,1fr,23mm),column-gutter:5pt,align:center+top,strong(no),strong[TITLE],strong[PAGE NO.])
    v(12.75pt)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      grid(columns:(33mm,1fr,23mm),column-gutter:5pt,align:(center+top,left+top,center+bottom),e.prefix(),e.body(),e.page())
    }))
    outline(title:none,target:target)
    next()
  }
  listing([LIST OF TABLES],figure.where(kind:table),[TABLE NO.])
  listing([LIST OF FIGURES],figure.where(kind:image),[FIGURE NO.])
  if has(s("symbols")) or has(s("abbreviations")){
    front-h([LIST OF SYMBOLS AND ABBREVIATIONS])
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    if has(s("symbols")){s("symbols")}
    if has(s("abbreviations")) and has(s("symbols")){parbreak()}
    if has(s("abbreviations")){s("abbreviations")}
    next()
  }
  set page(numbering:"1",number-align:top+right,footer:[],header:context{
    let first=query(metadata.where(value:"anna-body-start")).any(m=>m.location().page()==here().page())
    align(right,text(size:fs,if first{[1]}else{counter(page).display("1")}))
  })
  counter(page).update(1)
  metadata("anna-body-start")
  counter(heading).update(0)
  set heading(numbering:"1.1")
  show heading:set text(font:latin-serif,size:fs,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:pitch,below:fs*1.3,sticky:true)
  show heading.where(level:1):set heading(supplement:[Chapter])
  show heading.where(level:1):set block(above:0pt,below:0pt,sticky:true)
  show heading.where(level:1):h=>{
    v(15mm)
    align(center,context [CHAPTER #counter(heading).display("1")])
    v(fs*2)
    align(center,upper(h.body))
    v(4*fs)
  }
  show heading.where(level:2):h=>block(width:100%,sticky:true,above:pitch,below:fs*1.3,context [#counter(heading).display(h.numbering) #upper(h.body)])
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:single)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:fs)
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:fs*2.45,below:fs*2.45)
  set table(align:left+top)
  show table.cell:set text(size:fs)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
  show quote.where(block:true):q=>block(inset:(x:15mm),{
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:true)
    q.body
    if q.attribution!=none{align(right,q.attribution)}
  })
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Equation])
  let segments(body)={
    let seg=()
    let title=none
    let carry=()
    let data=()
    let empty(x)=x in ([],[ ]) or x.func()==parbreak
    for x in body.at("children",default:(body,)){
      if x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1{
        let k=data.enumerate().filter(p=>not empty(p.last())).last(default:none)
        let markers=if k!=none and k.last().func()==(context []).func(){data.slice(k.first())}else{()}
        if markers.len()>0{data=data.slice(0,k.first())}
        if title!=none or data.any(x=>not empty(x)){seg.push((title,carry,data))}
        title=x
        carry=markers
        data=()
      }else{data.push(x)}
    }
    if title!=none or data.len()>0{seg.push((title,carry,data))}
    seg
  }
  let reset()={
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
  }
  if has(s("body")){
    for (i,(h,markers,data)) in segments(s("body")).enumerate(){
      if h!=none{
        if i>0{next()}
        reset()
        markers.join()
        h
      }
      data.join()
    }
  }
  if has(s("appendix")){
    next()
    {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[#ns.pos().first()]}else{numbering("1.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):h=>{
        v(15mm)
        align(center,context [APPENDIX #counter(heading).display("1")])
        v(2*fs)
        align(center,if h.body==bare-app{[]}else{upper(h.body)})
        v(4*fs)
      }
      set figure(numbering:n=>[A #counter(heading).get().first().#n])
      set math.equation(numbering:n=>[(A #counter(heading).get().first().#n)])
      for (i,(h,markers,data)) in segments(s("appendix")).enumerate(){
        if i>0{next()}
        reset()
        markers.join()
        if h!=none{h}else{heading(level:1,bare-app)}
        data.join()
      }
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    {show heading.where(level:1):h=>h.body;front-h([REFERENCES])}
    v(4*fs)
    render-bib(s("bibliography"),size:fs,leading:single,entry-spacing:single,hanging-indent:0pt)
  }
  for (k,label) in (("publications",[LIST OF PUBLICATIONS/PATENTS]),("published-papers",[PUBLISHED PAPERS]),("plagiarism-report",[THESIS PLAGIARISM REPORT])){
    if named and has(s(k)){
      next()
      {show heading.where(level:1):h=>h.body;front-h(label)}
      v(4*fs)
      s(k)
    }
  }
}
