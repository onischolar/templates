#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let body-size=11pt
  let pitch=18pt
  let lead=pitch - body-size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:body-size,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let nfmt(..n)={
    let p=n.pos()
    let i=p.last()
    if p.len()==1{[#numbering("一",i)、]}
    else if p.len()==2{[（#numbering("一",i)）]}
    else if p.len()==3{[#i. ]}
    else{[（#i）]}
  }
  set heading(numbering:nfmt)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else if h.numbering==nfmt{nfmt(..counter(heading).at(h.location()))}else{[#numbering(h.numbering,..counter(heading).at(h.location())) ]}
    block(width:100%,sticky:true,above:pitch,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(left,text(font:zh-sans,size:if h.level==1{12pt}else{11pt},[#n#h.body]))
    })
  }
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:40%,stroke:.5pt),gap:4pt,clearance:10pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let full(c,font:zh-serif,size:body-size,weight:"regular",where:left,gap:lead)=block(width:100%,above:gap,below:gap,align(where,{
      set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:where==left)
      c
    }))
  full(meta.title,size:18pt,weight:"bold",where:center,gap:12pt)
  if has("abstract"){full([#text(font:zh-sans)[摘　要：]#s("abstract")])}
  if meta.keywords_list.len()>0{full([#text(font:zh-sans)[关键词：]#meta.keywords_list.join("；")])}
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:c=>block(width:100%,sticky:true,align(center,{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  show figure:set block(above:pitch,below:pitch)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if has("appendix"){
    let app-label = [附录]
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:11pt)[参考文献])
    render-bib(s("bibliography"),size:10pt,leading:6pt,hanging-indent:2em)
  }
  let eng=g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0
  let identity=not meta.is_blind and (
    authors.len()>0 or g("author_bio")!="" or g("contact")!="" or g("funding")!="" or has("acknowledgements")
  )
  if eng or identity{
    pagebreak()
    if g("title_en")!=""{full(g("title_en"),font:latin-serif,size:16pt,weight:"bold",where:center,gap:12pt)}
    if has("abstract-en"){full([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{
      full([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)
    }
    if identity{
      if authors.len()>0{
        full(authors.map(a=>a.name).join("　"),font:zh-kai,size:12pt,where:center,gap:pitch)
        for a in authors{
          let units=a.affiliation_list.map(u=>u.name).filter(n=>n not in (none,"")).dedup()
          let mail=a.at("email",default:"")
          if units.len()>0 or mail not in (none,""){
            full([#a.name：#units.join("；")#if mail not in (none,""){if units.len()>0{[；]};mail}])
          }
        }
      }
      if g("author_bio")!=""{full([作者简介：#g("author_bio")])}
      if g("contact")!=""{full([联系方式：#g("contact")])}
      if g("funding")!=""{full([基金项目：#g("funding")])}
      if has("acknowledgements"){full([致谢：#s("acknowledgements")])}
    }
  }
}
