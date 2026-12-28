#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],(),"")
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let all=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=all.dedup(key:u=>u.name)
  let enunit(u)=all.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let ns=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    [#if en{a.name_en}else{a.name}#if units.len()>1 and ns.len()>0{super(ns.join(","))}]
  }).join(if en{[, ]}else{[，]})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or enunit(u)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}#if en{enunit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let para(c,font:zh-serif,size:12pt,weight:"regular",alignment:left,above:0pt,below:6pt)=if has(c){
    block(width:100%,above:above,below:below,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(3pt,18pt-size),spacing:calc.max(3pt,18pt-size),justify:alignment==left)
      align(alignment,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set footnote.entry(indent:0pt,gap:3pt,clearance:12pt)
  para(meta.title,font:zh-strong,size:18pt,weight:"bold",alignment:center,below:10pt)
  if authors.len()>0 {para(names(),size:12pt,alignment:center,below:4pt)}
  if units.len()>0 {para([（#addresses()）],size:10.5pt,alignment:center)}
  if named {
    let notes=(
      if has(g("funding")){[基金项目：#g("funding")]},
      if has(g("received_date")){[收稿日期：#g("received_date")]},
      if has(g("author_bio")){[作者简介：#g("author_bio")]},
    ).filter(has)
    if notes.len()>0 {footnote(numbering:_=>"",notes.join(linebreak()));counter(footnote).update(0)}
  }
  if has(s("abstract")) {para([#strong[摘　要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {para([#strong[关键词：]#meta.keywords_list.join("；")])}
  if named and has(g("classification")) {para([#strong[中图分类号：]#g("classification")],size:10.5pt)}
  if has(g("title_en")) {para(g("title_en"),font:latin-serif,size:14pt,weight:"bold",alignment:center,above:6pt)}
  if authors.any(a=>has(a.at("name_en",default:""))) {para(names(en:true),font:latin-serif,alignment:center,below:4pt)}
  if units.any(u=>enunit(u)!=none) {para([(#addresses(en:true))],font:latin-serif,size:10.5pt,alignment:center)}
  if has(s("abstract-en")) {para([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0 {para([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:(..ns)=>{
    let nums=ns.pos()
    numbering("1.1",nums.first()-1,..nums.slice(1))
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(sticky:true,above:9pt,below:6pt)
  set figure(gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")){s("body")}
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
  if has(s("appendix")){ render-appendix(s("appendix")) }
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")){
    heading(numbering:none)[参考文献：]
    render-bib(s("bibliography"),size:10.5pt,leading:4.5pt)
  }
  if has(s("other")){s("other")}
}
