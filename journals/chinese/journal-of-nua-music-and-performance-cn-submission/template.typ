#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(a=>a.name).filter(has).dedup()
  let names=authors.map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup()
    [#a.name#if units.len()>1 and ids.len()>0{super(ids.map(u=>str(units.position(v=>v==u)+1)).join(","))}]
  }).join("，")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:9pt,spacing:9pt,justify:true)
  let row(c,centered:false,size:11pt,font:zh-serif,weight:"regular",gap:6pt,sticky:false)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:font,size:size,weight:weight)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:not centered)
      align(if centered{center}else{left},c)
    })
  }
  row(meta.title,centered:true,size:18pt,font:zh-strong,weight:"bold",gap:10pt,sticky:true)
  if authors.len()>0{
    row(names,centered:true,size:12pt,sticky:true)
    if units.len()>0{
      row([（#units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join("；")）],centered:true,sticky:true)
    }
  }
  if has(s("abstract")){row([#strong[摘 要：]#s("abstract")],gap:8pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if not meta.is_blind{
    if has(p("funding")){row([#strong[基金项目：]#p("funding")])}
    if has(p("author_bio")){row([#strong[作者简介：]#p("author_bio")])}
    if has(p("address")){row([#strong[通讯地址：]#p("address")])}
    if has(p("phone")){row([#strong[电话号码：]#p("phone")])}
    let mails=authors.map(a=>a.at("email",default:"")).filter(has).dedup().join("；")
    let e=if has(p("email")){p("email")}else{mails}
    if has(e){row([#strong[电子邮箱：]#e])}
  }
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    let x=a.last()
    if a.len()==1{[#numbering("一",x)、]}
    else if a.len()==2{[（#numbering("一",x)）]}
    else if a.len()==3{[#x. ]}
    else{[(#x) ]}
  })
  show heading:set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:false)
  show heading:set block(above:10pt,below:10pt,sticky:true)
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:12pt,weight:"bold")
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure:set block(width:100%,above:9pt,below:9pt)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set table(align:(x,y)=>if x==0{left+top}else{center+top},inset:4pt)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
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
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if has(s("bibliography")) or has(s("bib_manual")){
    block(sticky:true,above:9pt,below:5pt,strong[参考文献：])
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{s("bib_manual")}
    else if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:5pt,hanging-indent:2em)}
  }
  if has(p("title_en")){row(p("title_en"),centered:true,size:14pt,font:latin-serif,weight:"bold",gap:10pt,sticky:true)}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
}
