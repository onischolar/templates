#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:parts=>{
    let captions=block(width:100%,sticky:parts.above,align(center,[#parts.words#parts.captions]))
    if parts.above{captions;parts.body}else{parts.body;captions}
    if parts.note!=none{block(width:100%,above:3pt,align(left,parts.note))}
    parts.footnotes
  })
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(has).dedup()
  let number(u)=str(units.position(v=>v==u)+1)
  let eng(u)=all-units.find(v=>v.name==u and has(v.at("name_en",default:"")))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or eng(u)!=none)).dedup().map(number)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(has).join(if en{", "}else{h(1em)})
  let addresses(en:false)={
    let rows=units.filter(u=>not en or eng(u)!=none).map(u=>[
      #if units.len()>1{[#number(u). ]}
      #if en{eng(u).name_en}else{u}
    ])
    if rows.len()>0{rows.join("；")}
  }
  let emails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:53.85pt,y:70.9pt),columns:2)
  set columns(gutter:21.2pt)
  set text(font:zh-serif,size:9pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,bold:false,a:left,sticky:false)=if has(c){
    block(width:100%,sticky:sticky,above:6pt,below:6pt,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(2pt,15pt-size),spacing:6pt,justify:a==left)
      align(a,c)
    })
  }
  let front={
    row(meta.title,size:18pt,font:zh-sans,a:center,sticky:true)
    row(names(),font:zh-kai,a:center,size:10.5pt,sticky:true)
    row(addresses(),size:7.5pt,a:center,sticky:true)
    if has(s("abstract")){row([#text(font:zh-strong)[摘  要：]#s("abstract")])}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")])}
    let items=(if has(p("clc")){[中图分类号：#p("clc")]},if has(p("document_code")){[文献标识码：#p("document_code")]},if has(p("article_number")){[文章编号：#p("article_number")]}).filter(has)
    if items.len()>0{row(items.join(h(1em)),size:9pt)}
    if has(p("doi")){row([DOI：#p("doi")],size:9pt)}
    row(p("title_en"),size:14pt,font:latin-serif,bold:true,a:center,sticky:true)
    row(names(en:true),font:latin-serif,size:9pt,a:center,sticky:true)
    row(addresses(en:true),font:latin-serif,size:7.5pt,a:center,sticky:true)
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:9pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt)}
  }
  if has(s("body")){place(top,scope:"parent",float:true,block(width:100%,front))}else{front}
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if not meta.is_blind and ((p("received"),p("revised"),p("funding"),p("author_bio"),p("correspondence")).any(has) or emails.len()>0){
    footnote(numbering:_=>[],{
      set par(first-line-indent:0pt)
      if has(p("received")){[收稿日期：#p("received")];parbreak()}
      if has(p("revised")){[修回日期：#p("revised")];parbreak()}
      if has(p("funding")){[基金项目：#p("funding")];parbreak()}
      if has(p("author_bio")){[作者简介：#p("author_bio")];parbreak()}
      if has(p("correspondence")) or emails.len()>0{[通讯作者：#p("correspondence")#if emails.len()>0{h(.5em);emails.join("；")}]}
    })
    counter(footnote).update(0)
  }
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading:it=>block(width:100%,sticky:true,align(left,[
    #if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}
    #it.body
  ]))
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  if has(s("bib_manual")) or has(s("bibliography")){
    row([参考文献],font:zh-strong,bold:true,a:center,sticky:true,size:10.5pt)
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{s("bib_manual")}
    else if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:4pt,hanging-indent:2em)}
  }
  if not meta.is_blind and has(p("author_details")){row([作者简介：#p("author_details")],size:9pt)}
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
}
