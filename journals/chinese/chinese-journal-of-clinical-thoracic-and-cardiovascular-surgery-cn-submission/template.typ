#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta=if meta.is_blind{
    let result=meta
    for (field,anonymous) in (
      ("ethics","anonymous_ethics"),
      ("conflict","anonymous_conflict"),
      ("data_availability","anonymous_data_availability"),
    ){
      result.insert(field,meta.at(anonymous,default:""))
    }
    result
  }else{meta}
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let good(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(good).dedup()
  let byline(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and good(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{[　]})
  let address(en:false)=units.enumerate().map(((i,u))=>{
    let alt=all.find(a=>a.name==u and good(a.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and alt!=none {alt.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  let contact(en:false)={
    let v=m(if en {"correspondence_en"}else{"correspondence"})
    if good(v) {v}
    else {
      let cs=authors.filter(a=>a.at("corresponding",default:false) and good(a.at("email",default:"")))
      if cs.len()>0 {cs.map(a=>[#if en and good(a.at("name_en",default:"")) {a.name_en}else{a.name}，#a.email]).join("；")}
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,font:zh-serif,size:12pt,weight:"regular",pos:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,font:zh-strong,size:18pt,pos:center,below:10pt,sticky:true)
  if authors.len()>0 {row(byline(),size:12pt,pos:center,sticky:true)}
  if units.len()>0 {row(address(),size:11pt,pos:center)}
  let notes=()
  if signed {
    if good(m("funding")) {notes.push([基金项目：#m("funding")])}
    if good(m("funding_en")) {notes.push([Foundation item: #m("funding_en")])}
    if good(contact()) {notes.push([通信作者：#contact()])}
  }
  if notes.len()>0 {
    footnote(numbering:n=>[],{
      set text(font:zh-serif,size:9.5pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
      notes.join(linebreak())
    })
    counter(footnote).update(0)
  }
  if good(s("abstract")) {row([#text(font:zh-strong)[〖摘要〗]　#s("abstract")],size:11pt)}
  if meta.keywords_list.len()>0 {row([#text(font:zh-strong)[〖关键词〗]　#meta.keywords_list.join("；")],size:11pt)}
  if good(m("title_en")) or good(s("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if good(m("title_en")) {row(m("title_en"),font:latin-serif,size:15pt,weight:"bold",pos:center,above:8pt,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(byline(en:true),font:latin-serif,pos:center,size:11pt,sticky:true)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row(address(en:true),font:latin-serif,pos:center,size:10.5pt)}
    if signed and good(contact(en:true)) {row([Corresponding author: #contact(en:true)],font:latin-serif,size:10.5pt)}
    if good(s("abstract-en")) {row([*〖Abstract〗*　#s("abstract-en")],font:latin-serif,size:11pt)}
    if meta.keywords_en_list.len()>0 {row([*〖Keywords〗*　#meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  }
  let body=s("body")
  set heading(numbering:"1.1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  body
  if good(s("appendix")) { context {
    let saved-headings = counter(heading).get()
    let saved-images = counter(figure.where(kind: image)).get().first()
    let saved-tables = counter(figure.where(kind: table)).get().first()
    let saved-equations = counter(math.equation).get().first()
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
    counter(figure.where(kind: image)).update(saved-images)
    counter(figure.where(kind: table)).update(saved-tables)
    counter(math.equation).update(saved-equations)
    counter(heading).update(saved-headings)
  } }
  for (key,tag) in (("ethics","伦理声明"),("registration","临床试验注册"),("conflict","利益冲突"),("contributions","作者贡献"),("data_availability","数据可用性")) {
    if good(m(key)) and (signed or key!="contributions") {row([#text(font:zh-strong)[#tag：]#m(key)],size:11pt)}
  }
  if signed and good(s("acknowledgements")) {row([致谢：#s("acknowledgements")],size:11pt)}
  if good(s("bibliography")) {
    row([参考文献],font:zh-strong,size:12pt,above:9pt,sticky:true)
    render-bib(s("bibliography"),size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
  if good(s("tables")) {s("tables")}
  if good(s("figures")) {
    pagebreak(weak:true)
    show figure.where(kind:image):it=>{
      pagebreak(weak:true)
      it
    }
    s("figures")
  }
}
