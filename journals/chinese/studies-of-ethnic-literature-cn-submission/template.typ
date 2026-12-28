#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let name-list(en:false)=authors.map(a=>a.at(if en{"name_en"}else{"name"},default:"")).filter(has)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:11.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:9.5pt,spacing:9.5pt,justify:true)
  let row(c,size:11.5pt,font:zh-serif,bold:false,a:left,sticky:false)=if has(c){
    block(width:100%,sticky:sticky,above:6pt,below:6pt,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(4pt,21pt - size),spacing:9.5pt,justify:a==left)
      align(a,c)
    })
  }
  let title()={
    row(meta.title,size:21pt,font:zh-strong,bold:true,a:center,sticky:true)
    if has(p("subtitle")){row([——#p("subtitle")],size:14pt,a:center,sticky:true)}
  }
  if not meta.is_blind and (authors.len()>0 or (p("id_number"),p("contact"),p("phone"),p("author_bio"),p("funding"),s("acknowledgements")).any(has)){
    title()
    for a in authors{
      row(a.name,font:zh-strong,bold:true)
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      if units.len()>0{row([工作单位：#units.join("；")])}
      if has(a.at("email",default:"")){row([电子邮箱：#a.email])}
    }
    if has(p("id_number")){row([身份证号码：#p("id_number")])}
    if has(p("contact")){row([通讯地址：#p("contact")])}
    if has(p("phone")){row([联系电话：#p("phone")])}
    if has(p("author_bio")){row([作者简介：#p("author_bio")])}
    if has(p("funding")){row([基金项目：#p("funding")])}
    if has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
    pagebreak(weak:true)
  }
  title()
  block(width:100%,inset:(x:7mm),{
    if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[内容提要：]#s("abstract")],font:zh-kai)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("　")],font:zh-kai)}
  })
  row(p("title_en"),font:latin-serif,size:14pt,bold:true,a:center,sticky:name-list(en:true).len()>0)
  if name-list(en:true).len()>0{row(name-list(en:true).join(", "),font:latin-serif,a:center,sticky:true)}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  let circle(n)={
    if n<=20{str.from-unicode(0x245f+n)}
    else if n<=35{str.from-unicode(0x3251+n - 21)}
    else if n<=50{str.from-unicode(0x32b1+n - 36)}
    else{numbering("(1)",n)}
  }
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一",n.first())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  })
  show heading:set par(first-line-indent:0pt,leading:9.5pt,spacing:9.5pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:it=>block(width:100%,sticky:true,align(if it.level==1{center}else{left},[
    #if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}
    #it.body
  ]))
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
  show table.cell:set text(size:10.5pt)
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
  // The journal requires citations as footnotes only. Explicit user-supplied manuscript material is not discarded.
  let manual=slots.at("bib_manual",default:none)
  let bibliography=slots.at("bibliography",default:none)
  let other-style=meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6.csl")
  let show-bib=bibliography not in (none,[],[ ]) and (manual not in (none,[],[ ]) or other-style)
  if show-bib {parbreak();render-bib(bibliography,size:10pt,leading:5pt,hanging-indent:1em)}
}
