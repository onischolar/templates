#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  let s(k) = slots.at(k, default: none)
  let g(k) = meta.at(k, default: "")
  let has(x) = x not in (none, [], [ ], "", ())
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let all-units = authors.map(a => a.affiliation_list).flatten().filter(u => has(u.name))
  let units = all-units.dedup(key: u => u.name)
  let en-unit(n) = all-units.find(u => u.name == n and has(u.at("name_en", default: "")))
  let names(en: false) = authors.filter(a => not en or has(a.at("name_en", default: ""))).map(a => {
    let ids = a.affiliation_list.filter(u => has(u.name)).map(u => str(units.position(x => x.name == u.name) + 1)).dedup()
    [#if en { a.name_en } else { a.name }#if (units.len()>1 and ids.len()>0) or a.at("corresponding",default:false) {
      super([#if units.len()>1 and ids.len()>0 { ids.join(",") }#if a.at("corresponding",default:false) {"*"}])
    }]
  }).join(if en { [, ] } else { [，] })
  let addresses(en: false) = units.enumerate().filter(((i,u)) => not en or en-unit(u.name)!=none).map(((i,u)) => [
    #if units.len()>1 {[#(i+1). ]}#if en {en-unit(u.name).name_en} else {u.name}
  ]).join(if en {[; ]}else{[；]})
  let row(c, size:10.5pt, font:zh-serif, pos:left, bold:false, above:2pt, below:2pt, inset:0pt) = block(
    width:100%,above:above,below:below,inset:(x:inset),{
      set text(font:font,size:size,weight:if bold {"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(3pt,15.75pt-size),spacing:3pt,justify:pos==left)
      align(pos,c)
    }
  )
  set document(title:meta.title,author:authors.map(a=>a.name))
  let frame=(paper:"a4",margin:(x:20mm,top:29mm,bottom:25mm),
    footer-descent:12pt,
    footer:context {
      set text(font:zh-serif,size:9pt)
      align(if calc.odd(counter(page).get().first()) {right}else{left}, counter(page).display("— 1 —"))
    },
    header:context {
      set text(font:zh-serif,size:8.5pt)
      align(center,[中国草地学报])
      if counter(page).get().first()==1 {
        align(center,text(font:latin-serif,size:8pt)[Chinese Journal of Grassland])
      }
      line(length:100%,stroke:.5pt)
    })
  set page(..frame,columns:2)
  set columns(gutter:18pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.75pt,spacing:5.75pt,justify:true)
  set footnote.entry(separator:line(length:34mm,stroke:.5pt),clearance:9pt,gap:4pt,indent:0pt)
  show footnote.entry:set text(size:8pt,font:zh-serif,top-edge:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let corr=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))).map(a=>[#a.name，E-mail：#a.email])
  let notes=if named {
    (
      if has(g("received_date")) {[收稿日期：#g("received_date")]}else{none},
      if has(g("revised_date")) {[修回日期：#g("revised_date")]}else{none},
      if has(g("funding")) {[基金项目：#g("funding")]}else{none},
      if has(g("author_bio")) {[作者简介：#g("author_bio")]}else{none},
      if has(g("corresponding_details")) {[\* 通讯作者：#g("corresponding_details")]}
      else if corr.len()>0 {[\* 通讯作者：#corr.join([；])]}else{none},
    ).filter(has)
  }else{()}
  let front={
    if has(g("doi")) {row([DOI: #g("doi")],size:8pt)}
    row(meta.title,size:18pt,font:zh-strong,pos:center,bold:true,above:7pt,below:10pt)
    if authors.len()>0 {row(names(),size:14pt,font:zh-fangsong,pos:center,below:5pt)}
    if units.len()>0 {row([（#addresses()）],size:9pt,pos:center,below:9pt)}
    if has(s("abstract")) {row([#text(font:zh-strong)[摘要：]#s("abstract")],inset:6mm)}
    if meta.keywords_list.len()>0 {row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],inset:6mm)}
    if has(g("classification")) {row([#text(font:zh-strong)[中图分类号：]#g("classification")],inset:6mm)}
  }
  place(top,scope:"parent",float:true,clearance:9pt,front)
  if notes.len()>0 { footnote(numbering:_=>"",notes.join(linebreak()));counter(footnote).update(0) }
  set heading(numbering:"1.1")
  show heading:set block(sticky:true,above:7pt,below:5.75pt)
  show heading:set par(first-line-indent:0pt,leading:5.75pt,spacing:5.75pt,justify:false)
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:4):set text(font:zh-serif,weight:"regular")
  set figure(gap:4pt)
  show figure:set block(above:9pt,below:9pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.45em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:2.5pt,y:2pt))
  show table:set text(font:zh-serif,size:8pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:end)
  if has(s("body")) {
    show heading.where(level:1):h=>context {
      let first=query(heading.where(level:1)).first(default:none)
      if h.body==[引言] and first!=none and h.location()==first.location() {counter(heading).update(0)}else{h}
    }
    s("body")
  }
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has(s("appendix")) { render-appendix(s("appendix")) }
  if named and has(s("acknowledgements")) {heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) {
    block(width:100%,sticky:true,above:8pt,below:6pt,text(font:zh-strong,size:10.5pt)[参考文献（References）：])
    let entries=slots.at("bib_entries",default:())
    let overrides=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    if overrides.len()>0 and entries.len()>0 {
      let items=entries.map(e=>{
        let o=overrides.find(x=>x.first()==e.key)
        if o!=none {
          let lines=o.last().split("／／")
          e.insert("body",[#if e.label==none{[#text("["+str(e.index)+"] ")]}#lines.map(x=>text(x)).join(linebreak())])
        }
        e
      })
      set text(size:8pt)
      set par(justify:false,first-line-indent:0pt)
      render-bib(s("bib_manual"),size:8pt,leading:5pt)
      oni-bib-default(mode:"hanging",entries:items,leading:5pt)
    }else{render-bib(s("bibliography"),size:8pt,leading:5pt)}
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    pagebreak(weak:true)
    set page(..frame,columns:1)
    if has(g("title_en")) {row(g("title_en"),size:18pt,font:latin-serif,pos:center,bold:true,above:6pt,below:9pt)}
    if authors.any(a=>has(a.at("name_en",default:""))) {row(names(en:true),size:10.5pt,font:latin-serif,pos:center,below:5pt)}
    if units.any(u=>en-unit(u.name)!=none) {row([(#emph(addresses(en:true)))],size:10.5pt,font:latin-serif,pos:center,below:9pt)}
    if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],size:10.5pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],size:10.5pt,font:latin-serif)}
  }
}
