#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let phd=g("degree")=="phd"
  let degree=if phd{"Doctor of Philosophy"}else{"Master of Philosophy"}
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=seq(slots.body)
  let real=body.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let heads=body.any(x=>x!=none and x.func()==heading)
  let full= (
    real or has("abstract") or has("declaration")
    or has("symbols")
    or has("bibliography")
    or has("appendix")
    or (not meta.is_blind and (has("acknowledgements") or has("vita")))
  )
  let lead=if phd{15.6pt}else{8.7pt}
  let front-margin=if phd{(x:90pt,y:72pt)}else{(x:99.4pt,y:71.4pt)}
  let body-margin=if phd{(x:72pt,y:72pt)}else{front-margin}
  let front-paper=(paper:"a4",margin:front-margin,header:none)
  let main-paper=(paper:"a4",margin:body-margin,header:none)
  let folio(fmt)=context align(center,text(numbering(fmt,counter(page).get().first()),font:latin-serif,size:12pt))
  let centered(c,size:12pt,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:if phd{15pt}else{8.7pt},spacing:0pt)
    text(c,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  set document(title:if meta.title==""{"Thesis"}else{meta.title},author:if candidate==""{()}else{(candidate,)})
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(width:100%,sticky:true,above:lead,below:7pt,align(if phd{left}else{center},p.captions))
      p.body
    }else{
      p.body
      block(width:100%,above:7pt,below:lead,align(if phd{left}else{center},p.captions))
    }
    if p.note!=none{block(above:6pt,align(left,text(p.note,size:12pt)))}
    p.footnotes
  })
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:if phd{(amount:36pt,all:true)}else{0pt},leading:lead,spacing:lead)
  if not meta.is_blind and has("acceptance"){
    page(..front-paper,numbering:none,footer:none,s("acceptance"))
  }
  page(paper:"a4",margin:(x:if phd{90pt}else{72pt},top:72pt,bottom:90pt),header:none,footer:none,numbering:none,{
    set par(first-line-indent:0pt,justify:false,leading:if phd{15pt}else{8.7pt},spacing:0pt)
    if phd{v(45pt)}
    centered(meta.title,size:if phd{16pt}else{12pt},bold:true)
    v(1fr)
    centered(candidate,size:if phd{16pt}else{12pt},bold:true)
    v(1fr)
    centered([A thesis submitted in partial fulfilment of the requirements],size:if phd{14pt}else{12pt},bold:not phd)
    centered([for the degree of],size:if phd{14pt}else{12pt},bold:not phd)
    centered(degree,size:if phd{14pt}else{12pt},bold:not phd)
    v(1fr)
    if not meta.is_blind{
      centered([Principal Supervisor:],size:if phd{14pt}else{12pt},bold:not phd)
      centered(g("supervisor"),size:if phd{14pt}else{12pt},bold:not phd)
      if g("co_supervisor")!=""{
        centered([Co-supervisor:],size:if phd{14pt}else{12pt},bold:not phd)
        centered(g("co_supervisor"),size:if phd{14pt}else{12pt},bold:not phd)
      }
    }
    v(1fr)
    centered(g("date"),size:if phd{14pt}else{12pt},bold:not phd)
    v(if phd{35pt}else{27pt})
  })
  let front-heading(title,listed:true,below:lead)={
    show heading:it=>block(sticky:true,above:0pt,below:below,centered(it.body,bold:true))
    heading(title,numbering:none,outlined:listed)
  }
  if full{
    set page(..front-paper,footer:folio("i"),footer-descent:if phd{8pt}else{20.5pt},numbering:"i")
    counter(page).update(1)
    if not meta.is_blind{
      v(if phd{22pt}else{16pt})
      front-heading([DECLARATION],below:if phd{24pt}else{lead+12pt})
      if has("declaration"){s("declaration")}else{
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        [I hereby declare that this thesis represents my own work which has been done after registration for the degree of #(if phd{"PhD"}else{"MPhil"}) at Hong Kong Baptist University, and has not been previously included in a thesis or dissertation submitted to this or any other institution for a degree, diploma or other qualifications.]
        parbreak()
        [I have read the University’s current research ethics guidelines, and accept responsibility for the conduct of the procedures in accordance with the University’s Research Ethics Committee (REC). I have attempted to identify all the risks related to this research that may arise in conducting this research, obtained the relevant ethical and/or safety approval (where applicable), and acknowledge my obligations and the rights of the participants.]
        v(if phd{138pt}else{137pt})
        align(right,block({
          set par(first-line-indent:0pt,justify:false,leading:if phd{19.2pt}else{8.7pt},spacing:0pt)
          [Signature: #line(length:46mm,stroke:.5pt)]
          parbreak()
          [Date: #g("date")]
        }))
      }
      pagebreak(weak:true)
    }
    if has("abstract"){
      front-heading([ABSTRACT],below:if phd{32.8pt}else{lead})
      {set par(first-line-indent:0pt,leading:if phd{19.2pt}else{8.7pt},spacing:lead);s("abstract")}
      if meta.keywords_list.len()>0{parbreak();block({set par(first-line-indent:0pt);[Keywords: #meta.keywords_list.join("; ")]})}
      if has("acknowledgements") or heads or real{pagebreak(weak:true)}
    }
    if not meta.is_blind and has("acknowledgements"){
      front-heading([ACKNOWLEDGEMENTS])
      {set par(leading:if phd{6pt}else{8.7pt},spacing:lead);s("acknowledgements")}
      if heads or real{pagebreak(weak:true)}
    }
    if heads{
      front-heading(if phd{[TABLE OF CONTENTS]}else{[Table of Contents]})
      show outline.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      outline(title:none,depth:4,indent:12pt)
      context{
        if query(figure.where(kind:table)).len()>0{
          pagebreak(weak:true)
          front-heading(if phd{[LIST OF TABLES]}else{[List of Tables]},listed:true)
          outline(target:figure.where(kind:table),title:none,indent:0pt)
        }
        if query(figure.where(kind:image)).len()>0{
          if not phd{pagebreak(weak:true)}else{v(12pt)}
          front-heading(if phd{[LIST OF FIGURES]}else{[List of Figures]},listed:true)
          outline(target:figure.where(kind:image),title:none,indent:0pt)
        }
      }
    }
    if has("symbols"){
      context{if phd and heads and (query(figure.where(kind:table)).len()>0 or query(figure.where(kind:image)).len()>0){v(12pt)}else{pagebreak(weak:true)}}
      front-heading(if phd{[LIST OF ABBREVIATIONS]}else{[List of Abbreviations]})
      s("symbols")
    }
    if real{pagebreak(weak:true)}
  }
  set page(..main-paper,footer:if real{folio("1")}else{none},footer-descent:if phd{22pt}else{20.5pt},numbering:if real{"1"}else{none})
  if real{counter(page).update(1)}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{[Chapter #n.first()]}else{numbering("1.1",..n)}
  })
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:lead,spacing:0pt)
  set par(spacing: lead + if phd{0pt}else{(lead + 12pt) / 2})
  show heading:set block(above: lead + ((lead + 12pt) / 2),below:lead,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:12pt,below:lead,sticky:true)
  let chapter-num(n)=[#calc.max(1,counter(heading).get().first()).#n]
  let figure-num=if phd{"1"}else{chapter-num}
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:figure-num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Table],numbering:figure-num,gap:6pt)
  show figure.caption:set text(size:12pt,style:"italic")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:lead,spacing:0pt)
  show figure.caption:set align(if phd{left}else{center})
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  set figure.caption(separator:if phd{linebreak()}else{h(0.4em)})
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set math.equation(numbering:if phd{"(1)"}else{n=>[(#chapter-num(n))]},number-align:right)
  set footnote(numbering:"1")
  let started=false
  let reset()={
    if not phd{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
  }
  for x in body{
    if x==none{continue}
    if x.func()==heading and x.at("depth",default:1)==1{
      if started{pagebreak(weak:true)}
      reset()
    }
    if x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none){started=true}
    x
  }
  let end-section(title)={pagebreak(weak:true);heading(title,numbering:none,outlined:true)}
  if has("bibliography"){
    end-section(if phd{[REFERENCES]}else{[References]})
    render-bib(slots.bibliography,size:12pt,leading:4pt,entry-spacing:lead,hanging-indent:36pt)
  }
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[Appendix #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    let app-num(n)=numbering("A.1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(numbering:if phd{"1"}else{app-num})
    show figure.where(kind:table):set figure(numbering:if phd{"1"}else{app-num})
    set math.equation(numbering:if phd{"(1)"}else{n=>[(#app-num(n))]})
    let children=seq(s("appendix"))
    if not children.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading([Appendix],numbering:none)}
    let first=true
    for x in children{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{
        if not first{pagebreak(weak:true)}
        first=false
        reset()
      }
      x
    }
  }
  if not meta.is_blind and has("vita"){
    end-section([CURRICULUM VITAE])
    s("vita")
  }
}
