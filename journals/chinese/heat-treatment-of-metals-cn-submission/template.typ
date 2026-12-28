#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let raw=au.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=raw.map(x=>x.name).filter(has).dedup()
  let unit-en(x)={
    let u=raw.find(y=>y.name==x and has(y.at("name_en",default:"")))
    if u!=none{u.name_en}
  }
  let author-label(a,en:false)={
    let name=if en{a.at("name_en",default:"")}else{a.name}
    let nums=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#name#if units.len()>1 and nums.len()>0{super(nums.join(","))}]
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  let line(c,size:10.5pt,font:zh-serif,weight:"regular",at:left,pitch:16pt,after:5pt)=block(width:100%,above:0pt,below:after,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:at==left)
    align(at,c)
  })
  line(meta.title,size:18pt,font:zh-strong,weight:"bold",at:center,pitch:24pt,after:8pt)
  if au.len()>0{
    let notes=()
    if has(p("funding")){notes.push([#strong[基金项目：]#p("funding")])}
    if has(p("author_bio")){notes.push([#strong[第一作者简介：]#p("author_bio")])}
    if has(p("corresponding_info")){notes.push([#strong[通信作者：]#p("corresponding_info")])}
    line([#au.map(a=>author-label(a)).join("，")#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],size:12pt,at:center,pitch:18pt,after:5pt)
  }
  for (i,u) in units.enumerate(){line([#if units.len()>1{[#(i+1). ]}#u],size:10.5pt,at:center,pitch:15pt)}
  v(6pt)
  if has(s("abstract")){line([#strong[摘要：]#s("abstract")],pitch:16pt)}
  if meta.keywords_list.len()>0{line([#strong[关键词：]#meta.keywords_list.join("；")])}
  let code=()
  if has(p("classification")){code.push([#strong[中图分类号：]#p("classification")])}
  if has(p("document_code")){code.push([#strong[文献标志码：]#p("document_code")])}
  if code.len()>0{line(code.join(h(1em)))}
  if has(p("title_en")){v(8pt);line(p("title_en"),size:14pt,font:latin-serif,weight:"bold",at:center,pitch:19pt,after:4pt)}
  let en-au=au.filter(a=>has(a.at("name_en",default:"")))
  if en-au.len()>0{line(en-au.map(a=>author-label(a,en:true)).join(", "),font:latin-serif,at:center)}
  for (i,u) in units.enumerate(){if has(unit-en(u)){line([#if units.len()>1{[#(i+1). ]}#unit-en(u)],size:10.5pt,font:latin-serif,at:center,pitch:15pt)}}
  if has(s("abstract-en")){line([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{line([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  v(9pt)
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-strong,size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  show heading:set block(above:5.5pt,below:5.5pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:5.5pt,below:5.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show: oni-caption-en-above
  s("body")
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("appendix")){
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
  if has(s("bibliography")){
    heading(numbering:none)[参考文献]
    render-bib(s("bibliography"),size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
}
