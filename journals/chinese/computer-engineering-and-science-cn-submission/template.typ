#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  show: oni-figures.with(translated:(image:[Figure],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let people=if signed {meta.authors}else{()}
  let all-units=people.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(has).dedup()
  let author-line(en:false)=people.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(x=>x==n)+1))
    let cor=a.at("corresponding",default:false)
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 or cor {super([#if units.len()>1 {ids.join(",")}#if cor {"*"}])}]
  }).join(if en {", "}else{[，]})
  let unit-line(en:false)=units.enumerate().map(((i,u))=>{
    let info=all-units.find(v=>v.name==u and has(v.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and info!=none {info.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:people.map(a=>a.name))
  // Forty character cells of 10.5pt and forty 17.5pt baselines on A4.
  set page(paper:"a4",margin:(left:87.6pt,right:87.6pt,top:71pt,bottom:71pt),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  let line(c,font:zh-serif,size:10.5pt,weight:"regular",pos:left,above:0pt,below:7pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:pos==left)
    align(pos,c)
  })
  line(meta.title,font:zh-strong,size:20pt,pos:center,below:12pt,sticky:true)
  if people.len()>0 {line(author-line(),font:zh-kai,size:12pt,pos:center,sticky:true)}
  if units.len()>0 {line([( #unit-line() )],font:zh-serif,size:10pt,pos:center,below:9pt)}
  let notes=()
  if signed {
    for (k,l) in (("funding","基金项目"),("postal_contact","通信地址"),("postal_contact_en","Address"),("corresponding_info","通信作者")) {
      if has(m(k)) {notes.push([*#l：*#m(k)])}
    }
    let emails=people.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if emails.len()>0 {notes.push([*E-mail：*#emails.join("；")])}
  }
  if notes.len()>0 {
    footnote(numbering:n=>[],{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      for c in notes {block(c)}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")) {line([#text(font:zh-strong)[摘 要：]#s("abstract")],size:10pt)}
  if meta.keywords_list.len()>0 {line([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:10pt)}
  let code-pairs=(("classification","中图分类号"),("document_code","文献标志码")).filter(((k,l))=>has(m(k)))
  if code-pairs.len()>0 {line(code-pairs.map(((k,l))=>[#text(font:zh-strong)[#l：]#m(k)]).join([　　]),size:9.5pt)}
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if has(m("title_en")) {line(m("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:7pt,below:10pt,sticky:true)}
    if people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {line(author-line(en:true),font:latin-serif,pos:center,sticky:true)}
    if units.len()>0 and (people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or people.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {line([( #unit-line(en:true) )],font:latin-serif,size:10pt,pos:center)}
    if has(s("abstract-en")) {line([*Abstract:* #s("abstract-en")],font:latin-serif,size:10pt)}
    if meta.keywords_en_list.len()>0 {line([*Key words:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt)}
  }
  let body=s("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    numbering("1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt)
  show heading.where(level:1):set text(size:13pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:7pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9pt)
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
    line([参考文献：],font:zh-strong,size:10.5pt,above:10pt,sticky:true)
    render-bib(refs,size:9pt,leading:5pt,entry-spacing:5pt)
  }
  if signed and (has(m("author_bio")) or has(m("author_bio_en")) or has(s("author-note"))) {
    line([作者简介],font:zh-strong,size:10.5pt,above:9pt,sticky:true)
    if has(m("author_bio")) {line(m("author_bio"),size:9pt)}
    if has(m("author_bio_en")) {line(m("author_bio_en"),font:latin-serif,size:9pt)}
    if has(s("author-note")) {
      show figure.where(kind:image): it=>it.body
      s("author-note")
    }
  }
}
