#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（续）];v(4pt)})},repeat-caption:true)
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(c)=c not in (none,"",[])
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:28mm,bottom:25mm,left:28mm,right:28mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.5pt,spacing:6.5pt,justify:true)
  
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),clearance:7pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:it=>{show super:x=>x.body;it}
  let row(c,face:zh-serif,size:11pt,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false,indent:0pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:6.5pt,spacing:6.5pt,justify:pos==left)
      align(pos,c)
    })
  }
  if has(meta.title){
    row([#meta.title#if not meta.is_blind and has(m("funding")){footnote(numbering:"*",m("funding"))}],size:18pt,weight:"bold",pos:center,above:16pt,below:12pt,sticky:true)
  }
  if has(m("subtitle")){row([——#m("subtitle")],size:14pt,weight:"bold",pos:center,sticky:true)}
  if authors.len()>0{
    row(authors.map(a=>a.name).join("　"),face:zh-kai,size:14pt,pos:center,below:20pt,sticky:true)
  }
  if has(s("abstract")){row([#strong[[摘　要]　]#s("abstract")],face:zh-fangsong,size:9.5pt,indent:2em,above:10pt)}
  if meta.keywords_list.len()>0{row([#strong[[关键词]　]#meta.keywords_list.join("　")],face:zh-fangsong,size:9.5pt,indent:2em,below:18pt)}
  set heading(numbering:(..v)=>{
    let n=v.pos()
    let patterns=("一、","（一）","1.","（1）","a)")
    numbering(patterns.at(calc.min(n.len() - 1,4)),n.last())
  })
  show heading:set text(font:zh-serif,size:11pt,weight:"regular")
  show heading.where(level:1):set text(size:12.5pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(font:zh-kai)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set block(inset:(left:2em))
  show heading.where(level:3):set block(inset:(left:2em))
  show heading:set block(width:100%,above:6.5pt,below:6.5pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:5pt,below:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:9.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:9.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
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
  if has(s("notes")){s("notes")}
  if has(s("bib_manual")){footnote(s("bib_manual"))}
  if authors.len()>0{
    for a in authors{
      for u in a.at("affiliation_list",default:()){if has(u.name){row([#a.name　#u.name],face:zh-kai,size:10pt)}}
      if has(a.at("email",default:"")){row(a.email,face:latin-serif,size:9pt)}
    }
  }
  if not meta.is_blind{
    if has(m("author_bio")){row([（#m("author_bio")）],face:zh-kai,size:10pt,pos:right)}
    if has(m("contact")){row([联系信息：#m("contact")],size:10pt)}
    if has(s("acknowledgements")){row(s("acknowledgements"),size:10pt)}
  }
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    if has(m("title_en")){row(m("title_en"),face:latin-serif,size:14pt,weight:"bold",pos:center,above:16pt,sticky:true)}
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],face:latin-serif,size:10pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif,size:10pt)}
  }
}
