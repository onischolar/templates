#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  show: oni-caption-en-above
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let filled(v)=v not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(a=>a.name).filter(filled).dedup()
  let unit-en(u)=affiliations.find(a=>a.name==u and filled(a.at("name_en",default:none)))
  let author-names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:none)
    let indices=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or unit-en(u)!=none)).dedup().map(u=>str(units.position(v=>v==u)+1))
    if filled(n){[#n#if units.len()>1 and indices.len()>0{super(indices.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(filled).join(if en{", "}else{"，"})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or unit-en(u)!=none).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{unit-en(u).name_en}else{u}]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  let rule=line
  set page(paper:"a4",margin:(x:20mm,top:84pt,bottom:20mm),columns:2,header:context {
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    if counter(page).get().first()==1{align(center,[电网与清洁能源#linebreak()#text(font:latin-serif)[Power System and Clean Energy]])}
    else {grid(columns:(1fr,3fr,1fr),align:(left,center,right),[],[#if authors.len()>0{authors.first().name+"："}#meta.title],counter(page).display("1"))}
    rule(length:100%,stroke:0.6pt)
  },footer:context {
    if not meta.is_blind and counter(page).get().first()==counter(page).final().first() and (filled(field("received")) or filled(field("revised"))){
      set text(font:zh-serif,size:7.5pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      align(left,[#if filled(field("received")){[收稿日期：#field("received")]}#if filled(field("revised")){[；修回日期：#field("revised")]}])
    }
  })
  set columns(gutter:21pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
  let line(c,size:10.5pt,font:zh-serif,bold:false,a:left,space:4.5pt,sticky:false)=if filled(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  let front={
    if filled(field("article_number")) or filled(field("clc")) or filled(field("document_code")) {
      line([#if filled(field("article_number")){[文章编号：#field("article_number")];h(1em)}#if filled(field("clc")){[中图分类号：#field("clc")];h(1em)}#if filled(field("document_code")){[文献标识码：#field("document_code")]}],size:9pt,space:5pt)
    }
    line(meta.title,size:22pt,font:zh-strong,bold:true,a:center,space:18pt,sticky:true)
    line(author-names(),size:14pt,font:zh-fangsong,a:center,sticky:true)
    if units.len()>0 {line([（#addresses()）],font:zh-serif,size:10.5pt,a:center,sticky:true)}
    if filled(field("title_en")){line(field("title_en"),font:latin-serif,size:14pt,bold:true,a:center,space:10pt,sticky:true)}
    line(author-names(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)
    if units.any(u=>unit-en(u)!=none){line([( #addresses(en:true) )],font:latin-serif,size:9pt,a:center,sticky:true)}
  }
  if filled(slot("body")){place(top,scope:"parent",float:true,front)}else{set page(columns:1);front}
  if filled(slot("abstract-en")){line([#strong[ABSTRACT: ]#slot("abstract-en")],font:latin-serif,size:9pt)}
  if meta.keywords_en_list.len()>0{line([#strong[KEY WORDS: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt)}
  if filled(slot("abstract")){line([#text(font:zh-strong,weight:"bold")[摘要：]#slot("abstract")],size:9pt)}
  if meta.keywords_list.len()>0 {line([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:9pt)}
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let notes=()
  if not meta.is_blind {
    if filled(field("funding")){notes.push([基金项目：#field("funding")])}
    if filled(field("funding_en")){notes.push([#text(font:latin-serif)[Project Supported by #field("funding_en")]])}
  }
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()));counter(footnote).update(0)}
  set heading(numbering:(..nums)=>{
    let ns=nums.pos()
    (str(ns.first()-1),..ns.slice(1).map(str)).join(".")
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
  show heading:set block(sticky:true,above:4.5pt,below:4.5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.where(kind:table):set figure.caption(position:top)
  
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  slot("body")
  if not meta.is_blind and filled(slot("acknowledgements")){line([#strong[致谢：]#slot("acknowledgements")])}
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    counter(heading).update(0)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#lab A]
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
  if filled(slot("appendix")){
    render-appendix(slot("appendix"))
  }
  if filled(slot("bibliography")) or filled(slot("bib_manual")){
    line([参考文献：],font:zh-strong,bold:true,a:left,sticky:true)
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none{manual}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:4pt)
  }
  if not meta.is_blind {
    if filled(field("author_bio")){line([作者简介：#field("author_bio")],size:7.5pt)}
    if filled(field("correspondence")){line([通信作者：#field("correspondence")],size:7.5pt)}
  }
}
