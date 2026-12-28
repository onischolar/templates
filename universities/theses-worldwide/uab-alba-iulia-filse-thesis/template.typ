#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let en=meta.lang_code=="en"
  let tr(a,b)=if en{b}else{a}
  let bare-app=[#tr([Anexa],[Appendix])#metadata("oni-bare-appendix")]
  let degree=get("degree",d:"bachelor")
  let kind=if degree=="master"{[LUCRARE DE DISERTAȚIE]}else{[LUCRARE DE LICENȚĂ]}
  let lead=8.7pt
  let pitch=20.7pt
  let single=1.8pt
  let plain(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join()}else{""}
  show: oni-academic-defaults.with(continued:(none,tr([Continuare],[Continued]),tr([Continuare],[Continued])),repeat-caption:true,mark-first:true)
  set document(title:meta.title,author:if has(candidate){(candidate,)}else{()})
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:tr("ro","en"),region:tr("RO","GB"),fill:black)
  set page(paper:"a4",margin:(left:25mm,right:20mm,y:20mm),numbering:none,header:none,footer:none)
  set par(first-line-indent:(amount:1.25cm,all:true),leading:lead,spacing:lead,justify:true)
  let cover(inner:false)={
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    set text(weight:"bold")
    align(center,{
      v(20pt)
      [MINISTERUL EDUCAȚIEI ȘI CERCETĂRII]
      linebreak()
      [UNIVERSITATEA „1 DECEMBRIE 1918” DIN ALBA IULIA]
      if has(get("specialization")){linebreak();[SPECIALIZAREA #upper(get("specialization"))]}
      linebreak()
      [FORMA DE ÎNVĂȚĂMÂNT #get("study_form",d:"ZI")]
      v(112pt)
      block(width:100%,{
        set text(size:14pt,top-edge:14pt,bottom-edge:0pt)
        set par(leading:4pt,spacing:4pt)
        if inner{meta.title}else{kind}
      })
    })
    v(158pt)
    grid(columns:(1fr,1fr),align:(left+top,right+top),column-gutter:10mm,
      [COORDONATOR ȘTIINȚIFIC\ #if named{get("supervisor")}],
      block(width:100%,{v(26pt);align(right,[ABSOLVENT\ #candidate])}))
    v(1fr)
    align(center,[ALBA IULIA #get("year")])
    v(20pt)
  }
  cover()
  pagebreak()
  // The university explicitly requires one entirely blank leaf after the hard cover.
  pagebreak()
  counter(page).update(1)
  cover(inner:true)
  pagebreak()
  // The title leaf is counted as page 1. The actual folios run from the title leaf through the references.
  set page(numbering:"1",footer-descent:3.27mm,footer:context align(center,counter(page).display("1")))
  set heading(numbering:"1.1.1.1",supplement:tr([Capitolul],[Chapter]))
  show heading:set text(size:12pt,weight:"bold",top-edge:12pt,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:pitch,below:pitch,sticky:true)
  show heading:set align(center)
  show heading.where(level:1):h=>block(width:100%,above:0pt,below:pitch,sticky:true,align(center,{
    if h.numbering!=none{
      [#tr([CAPITOLUL],[CHAPTER]) #context counter(heading).display(h.numbering)]
      linebreak()
    }
    upper(h.body)
  }))
  let section(t,content,listed:true,owned-heading:false)={
    pagebreak(weak:true)
    let slot-nodes=if content.has("children"){content.children}else{(content,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:listed);it}}else{it}
    }
    }else{
      heading(numbering:none,outlined:listed,t)
      content
    }
  }
  if named and has(s("declaration")){section([Declarație de onestitate],s("declaration"),listed:false)}
  if named and has(s("acknowledgements")){section([Mulțumiri],s("acknowledgements"),listed:false)}
  pagebreak(weak:true)
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    strong(tr([Cuprins],[Contents]))
    v(lead)
    show outline.entry.where(level:1):e=>link(e.element.location(),block(width:100%,above:0pt,below:lead,{
      if e.element.numbering!=none{
        strong([#tr([CAPITOLUL],[CHAPTER]) #e.prefix()])
        linebreak()
        strong(upper(e.body()))
      }else{e.body()}
      [ #box(width:1fr,repeat[.]) #e.page()]
    }))
    outline(title:none,depth:4,indent:1.25cm,target:selector(heading.where(outlined:true)).before(<uab-appendix-begin>))
  }
  let chapter=n=>[#counter(heading).get().first().#n]
  set figure(numbering:chapter,gap:4pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabel nr.],[Table No.]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    if c.position==top{
      align(center,strong(c.body))
      if c.numbering!=none{align(right,[#c.supplement #c.counter.display(c.numbering)])}
      v(4pt)
    }else{
      align(center,[#if c.numbering!=none{[#c.supplement #c.counter.display(c.numbering) ]}#c.body])
    }
  })
  show: oni-figures.with(layout:p=>{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    if p.above{p.captions;p.body}else{p.body;p.captions}
    if p.note!=none{
      block(width:100%,above:single,{
        set par(first-line-indent:0pt,leading:single,spacing:single,justify:true)
        align(left,emph(p.note))
      })
    }
    p.footnotes
  })
  set table(align:center+top,stroke:1pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:tr([Ecuația],[Equation]))
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:true)
  if has(s("abbreviations")){section(tr([Lista abrevierilor],[List of abbreviations]),s("abbreviations"))}
  if has(s("introduction")){section(tr([Introducere],[Introduction]),s("introduction"),owned-heading:true)}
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
  counter(heading).update(0)
  if has(s("body")){
    for (h,pre,b) in groups(s("body")){
      if h!=none{
        pagebreak(weak:true)
        if lower(plain(h.body)) in ("introducere","introduction","concluzii","concluzii și recomandări","concluzii şi recomandări","concluzii și propuneri","concluzii şi propuneri","concluzii și implicații","concluzii generale","conclusion","conclusions","conclusions and recommendations"){
          set heading(numbering:none)
          pre.join()
          h
          b.join()
        }else{reset();pre.join();h;b.join()}
      }else{b.join()}
    }
  }
  if has(s("conclusion")){section(tr([Concluzii și propuneri],[Conclusions and recommendations]),s("conclusion"),owned-heading:true)}
  if has(s("abstract")){
    section(tr([Rezumat],[Abstract]),{
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();[#tr([Cuvinte-cheie:],[Keywords:]) #meta.keywords_list.join(", ")]}
    })
  }
  if has(s("abstract-en")){
    section([Abstract],{
      set text(lang:"en")
      s("abstract-en")
      if meta.keywords_en_list.len()>0{parbreak();[Keywords: #meta.keywords_en_list.join(", ")]}
    })
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    section(tr([Bibliografie],[References]),render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:1.25cm))
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    heading(numbering:none,tr([Lista anexelor],[List of appendices]))
    {
      set par(first-line-indent:0pt,justify:false)
      show outline.entry:e=>link(e.element.location(),block([#tr([Anexa],[Appendix]) #e.prefix() — #if e.element.body!=bare-app{e.body()}]))
      outline(title:none,target:heading.where(numbering:"1",level:1),depth:1)
    }
    [#metadata(none) <uab-appendix-begin>]
    pagebreak(weak:true)
    set page(numbering:none,footer:none)
    {
      counter(heading).update(0)
      set heading(numbering:"1",supplement:tr([Anexa],[Appendix]))
      show heading.where(level:1):h=>block(width:100%,above:0pt,below:pitch,sticky:true,align(center,[#tr([Anexa],[Appendix]) #context counter(heading).display(h.numbering) — #if h.body!=bare-app{h.body}]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      for (h,pre,b) in groups(s("appendix")){
        pagebreak(weak:true)
        reset()
        pre.join()
        if h!=none{h}else{heading(level:1,bare-app)}
        b.join()
      }
    }
  }else{[#metadata(none) <uab-appendix-begin>]}
}
