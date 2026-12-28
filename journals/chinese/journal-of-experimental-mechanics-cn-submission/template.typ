#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let en=meta.lang_code=="en"
  show:oni-figures.with(translated:if en{(image:[图],table:[表])}else{(image:[Fig.],table:[Table])})
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let bodyfont=if en{latin-serif}else{zh-serif}
  let boldfont=if en{latin-sans}else{zh-strong}
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  let id(u)=str(units.position(v=>v==u)+1)
  let english(u)=all.find(a=>a.name==u and has(a.at("name_en",default:"")))
  let names(trans:false)=authors.map(a=>{
    let n=a.at(if trans{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not trans or english(u)!=none)).dedup().map(id)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(has).join(if en or trans{", "}else{"，"})
  let addresses(trans:false)=units.filter(u=>not trans or english(u)!=none).map(u=>{
    [#if units.len()>1{[#id(u). ]}#if trans{english(u).name_en}else{u}]
  })
  let mails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:bodyfont,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:if en{1em}else{2em},all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:bodyfont,bold:false,a:left,sticky:false,space:6pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(3pt,18pt-size),spacing:6pt,justify:a==left)
      align(a,c)
    })
  }
  show footnote.entry:set text(font:bodyfont,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  row(meta.title,size:18pt,font:boldfont,bold:true,a:center,sticky:true)
  row(names(),a:center,sticky:units.len()>0)
  let addr=addresses()
  if addr.len()>0{row(addr.join(linebreak()),size:10.5pt,a:center,sticky:true,space:3pt)}
  if not meta.is_blind and ((p("author_bio"),p("correspondence"),p("funding")).any(has) or mails.len()>0){
    footnote(numbering:_=>[],{
      if has(p("funding")){[#if en{[Funding: ]}else{[基金项目：]}#p("funding")];parbreak()}
      if has(p("author_bio")){[#if en{[First-author biography: ]}else{[第一作者简介：]}#p("author_bio")];parbreak()}
      if has(p("correspondence")) or mails.len()>0{
        [#if en{[Corresponding author: ]}else{[通讯作者：]}#p("correspondence")#if mails.len()>0{[ E-mail: #mails.join("; ")]}]
      }
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){row([#strong[#if en{[Abstract: ]}else{[摘　要：]}]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[#if en{[Keywords: ]}else{[关键词：]}]#meta.keywords_list.join(if en{"; "}else{"；"})])}
  if not en and has(p("clc")){row([#strong[中图分类号：]#p("clc")])}
  set heading(numbering:"1.1")
  show heading:set text(font:boldfont,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set align(left)
  show heading:it=>{
    let intro=it.level==1 and it.body in ([引言],[前言],[Introduction])
    if intro{counter(heading).update(0)}
    block(width:100%,above:6pt,below:6pt,sticky:true,[
      #if intro{[0];h(1em)}else if it.numbering!=none{counter(heading).display(it.numbering);h(1em)}
      #it.body
    ])
  }
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:if en{[Fig.]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if en{[Tab.]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:bodyfont,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:10.5pt,font:bodyfont)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:if en{[Eq.]}else{[式]},number-align:right)
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[#if en{[Acknowledgements: ]}else{[致谢：]}]#s("acknowledgements")])}
  if has(s("bibliography")) or has(s("bib_manual")){
    row(if en{[References]}else{[参考文献]},font:boldfont,bold:true,sticky:true)
    render-bib(s("bibliography"),size:10.5pt,leading:5pt,hanging-indent:2em)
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
  if en{
    row(p("title_zh"),font:zh-strong,size:16pt,bold:true,a:center,sticky:true)
    if has(p("abstract_zh")){row([#strong[摘　要：]#p("abstract_zh")],font:zh-serif)}
    if has(p("keywords_zh")){row([#strong[关键词：]#p("keywords_zh")],font:zh-serif)}
    if has(p("clc")){row([#strong[中图分类号：]#p("clc")],font:zh-serif)}
  }else{
    row(p("title_en"),size:15pt,font:latin-serif,bold:true,a:center,sticky:true)
    row(names(trans:true),font:latin-serif,a:center,sticky:true)
    let eaddr=addresses(trans:true)
    if eaddr.len()>0{row(eaddr.join(linebreak()),size:10.5pt,font:latin-serif,a:center,sticky:true,space:3pt)}
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if has(p("innovation")){row([#strong[#if en{[Innovation statement: ]}else{[创新点说明：]}]#p("innovation")])}
}
