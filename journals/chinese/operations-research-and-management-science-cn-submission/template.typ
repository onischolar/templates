#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(has).dedup()
  let english-authors = authors.filter(a => has(a.at("name_en", default: "")))
  let byline(en:false)=(if en { english-authors } else { authors }).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{[　]})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let a=all-units.find(v=>v.name==u and has(v.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let line(c,size:12pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:pos==left)
    align(pos,c)
  })
  line(meta.title,font:zh-strong,size:18pt,weight:"bold",pos:center,below:12pt,sticky:true)
  if authors.len()>0 {line(byline(),font:zh-kai,pos:center,sticky:true)}
  if units.len()>0 {line([（#addresses()）],pos:center,below:9pt)}
  if signed and ("received","funding","author_bio","corresponding_bio").any(k=>has(m(k))) {
    footnote(numbering:n=>[],{
      set text(font:zh-serif,size:12pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      for (k,l) in (("received","收稿日期"),("funding","基金项目"),("author_bio","作者简介"),("corresponding_bio","通信作者")) {
        if has(m(k)) {block([#l：#m(k)])}
      }
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")) {line([*摘　要：*#s("abstract")])}
  if meta.keywords_list.len()>0 {line([*关键词：*#meta.keywords_list.join("；")])}
  let codes=(("classification","中图分类号"),("document_code","文献标识码")).filter(((k,l))=>has(m(k)))
  if codes.len()>0 {line(codes.map(((k,l))=>[*#l：*#m(k)]).join([　　]))}
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or english-authors.len() > 0 {
    if has(m("title_en")) {line(m("title_en"),font:latin-serif,size:16pt,weight:"bold",pos:center,above:9pt,below:9pt,sticky:true)}
    if english-authors.len() > 0 {line(byline(en:true),font:latin-serif,pos:center,sticky:true)}
    if units.len()>0 and (english-authors.len() > 0 or all-units.any(a => has(a.at("name_en", default: "")))) {line([( #addresses(en:true) )],font:latin-serif,pos:center)}
    if has(s("abstract-en")) {line([*Extended Abstract:* #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {line([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  let body=s("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    numbering("1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))
  },supplement:[节])
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  body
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
  if has(s("appendix")) { render-appendix(s("appendix")) }
  if signed and has(s("acknowledgements")) {line([致谢：#s("acknowledgements")])}
  let refs=s("bibliography")
  if has(refs) {
    line([参考文献：],font:zh-strong,weight:"bold",size:14pt,above:9pt,sticky:true)
    render-bib(refs,size:12pt,leading:6pt,entry-spacing:6pt)
  }
}
