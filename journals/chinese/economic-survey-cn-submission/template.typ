#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set text(font:zh-serif,lang:"zh")
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let value(k)=meta.at(k,default:none)
  let present(v)=v!=none and v!=""
  let units=authors.map(a=>a.affiliation_list).flatten()
  let institutions=units.map(u=>u.name).filter(present).dedup()
  let translated(u)={
    let hit=units.find(x=>x.name==u and present(x.at("name_en",default:none)))
    if hit!=none {hit.name_en}
  }
  let contributors(english:false)={
    let key=if english {"name_en"}else{"name"}
    let people=authors.filter(a=>present(a.at(key,default:none)))
    let visible=institutions.filter(u=>not english or translated(u)!=none)
    if people.len()>0 {
      align(center,block(sticky:true,below:4pt,people.map(a=>{
        let ns=a.affiliation_list.map(u=>u.name).dedup().filter(u=>u in visible)
          .map(u=>str(institutions.position(x=>x==u)+1))
        [#a.at(key)#if institutions.len()>1 and ns.len()>0 {super(ns.join(","))}]
      }).join(if english {", "}else{"，"})))
      if visible.len()>0 {
        align(center,block(sticky:english,below:8pt,text(size:10.5pt,visible.map(u=>{
          let nm=if english {translated(u)}else{u}
          [#if institutions.len()>1 {[#(institutions.position(x=>x==u)+1). ]}#nm]
        }).join(if english {"; "}else{"；"}))))
      }
    }
  }
  let summary(label,v)=if present(v) {block(sticky:true,above:5pt,[#strong(label)#v])}
  let record(label,v)=if present(v) {block(above:3pt,[#strong(label)#v])}
  let section(t)=block(sticky:true,above:12pt,below:6pt,text(size:12pt,weight:"bold",t))
  let styles(body,sz:12pt,pitch:21pt,indent:24pt,font:zh-serif,lang:"zh",just:true)={
    set text(font:font,size:sz,lang:lang,top-edge:sz,bottom-edge:0pt)
    set par(first-line-indent:(amount:indent,all:true),leading:pitch - sz,spacing:pitch - sz,justify:just)
    body
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set heading(numbering:(..seq)=>{
    let n=seq.pos()
    numbering(if n.len()==1 {"一、"}else if n.len()==2 {"（一）"}else if n.len()==3 {"1."}else{"（1）"},n.last())
  })
  show heading: h0=>context block(sticky:true,above:10pt,below:6pt,inset:(left:24pt),
    text(weight:if h0.level==1 {"bold"}else{"regular"},[
      #if h0.numbering!=none {counter(heading).display(h0.numbering)}#h0.body
    ]))
  set figure(gap:7pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  set figure.caption(separator:h(0.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set table(align:center + top,stroke:.45pt,inset:(x:6pt,y:4pt))
  show table:set text(size:10.5pt, top-edge:10.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show math.equation:set text(size:10.5pt)
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  align(center,block(sticky:true,below:10pt,styles(text(weight:"bold",meta.title),sz:18pt,pitch:25pt,indent:0pt,font:zh-sans)))
  if present(value("subtitle")) {
    align(center,block(sticky:true,below:10pt,styles([——#value("subtitle")],sz:14pt,pitch:20pt,indent:0pt)))
  }
  if named {contributors()}
  {
    show:styles.with(sz:10.5pt,pitch:17pt,indent:0pt)
    summary("摘要：",slots.at("abstract",default:none))
    if meta.keywords_list.len()>0 {summary("关键词：",meta.keywords_list.join("；"))}
  }
  if named {
    show:styles.with(sz:10.5pt,pitch:17pt,indent:0pt)
    record("作者简介：",value("author_biography"))
    record("基金项目：",value("funding"))
  }
  styles(slots.body)
  if slots.bibliography not in (none,[]){
    section([参考文献])
    show:styles.with(sz:10.5pt,pitch:17pt,indent:0pt,just:false)
    slots.at("bib_manual",default:none)
    for e in slots.bib_entries {
      block(width:100%,inset:(left:1.4em),below:3pt,{
        set par(first-line-indent:(amount:-1.4em,all:true))
        if e.target!=none {[#metadata(none)#label(e.target)]}
        e.body
      })
    }
  }
  if present(value("title_en")) or "abstract-en" in slots or meta.keywords_en_list.len()>0 {
    show:styles.with(sz:10.5pt,pitch:17pt,indent:0pt,font:latin-serif,lang:"en",just:false)
    if present(value("title_en")) {align(center,block(sticky:true,above:10pt,below:6pt,text(size:12pt,weight:"bold",value("title_en"))))}
    if named {contributors(english:true)}
    summary("Abstract: ",slots.at("abstract-en",default:none))
    if meta.keywords_en_list.len()>0 {summary("Keywords: ",meta.keywords_en_list.join("; "))}
  }
  if "appendix" in slots {
    let app-label = [附录]
    let app = slots.appendix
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
    styles(app)
  }
}
