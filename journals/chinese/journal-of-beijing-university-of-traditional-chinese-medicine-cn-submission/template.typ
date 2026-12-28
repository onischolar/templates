#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("conflict", meta.at("anonymous_conflict", default: "")), ("conflict_en", meta.at("anonymous_conflict_en", default: ""))).filter(x => x.last() != "").fold(meta, (acc, pair) => acc + ((pair.first()): pair.last())) } else { meta }
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Figure],table:[Table]))
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  let id(u)=str(units.position(v=>v==u)+1)
  let eng(u)=all.find(v=>v.name==u and has(v.at("name_en",default:"")))
  let explicit-correspondence=authors.any(a=>a.at("corresponding",default:false))
  let names(en:false)=authors.enumerate().map(((i,a))=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(v=>v in units and (not en or eng(v)!=none)).dedup().map(id)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false) or (not explicit-correspondence and i==0){super("#")}]}
  }).filter(has).join(if en{", "}else{"，"})
  let aff(en:false)={
    let rows=units.filter(u=>not en or eng(u)!=none).map(u=>[#if units.len()>1{[#id(u). ]}#if en{eng(u).name_en}else{u}])
    if rows.len()>0{if en{[(#rows.join("; "))]}else{[（#rows.join("；")）]}}
  }
  let emails=authors.map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,bold:false,a:left,sticky:false)=if has(c){
    block(width:100%,above:5.25pt,below:5.25pt,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  row(meta.title,size:18pt,font:zh-strong,bold:true,a:center,sticky:true)
  row(names(),a:center,sticky:units.len()>0)
  row(aff(),size:11pt,a:center,sticky:true)
  if not meta.is_blind and (has(p("author_bio")) or has(p("correspondence")) or has(p("funding")) or emails.len()>0){
    footnote(numbering:_=>[],{
      if has(p("author_bio")){[第一作者简介：#p("author_bio")];parbreak()}
      if has(p("correspondence")){[通信作者：#p("correspondence")];parbreak()}
      if emails.len()>0{[电子邮箱：#emails.join("；")];parbreak()}
      if has(p("funding")){[基金项目：#p("funding")]}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(p("clc")){row([中图分类号：#p("clc")],size:9pt)}
  row(p("title_en"),size:14pt,font:latin-serif,bold:true,a:left,sticky:true)
  row(names(en:true),font:latin-serif,a:left,sticky:true)
  row(aff(en:true),size:9pt,font:latin-serif,a:left,sticky:true)
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  if not meta.is_blind and has(p("correspondence_en")){row([#strong[Corresponding author: ]#p("correspondence_en")],font:latin-serif)}
  if not meta.is_blind and has(p("funding_en")){row([#strong[Funding: ]#p("funding_en")],font:latin-serif)}
  if has(p("conflict_en")){row([#strong[Conflicts of interest: ]#p("conflict_en")],font:latin-serif)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:5.25pt,below:5.25pt,sticky:true)
  show heading:set align(left)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:10.5pt,font:zh-serif)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  if has(p("ethics")){row([#strong[伦理声明：]#p("ethics")])}
  if has(p("conflict")){row([#strong[利益冲突：]#p("conflict")])}
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献],font:zh-strong,bold:true,sticky:true)
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:5pt,hanging-indent:2em)}
    else{render-bib(s("bib_manual"),size:10.5pt,leading:5pt,hanging-indent:2em)}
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
  if has(s("appendix")){ render-appendix(s("appendix")) }
}
