#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    let caps=block(width:100%,sticky:p.above,above:if p.above{0pt}else{4pt},below:if p.above{4pt}else{0pt},{
      set text(font:if p.above{zh-strong}else{zh-kai},size:9pt,weight:if p.above{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      align(center,p.captions)
    })
    let note=if p.note!=none{block(width:100%,above:3pt,below:3pt,{
      set text(font:zh-serif,size:7.5pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      align(left,p.note)
    })}
    if p.above{caps;p.body;note}
    else{p.body;note;caps}
    p.footnotes
  })
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let f(k)=meta.at(k,default:"")
  let people=if meta.is_blind{()}else{meta.authors}
  let all=people.map(a=>a.affiliation_list).flatten()
  let names=all.map(a=>a.name).filter(has).dedup()
  let idx(u)=str(names.position(x=>x==u)+1)
  let enunit(u)=all.find(x=>x.name==u and has(x.at("name_en",default:"")))
  let authorline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ns=a.affiliation_list.map(x=>x.name).filter(x=>x in names and (not en or enunit(x)!=none)).dedup().map(idx)
    if has(n){[#n#if names.len()>1 and ns.len()>0{super(ns.join(","))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=names.filter(x=>not en or enunit(x)!=none).map(x=>[#if names.len()>1{[#idx(x). ]}#if en{enunit(x).name_en}else{x}])
  let mail=people.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,bold:false,a:left,sticky:false,space:5.25pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:a==left and not bold)
      align(a,c)
    })
  }
  row(meta.title,size:18pt,font:zh-strong,bold:true,a:center,sticky:true)
  row(authorline(),size:12pt,font:zh-serif,a:center,sticky:names.len()>0)
  let u=unitline()
  if u.len()>0{row([(#u.join("；"))],a:center,sticky:true)}
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  if not meta.is_blind and ((f("funding"),f("author_bio"),f("correspondence"),f("contact")).any(has) or mail.len()>0){
    footnote(numbering:_=>[],{
      if has(f("funding")){[基金项目：#f("funding")];parbreak()}
      if has(f("author_bio")){[第一作者：#f("author_bio")];parbreak()}
      if has(f("correspondence")) or mail.len()>0{[通信作者：#f("correspondence")#if mail.len()>0{[ E-mail: #mail.join("; ")]}];parbreak()}
      if has(f("contact")){[联系方式：#f("contact")]}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[摘　要：]#s("abstract")],font:zh-serif)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],font:zh-serif)}
  if has(f("clc")){row([#strong[中图分类号：]#f("clc")])}
  row(f("title_en"),font:latin-serif,size:14pt,bold:true,a:center,sticky:true)
  row(authorline(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)
  let eu=unitline(en:true)
  if eu.len()>0{row([(#eu.join("; "))],font:latin-serif,a:center,sticky:true)}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  let hnum(..ns)={
    let n=ns.pos()
    numbering("1.1",..n)
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-kai,size:12pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:it=>block(width:100%,above:6pt,below:6pt,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.7em)}#it.body])
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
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
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],size:10.5pt)}
  if has(s("bib_manual")) or has(s("bibliography")){
    row([参考文献：],font:zh-strong,bold:true,size:10.5pt,sticky:true)
    render-bib(s("bibliography"),size:10.5pt,leading:5.25pt,hanging-indent:2em)
  }
}
