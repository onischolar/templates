#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(has).dedup()
  let byline(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{[　]})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let a=all-units.find(v=>v.name==u and has(v.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  let frame=(paper:"a4",margin:(x:103.2pt,y:72.2pt))
  let body=s("body")
  let cover=signed and (authors.len()>0 or has(m("author_contact")) or has(m("funding")) or has(s("acknowledgements")))
  set page(..frame,numbering:if cover {none}else{"1"},number-align:center+bottom)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12pt,spacing:12pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:12pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,size:18pt,weight:"bold",pos:center,below:12pt,sticky:true)
  if cover {
    if authors.len()>0 {row(byline(),size:12pt,pos:center)}
    if units.len()>0 {row([（#addresses()）],pos:center)}
    for a in authors {
      if has(a.at("email",default:"")) {row([#a.name：#a.email])}
    }
    if has(m("author_contact")) {row([作者联系信息：#m("author_contact")])}
    if has(m("funding")) {row([资助项目：#m("funding")])}
    if has(s("acknowledgements")) {row([致谢：#s("acknowledgements")])}
  }
  if has(s("abstract")) {row([*内容提要　*#s("abstract")])}
  if meta.keywords_list.len()>0 {row([*关键词　*#meta.keywords_list.join("　")])}
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or has(m("jel")) or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:9pt,sticky:true)}
    if cover and authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(byline(en:true),font:latin-serif,pos:center)}
    if cover and units.len()>0 and (authors.any(a=>a.at("name_en",default:"") not in (none,"")) or authors.any(a=>a.at("affiliation_list",default:()).any(u=>u.at("name_en",default:"") not in (none,"")))) {row([( #addresses(en:true) )],font:latin-serif,pos:center)}
    if has(s("abstract-en")) {row([*Abstract:* #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif)}
    if has(m("jel")) {row([*JEL Classification:* #m("jel")],font:latin-serif)}
  }
  set page(..frame,numbering:"1",number-align:center+bottom) if cover and has(body)
  if cover and has(body) {
    counter(page).update(1)
    row(meta.title,size:18pt,weight:"bold",pos:center,below:12pt,sticky:true)
  }
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  let hnum(..args)={
    let n=args.pos()
    if n.len()==1 {numbering("一",n.last())+[　]}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  }
  set heading(numbering:hnum,supplement:[节])
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:3):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:14pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:10.5pt,weight:"bold")
  show heading.where(level:1):set block(above:12pt,below:12pt,sticky:true)
  show heading.where(level:2):set block(above:12pt,below:12pt,sticky:true)
  show heading.where(level:3):set block(above:12pt,below:12pt,sticky:true)
  show heading.where(level:4):it=>[
    #if it.numbering!=none {context numbering(it.numbering,..counter(heading).at(it.location()))}
    #it.body#h(.5em)
  ]
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  show ref:it=>context {
    let el=it.element
    if el!=none and el.func()==math.equation {
      link(it.target,[式（#counter(math.equation).at(el.location()).first()）])
    } else {it}
  }
  if has(body) {oni-run-in-headings(body,levels:(4,))}
  if has(s("appendix")) {render-appendix(oni-run-in-headings(s("appendix"),levels:(4,)))}
  let manual=s("bib_manual")
  let entries=slots.at("bib_entries",default:())
  if has(manual) or entries.len()>0 {
    row([参考文献：],weight:"bold",above:12pt,sticky:true)
    if has(manual) {render-bib(manual,size:10.5pt,leading:12pt,entry-spacing:12pt)}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:21pt,leading:12pt,entry-spacing:12pt)
    }else{
      if entries.len()>0 {
        let ordered=entries.filter(e=>e.lang=="zh").sorted(key:e=>e.order)+entries.filter(e=>e.lang!="zh").sorted(key:e=>e.order)
        oni-bib-default(mode:"hanging",entries:ordered,hanging-indent:21pt,leading:12pt,entry-spacing:12pt)
      }
    }
  }
}
