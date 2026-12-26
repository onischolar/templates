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
  let mode=get("mode",d:"master-thesis")
  let doctoral=mode in ("doctor","doctor-article")
  let en=meta.lang_code=="en"
  let tr(a,b)=if en{b}else{a}
  let f=if get("font",d:"serif")=="sans"{("Arial",)+latin-sans}else{latin-serif}
  let indent=get("paragraph",d:"spacing")=="indent"
  let fs=12pt
  let lead=8.7pt
  let single=1.8pt
  let pitch=20.7pt
  let odd()={
    metadata("usfx-before-odd")
    pagebreak(to:"odd",weak:false)
  }
  let blank-leaf()=query(metadata.where(value:"usfx-before-odd")).any(m=>calc.odd(m.location().page()) and m.location().page()+1==here().page())
  let plain(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join()}else{""}
  let closes(h)=lower(plain(h.body)) in ("conclusiones y recomendaciones","recomendaciones","conclusiones","conclusions and recommendations","conclusions","recommendations")
  show: oni-academic-defaults.with(continued:(none,tr([Continuación],[Continued]),tr([Continuación],[Continued])),repeat-caption:true,mark-first:true)
  set document(title:meta.title,author:if has(candidate){(candidate,)}else{()})
  set text(font:f,size:fs,lang:tr("es","en"),region:tr("BO","GB"),top-edge:fs,bottom-edge:0pt,fill:black)
  set par(first-line-indent:if indent{1.27cm}else{0pt},leading:lead,spacing:if indent{lead}else{pitch},justify:true)
  set page(paper:"us-letter",margin:(inside:3.81cm,outside:2.54cm,y:2.54cm),binding:left,numbering:"I",header:none,footer:none,header-ascent:1.27cm)
  let logo()={
    if named and has(s("cover-logo")){
      show figure:set figure(numbering:none,outlined:false)
      show figure.caption:none
      show image:set image(height:6.5cm,fit:"contain")
      show figure:f=>{let p=oni-parts(f);if p==none{f}else{p.body}}
      s("cover-logo")
    }else{
      block(height:6.5cm,width:100%,align(center+horizon,strong([UNIVERSIDAD MAYOR REAL Y PONTIFICIA DE\ SAN FRANCISCO XAVIER\ DE CHUQUISACA])))
    }
  }
  let sized(c,sz,weight:"bold")={
    set text(size:sz,top-edge:sz,bottom-edge:0pt,weight:weight)
    set par(first-line-indent:0pt,leading:sz*.15,spacing:sz*.15,justify:false)
    c
  }
  {
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    align(center,{
      v(27pt)
      logo()
      v(54pt)
      sized(meta.title,18pt)
      v(54pt)
      sized(candidate,16pt)
      v(24pt)
      sized(if doctoral{tr([Tutor(a) o Tutores:],[Supervisor(s):])}else{tr([Tutor(a):],[Supervisor:])},16pt,weight:"regular")
      linebreak()
      sized(priv("supervisor"),16pt)
      if doctoral and has(priv("co_supervisor")){linebreak();sized(priv("co_supervisor"),16pt)}
      v(if doctoral{24pt}else{48pt})
      sized([#if doctoral{tr([Doctorado en],[Doctorate in])}else{tr([Maestría en],[Master’s in])} #get("programme")],14pt)
      v(21pt)
      sized(get("year"),14pt)
    })
  }
  let top-title(title,listed:true,visible:true)={
    v(100pt)
    show heading:set text(size:20pt,top-edge:20pt,bottom-edge:0pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:true)
    show heading:set block(above:0pt,below:25pt,sticky:true)
    if visible{heading(level:1,numbering:none,outlined:listed,title)}else{
      show heading:h=>v(20pt)
      heading(level:1,numbering:none,outlined:listed,title)
    }
  }
  if named{
    odd()
    top-title(tr([Declaración de originalidad y derechos de autor],[Declaration of originality and copyright]))
    if has(s("declaration")){s("declaration")}else{
      if en{
        [I declare that this academic work is original and that the ideas and work of others have been identified by appropriate citations.]
        parbreak()
        [I have obtained the required written permission to include confidential material, where applicable.]
        parbreak()
        [I authorise the competent authorities of USFX to review the work for academic integrity and to make it available in the institutional repository.]
        parbreak()
        [I consent to publication of this work, in whole or part, respecting the author’s intellectual property.]
      }else{
        [Declaro que este trabajo académico es original y que la información procedente de otros autores ha sido reconocida mediante las citas correspondientes.]
        parbreak()
        [En caso de utilizar información confidencial, manifiesto haber obtenido por escrito los permisos necesarios para incorporarla.]
        parbreak()
        [Autorizo a las instancias competentes de la USFX a evaluar la integridad académica del trabajo y ponerlo a disposición en su repositorio institucional.]
        parbreak()
        [Doy mi consentimiento para su publicación total o parcial, respetando la propiedad intelectual de quien lo realiza.]
      }
    }
    v(pitch)
    [#dash(candidate)]
    linebreak()
    dash(priv("declaration_date"))
    if has(s("dedication")){
      odd()
      top-title(tr([Dedicatoria],[Dedication]),visible:false)
      v(3*pitch)
      block(inset:(left:7.5cm),emph(s("dedication")))
    }
    if has(s("acknowledgements")){
      odd()
      top-title(tr([Agradecimientos],[Acknowledgements]))
      s("acknowledgements")
    }
  }
  odd()
  let rule-header(value)=block(width:100%,{
    set text(size:11pt,top-edge:11pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
    context align(if calc.odd(here().page()){right}else{left},value)
    line(length:100%,stroke:.5pt)
  })
  set page(header:context if not blank-leaf(){rule-header(counter(page).display("I"))})
  top-title(tr([Contenido],[Contents]))
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(right,strong(tr([Página],[Page])))
    v(4pt)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:lead,inset:(left:(e.level - 1)*3mm),{
      grid(columns:(1fr,auto),align:(left+top,right+top),column-gutter:3pt,
        [#if e.level==1{strong([#e.prefix() #e.body()])}else{[#e.prefix() #e.body()]} #box(width:1fr,repeat[.])],e.page())
    }))
    outline(title:none,depth:4)
  }
  let listing(title,target)=context if query(target).len()>0{
    odd()
    top-title(title)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(right,strong(tr([Página],[Page])))
    v(4pt)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:lead,{
      grid(columns:(1fr,auto),align:(left+top,right+top),column-gutter:3pt,[#strong(e.prefix()) #e.body() #box(width:1fr,repeat[.])],e.page())
    }))
    outline(title:none,target:target)
  }
  listing(tr([Lista de figuras],[List of figures]),figure.where(kind:image))
  listing(tr([Lista de tablas],[List of tables]),figure.where(kind:table))
  if has(s("abbreviations")) or has(s("symbols")){
    odd()
    top-title(tr([Lista de abreviaturas y símbolos],[List of abbreviations and symbols]))
    if has(s("abbreviations")){s("abbreviations")}
    if has(s("abbreviations")) and has(s("symbols")){parbreak()}
    if has(s("symbols")){s("symbols")}
  }
  if has(s("abstract")){
    odd()
    top-title(tr([Resumen],[Abstract]))
    s("abstract")
    if meta.keywords_list.len()>0{
      v(lead)
      [#strong(tr([Palabras clave:],[Keywords:])) #meta.keywords_list.join("; ")]
    }
  }
  if has(s("abstract-en")){
    odd()
    set text(lang:"en")
    top-title([Abstract])
    s("abstract-en")
    let words=if meta.keywords_en_list.len()>0{meta.keywords_en_list.join("; ")}else{get("keywords_en")}
    if has(words){v(lead);[#strong[Keywords:] #words]}
  }
  odd()
  set page(numbering:"1",header:context{
    if not blank-leaf() and not query(metadata.where(value:"usfx-no-folio")).any(m=>m.location().page()==here().page()){
      rule-header(counter(page).display("1"))
    }
  })
  counter(page).update(1)
  counter(heading).update(0)
  let hnum(..ns)={
    let n=ns.pos()
    if n.len()==4{[▪]}else if n.len()>4{[○]}else{numbering("1.1.",..n)}
  }
  set heading(numbering:hnum,supplement:tr([Sección],[Section]))
  show heading:set text(weight:"bold",size:fs,top-edge:fs,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:single,spacing:single,justify:true)
  show heading:set block(above:20pt,below:10pt,sticky:true)
  show heading.where(level:2):set text(size:16pt,top-edge:16pt)
  show heading.where(level:3):set text(size:14pt,top-edge:14pt)
  show heading.where(level:1):h=>block(width:100%,sticky:true,above:0pt,below:25pt,{
    v(100pt)
    set text(size:20pt,top-edge:20pt,bottom-edge:0pt,weight:"bold")
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:true)
    [#if h.numbering!=none{context counter(heading).display(h.numbering);[ ]}#h.body]
  })
  let chapter=n=>[#counter(heading).get().first().#n]
  set figure(numbering:chapter,gap:single)
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    let cs=if c.position==top{10pt}else{12pt}
    set text(size:cs,top-edge:cs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:cs*.15,spacing:cs*.15,justify:false)
    align(center,[#if c.numbering!=none{strong([#c.supplement #c.counter.display(c.numbering). ])}#c.body#if not plain(c.body).ends-with("."){[.]}])
    if c.position==top{v(4pt)}
  })
  show: oni-figures.with(layout:p=>{
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    if p.above{p.captions;p.body}else{p.body;p.captions}
    if p.note!=none{block(width:100%,above:single,align(left,text(size:10pt,p.note)))}
    p.footnotes
  })
  set table(stroke:(_,y)=>if y==0{(top:1.5pt,bottom:1.5pt)},align:center+top)
  show table.cell:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  show table.header:set text(weight:"bold")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:true)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:tr([Ecuación],[Equation]))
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
    metadata("usfx-no-folio")
    for (i,(h,pre,b)) in groups(s("body")).enumerate(){
      if h!=none{
        if i>0{odd()}
        metadata("usfx-no-folio")
        if closes(h){
          set heading(numbering:none)
          pre.join()
          h
          b.join()
        }else{
          reset()
          pre.join()
          h
          b.join()
        }
      }else{b.join()}
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    odd()
    metadata("usfx-no-folio")
    heading(level:1,numbering:none,tr([Referencias bibliográficas],[References]))
    render-bib(s("bibliography"),size:fs,leading:lead,entry-spacing:lead,hanging-indent:1.27cm)
  }
  if has(s("appendix")){
    odd()
    {
      let collection=groups(s("appendix"))
      counter(heading).update(0)
      let anum(..ns)={
        let n=ns.pos()
        if n.len()==4{[▪]}else if n.len()>4{[○]}else{numbering("A.1.",..n)}
      }
      set heading(numbering:anum,supplement:tr([Anexo],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      for (i,(h,pre,b)) in collection.enumerate(){
        if i>0{odd()}
        let letter=numbering("A",i+1)
        set page(numbering:n=>letter+"-"+str(n),header:context{
          if not blank-leaf() and not query(metadata.where(value:"usfx-no-folio")).any(m=>m.location().page()==here().page()){
            rule-header(letter+"-"+str(counter(page).get().first()))
          }
        })
        counter(page).update(1)
        metadata("usfx-no-folio")
        reset()
        pre.join()
        if h!=none{h}else{heading(level:1,[])}
        b.join()
      }
    }
  }
}
