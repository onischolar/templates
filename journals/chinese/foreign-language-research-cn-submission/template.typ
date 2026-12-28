#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let name-list(en:false)=authors.map(a=>a.at(if en{"name_en"}else{"name"},default:"")).filter(has)
  let units=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,bold:false,a:left,sticky:false)=if has(c){
    block(width:100%,sticky:sticky,above:7.5pt,below:7.5pt,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:a==left)
      align(a,c)
    })
  }
  row(meta.title,size:16pt,font:zh-strong,bold:true,a:center,sticky:true)
  if has(p("subtitle")){row([——#p("subtitle")],size:12pt,a:center,sticky:true)}
  if has(s("abstract")){row([#strong[提要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("1.",n.first())}
    else{numbering("1.1",..n)}
  })
  show heading:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false)
  show heading:set block(above:7.5pt,below:7.5pt,sticky:true)
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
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
  show figure:set block(above:7.5pt,below:7.5pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false)
  set figure.caption(separator:h(.6em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  if has(s("bib_manual")) or has(s("bibliography")){
    row([参考文献],font:zh-strong,bold:true,sticky:true)
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:7.5pt,hanging-indent:2em)}
    else{render-bib(s("bib_manual"),size:10.5pt,leading:7.5pt,hanging-indent:2em)}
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
  if has(p("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    row(p("title_en"),size:14pt,font:latin-serif,bold:true,a:center,sticky:true)
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,sticky:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if not meta.is_blind and (authors.len()>0 or has(p("funding")) or has(p("author_bio")) or has(p("correspondence"))){
    pagebreak(weak:true)
    row(meta.title,size:14pt,font:zh-strong,bold:true,a:center,sticky:true)
    row([作者信息],size:12pt,font:zh-strong,bold:true,a:center,sticky:true)
    if name-list().len()>0{row([作者：#name-list().join("，")])}
    if name-list(en:true).len()>0{row([英文姓名：#name-list(en:true).join("; ")],font:latin-serif)}
    for a in authors{
      let address=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      if address.len()>0{row([#a.name：#address.join("；")])}
      if has(a.at("email",default:"")){row([#a.name：#a.email])}
    }
    if has(p("funding")){row([基金项目：#p("funding")])}
    if has(p("author_bio")){row([作者简介：#p("author_bio")])}
    if has(p("correspondence")){row([联系信息：#p("correspondence")])}
  }
}
