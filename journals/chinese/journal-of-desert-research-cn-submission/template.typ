#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let p(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed{meta.authors}else{()}
  let links=authors.map(a=>a.affiliation_list).flatten()
  let units=links.map(a=>a.name).filter(has).dedup()
  let english-unit(u)={
    let a=links.find(a=>a.name==u and has(a.at("name_en",default:none)))
    if a==none{none}else{a.name_en}
  }
  let person(a,en:false)={
    let name=if en{a.name_en}else{a.name}
    let ix=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#name#if units.len()>1 and ix.len()>0{super(ix.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let unit-lines(en:false)=units.enumerate().filter(((i,u))=>not en or has(english-unit(u))).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{english-unit(u)}else{u}]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:.75in,y:1in))
  set text(font:zh-serif,size:9pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:14.4pt,spacing:14.4pt,justify:true)
  let row(c,size:9pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:14.4pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:14.4pt,spacing:14.4pt,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,font:zh-serif,size:14pt,weight:"bold",pos:center,above:7.8pt,below:14.4pt,sticky:true)
  if authors.len()>0{row(authors.map(a=>person(a)).join("，"),font:zh-serif,size:10.5pt,pos:center,below:14.4pt)}
  if units.len()>0{row([（#unit-lines()）],size:9pt,pos:center,below:14.4pt)}
  if has(s("abstract")){row([#strong[摘　要：]#s("abstract")],size:9pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],size:9pt)}
  if has(p("clc")) or has(p("document_code")){
    row([#if has(p("clc")){[#text(font:zh-strong)[中图分类号：]#p("clc")]} #h(2em) #if has(p("document_code")){[#text(font:zh-strong)[文献标志码：]#p("document_code")]}],size:9pt)
  }
  if (has(p("received")) or has(p("accepted"))) or (signed and ("funding","author_bio","correspondence").any(k=>has(p(k)))){
    let note-content={
      set text(font:zh-serif,size:7.5pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
      line(length:40mm,stroke:.5pt)
      if has(p("received")) or has(p("accepted")){
        block([#if has(p("received")){[收稿日期：#p("received")]} #if has(p("accepted")){[；定稿日期：#p("accepted")]}])
      }
      if signed {
        for (k,l) in (("funding","资助项目"),("author_bio","作者简介"),("correspondence","通信作者")){
          if has(p(k)){block([#strong[#l：]#p(k)])}
        }
      }
    }
    place(bottom,float:true,clearance:8pt,note-content)
  }
  // The network-first sample starts the section sequence at zero.
  set heading(numbering:(..args)=>{
    let nums=args.pos()
    numbering("1.1.1",nums.first()-1,..nums.slice(1))
  },supplement:[节])
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:14.4pt,below:14.4pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption.where(position:top):set text(font:zh-strong,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set align(center)
  show figure:set par(leading:3pt,spacing:3pt)
  show figure:set block(above:14.4pt,below:14.4pt)
  set table(align:left+top)
  show table:set text(font:zh-serif,size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:3.5pt,justify:false)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt)
  s("body")
  if signed and has(s("acknowledgements")){row([致谢],weight:"bold",sticky:true);s("acknowledgements")}
  if has(p("statement")){row([#strong[声明：]#p("statement")])}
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
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献：],font:zh-serif,size:9pt,weight:"bold",pos:left,above:14.4pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:14.4pt,hanging-indent:2em)
  }
  if has(p("title_en")){row(p("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:8pt,below:10pt,sticky:true)}
  let ens=authors.filter(a=>has(a.at("name_en",default:none)))
  if ens.len()>0{row(ens.map(a=>person(a,en:true)).join(", "),font:latin-serif,size:10.5pt,pos:center)}
  if units.any(u=>has(english-unit(u))){row([(#unit-lines(en:true))],font:latin-serif,size:7.5pt,pos:center,below:14.4pt)}
  if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:9pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt)}
}
