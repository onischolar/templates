#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let latex=g("manuscript_layout",d:"word")=="latex"
  let serif=("Times New Roman",)+latin-serif
  let sans=("Helvetica",)+latin-sans
  let name(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let af(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let units=au.map(af).flatten()
  let keys=units.map(u=>u.name).dedup()
  let unit(k)={
    let u=units.find(u=>u.name==k and has(u.at("name_en",default:"")))
    if u==none{k}else{u.name_en}
  }
  let color-title=rgb("#00386C")
  let color-first=if latex{color-title}else{rgb("#002060")}
  let color-second=rgb("#58595B")
  let masthead()={
    set text(font:sans,size:if latex{8pt}else{7pt})
    set par(justify:false,first-line-indent:0pt,leading:if latex{1.5pt}else{1.4pt},spacing:0pt)
    [BULLETIN OF THE POLISH ACADEMY OF SCIENCES\ TECHNICAL SCIENCES]
    if latex{linebreak()}else{parbreak()}
    if named and has(g("doi")){[DOI: #g("doi")]}else{v(if latex{9.5pt}else{8.4pt})}
  }
  let shorten(t)={
    if t.len()<=60{t}else{
      let words=t.split(" ")
      let sizes=range(1,words.len()+1).filter(i=>words.slice(0,i).join(" ").len()<=60)
      if sizes.len()>0{words.slice(0,sizes.last()).join(" ")+"…"}else{"…"}
    }
  }
  let run-title=shorten(if has(g("running_title")){g("running_title")}else{meta.title})
  let run-author=if au.len()==0{""}else{shorten(if au.len()>2{name(au.first())+" et al."}else{au.map(name).join(", ")})}
  set document(title:meta.title,author:au.map(name))
  set page(paper:"a4",columns:2,
    margin:if latex{(left:15.4mm,right:14.6mm,top:24mm,bottom:32mm)}else{(x:15.2mm,top:25mm,bottom:27.5mm)},
    header-ascent:1pt,
    header:context if latex{
      block(width:100%,height:27pt,{
        let p=counter(page).get().first()
        if p==1{place(top+left,dy:1.5pt,masthead())}
        else{
          place(top+center,dy:5.5pt,text(font:serif,size:if calc.even(p){9pt}else{10pt},style:if calc.even(p){"normal"}else{"italic"},if calc.even(p){run-author}else{run-title}))
        }
      })
    },
    footer-descent:if latex{12.5pt}else{30.5pt},
    footer:context{
      let p=counter(page).get().first()
      let side=if not latex{right}else if p==1{center}else if calc.even(p){left}else{right}
      align(side,text(size:if latex and p>1{8pt}else{10pt},counter(page).display()))
    })
  set columns(gutter:if latex{14pt}else{17.6pt})
  set text(font:serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:(amount:10pt,all:true))
  let num(..ns)={
    let n=ns.pos()
    if not latex{numbering("1.1.",..n)}
    else if n.len()==1{numbering("1.",n.last())}
    else if n.len()==2{numbering("A.",n.last())}
    else if n.len()==3{numbering("1)",n.last())}
    else{numbering("a)",n.last())}
  }
  set heading(numbering:num)
  show heading:set text(font:sans,size:9pt,weight:"bold",fill:color-second)
  show heading:set par(justify:false,first-line-indent:0pt,leading:3pt)
  show heading:set block(width:100%,sticky:true,above:12pt,below:4pt)
  show heading.where(level:1):set text(fill:color-first)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:2):set text(style:if latex{"italic"}else{"normal"})
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:end,supplement:[Eq.])
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.form=="normal" and r.supplement==auto{
      link(r.target,[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])
    }else{r}
  }
  show figure:set block(above:7pt,below:7pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,above:5pt,below:5pt,align(if c.kind==table{center}else{left},c))
  // Both official samples distinguish the colored sans-serif label from the caption text.
  show: oni-figures.with(layout:p=>{
    let cap=block(width:100%,sticky:p.kind==table,above:5pt,below:5pt,{
      set text(font:sans,size:8pt)
      set par(justify:false,first-line-indent:0pt,leading:1.5pt)
      let label=if p.number!=none{
        text(weight:"bold",fill:if p.kind==table and not latex{color-first}else{color-title},
          if p.kind==table and not latex{smallcaps(p.number)}else{p.number})
      }
      align(if p.kind==table{center}else{left},[#if label!=none{[#label. ]}#p.title])
      if p.translated!=none{parbreak();align(if p.kind==table{center}else{left},p.translated)}
    })
    if p.kind==table{p.words;cap;p.body}else{p.body;cap}
    if p.note!=none{block(width:100%,above:4pt,below:6pt,align(left,text(size:8pt,p.note)))}
    p.footnotes
  })
  show table:set text(size:8pt)
  set table(align:left+top,inset:3pt)
  show table:set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
  let centered(c)=block(width:100%,align(center,c))
  let field(label,content)=if has(content){heading(numbering:none,label);content}
  let front()={
    set par(justify:false,first-line-indent:0pt,leading:if latex{1.5pt}else{1.4pt},spacing:0pt)
    if latex{v(14pt)}else{masthead()}
    block(width:100%,above:if latex{0pt}else{26pt},below:if latex{17pt}else{20pt},align(center,{
      set par(justify:false,first-line-indent:0pt,leading:3pt)
      text(font:sans,size:22pt,weight:"bold",fill:color-title,hyphenate:false,meta.title)
    }))
    if au.len()>0{
      centered(text(font:sans,size:10pt,weight:"bold",au.map(a=>{
        let ix=af(a).map(u=>str(keys.position(k=>k==u.name)+1)).dedup()
        [#name(a)#if ix.len()>0{super(ix.join(", "))}#if a.at("corresponding",default:false){super("*")}]
      }).join([, ],last:[ and ])))
      if keys.len()>0{
        for (i,k) in keys.enumerate(){
          v(if latex{if i==0{4pt}else{2pt}}else{if i==0{15.5pt}else{15pt}})
          centered(text(font:if latex{serif}else{sans},size:if latex{9pt}else{8pt},[#super(str(i+1)) #unit(k)]))
        }
      }
      v(if latex{10pt}else{2pt})
    }
    if has(s("abstract")){
      show footnote:f=>h(.25em)+[(#f.body)]
      block(width:100%,above:if latex{15pt}else{12pt},below:if latex{6pt}else{12pt},{
        set text(size:if latex{9pt}else{10pt})
        set par(justify:true,first-line-indent:0pt,leading:if latex{1.5pt}else{2pt})
        [#text(font:sans,weight:"bold",fill:color-title,[Abstract.]) #s("abstract")]
      })
    }
    if meta.keywords_list.len()>0{
      block(width:100%,above:if latex{4pt}else{6pt},below:if latex{6pt}else{14pt},text(size:if latex{9pt}else{10pt},[
        #text(font:sans,weight:"bold",fill:color-title,[Key words:]) #meta.keywords_list.join("; ")
      ]))
    }
  }
  let content-present=("introduction","body","conclusion","appendix","tables","figures","bibliography","competing-interests","ethics-statement","ai-declaration","figure-legends").any(k=>has(s(k))) or (named and (has(s("author-note")) or has(s("funding")) or has(g("funding_statement")) or has(s("acknowledgements")) or has(s("author-contributions"))))
  // Author correspondence belongs outside the full-width title float.
  let contacts=au.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
  let contact()=block(width:100%,{
    set text(size:8pt)
    set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    for a in contacts{
      [#text(style:"italic",[\*e-mail:]) #a.email];parbreak()
    }
  })
  if content-present{
    context if oni-exceeds-page(front(),columns:1,share:.55){page(columns:1,front())}
    else{place(top,scope:"parent",float:true,clearance:if latex{6pt}else{12pt},front())}
    if contacts.len()>0{
      context if oni-exceeds-page(contact(),columns:1,share:.25){contact()}
      else{place(bottom,float:true,clearance:5pt,contact())}
    }
  }else{page(columns:1,{front();if contacts.len()>0{contact()}})}
  counter(footnote).update(0)
  if named{s("author-note")}
  if has(s("introduction")){heading([Introduction]);s("introduction")}
  s("body")
  if has(s("conclusion")){heading([Conclusions]);s("conclusion")}
  s("tables")
  s("figures")
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1.")
    let n(i)=[#numbering("A",counter(heading).get().first())#i]
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>[(#n(i))])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    s("appendix")
  }
  field([Figure legends],s("figure-legends"))
  if named{
    if has(s("acknowledgements")) or has(s("funding")) or has(g("funding_statement")){
      heading(numbering:none,[Acknowledgements])
      if has(s("acknowledgements")){s("acknowledgements");parbreak()}
      if has(s("funding")){s("funding");parbreak()}
      if has(g("funding_statement")){g("funding_statement")}
    }
    field([Author contributions],s("author-contributions"))
  }
  field([Competing interests],s("competing-interests"))
  field([Ethical approval],s("ethics-statement"))
  field([AI declaration],s("ai-declaration"))
  if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:if latex{10pt}else{8pt},leading:if latex{2pt}else{1pt},entry-spacing:if latex{2pt}else{3.5pt},hanging-indent:5mm)
  }
}
