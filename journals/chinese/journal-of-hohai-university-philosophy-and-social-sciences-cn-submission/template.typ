#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    let caps=block(width:100%,sticky:p.above,above:if p.above{0pt}else{4pt},below:if p.above{5pt}else{0pt},{
      set text(font:zh-strong,size:9pt,weight:"bold")
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      align(center,p.captions)
    })
    let note=if p.note!=none{block(width:100%,above:3pt,below:3pt,{
      set text(font:zh-serif,size:8pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      align(if p.above{left}else{center},p.note)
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
  set page(paper:"a4",margin:(x:85.05pt,top:70.9pt,bottom:70.9pt),numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:9.5pt,spacing:9.5pt,justify:true)
  let row(c,size:9pt,font:zh-serif,bold:false,a:left,sticky:false,space:5.25pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(20pt-size,5pt),spacing:calc.max(20pt-size,5pt),justify:a==left and not bold)
      align(a,c)
    })
  }
  let info=()
  if not meta.is_blind{
    if has(f("received")){info.push([#strong[收稿日期：] #f("received")])}
    if has(f("funding")){info.push([#strong[基金项目：] #f("funding")])}
    if has(f("author_bio")){info.push([#strong[作者简介：] #f("author_bio")])}
    let contact=(f("correspondence"),f("contact"),mail.join("；")).filter(has).join("；")
    if has(contact){info.push([#strong[联系方式：]#contact])}
  }
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set footnote(numbering:"①")
  let first-note=if info.len()>0{footnote(numbering:_=>[],{for x in info{x;parbreak()}})}
  row([#meta.title#first-note],size:22pt,font:zh-sans,bold:true,a:center,sticky:true,space:10pt)
  if info.len()>0{counter(footnote).update(0)}
  if has(f("subtitle")){row([——#f("subtitle")],size:16pt,a:center,sticky:true)}
  row(authorline(),size:14pt,font:zh-kai,a:center,sticky:names.len()>0)
  let u=unitline()
  if u.len()>0{row([（#u.join("；")）],size:9pt,a:center,sticky:true);v(20pt)}
  if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[摘要：] #s("abstract")],size:10.5pt,font:zh-serif)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：] #meta.keywords_list.join("；")],size:10.5pt,font:zh-serif)}
  if has(s("abstract")) or meta.keywords_list.len()>0 {v(20pt)}
  let hnum(..ns)={
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("1.",n.last())}
    else if n.len()==3{numbering("（1）",n.last())}
    else if n.len()==4{numbering("①",n.last())}
    else if n.len()==5{numbering("1)",n.last())}
    else{numbering("1.1",..n)}
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-sans,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-kai,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:it=>block(width:100%,above:if it.level==1{16pt}else{9.5pt},below:if it.level==1{10pt}else{9.5pt},sticky:true,{
    pad(left:if it.level==1{0pt}else{21pt},[#if it.numbering!=none{counter(heading).display(it.numbering);h(.3em)}#it.body])
  })
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:h(1em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:7.5pt)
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
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],size:10.5pt,font:zh-kai)}
  if has(s("bibliography")){
    v(20pt)
    row([参考文献：],font:zh-sans,bold:true,size:10.5pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:11pt,hanging-indent:2em)
  }
  row(f("title_en"),font:latin-serif,size:14pt,bold:true,a:center,sticky:true)
  if has(f("subtitle_en")){row([— #f("subtitle_en")],font:latin-serif,size:12pt,a:center,sticky:true)}
  row(authorline(en:true),font:latin-serif,size:11pt,bold:true,a:center,sticky:true)
  let eu=unitline(en:true)
  if eu.len()>0{
    for (i,v) in eu.enumerate(){row([#if i==0{[(]}#emph(v)#if i==eu.len()-1{[)]}else{[;]}],font:latin-serif,a:center,sticky:true)}
  }
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:9pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
}
