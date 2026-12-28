#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（续）];v(4pt)})},repeat-caption:true)
  set footnote(numbering: page-footnotes("[1]"))
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(c)=c not in (none,"",[])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let attachment= m("document_kind")=="author-page"
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:26mm,numbering:"· 1 ·",number-align:bottom+center)
  set text(font:zh-serif,size:11.5pt,lang:"zh",top-edge:11.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)

  set footnote.entry(separator:line(length:45mm,stroke:.5pt),clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:it=>{show super:x=>x.body;it}

  let row(c,face:zh-serif,size:11.5pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false,indent:0pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,c)
    })
  }

  if attachment {
    set page(numbering:none)
    row(meta.title,face:zh-strong,size:20pt,weight:"bold",pos:center,above:32pt,below:22pt,sticky:true)
    if has(m("subtitle")){row([——#m("subtitle")],size:15pt,pos:center,sticky:true)}
    if authors.len()>0 or has(m("author_bio")) or has(m("contact")) or has(m("funding")) or has(s("acknowledgements")){
      row([作者信息],face:zh-strong,size:16pt,weight:"bold",pos:center,below:12pt,sticky:true)
      for a in authors{
        row(a.name,weight:"bold",sticky:true)
        if has(a.at("name_en",default:"")){row(a.name_en,face:latin-serif)}
        for u in a.at("affiliation_list",default:()){if has(u.name){row(u.name)}}
        if has(a.at("email",default:"")){row(a.email,face:latin-serif)}
      }
      if has(m("author_bio")){row([作者简介：#m("author_bio")])}
      if has(m("contact")){row([联系方式：#m("contact")])}
      if has(m("funding")){row([基金项目：#m("funding")])}
      if has(s("acknowledgements")){row(s("acknowledgements"))}
    }
  }else{
    row(meta.title,face:zh-strong,size:20pt,weight:"bold",pos:center,above:20pt,below:18pt,sticky:true)
    if has(m("subtitle")){row([——#m("subtitle")],size:15pt,pos:center,sticky:true)}
    if authors.len()>0{
      row(authors.map(a=>a.name).join("　"),face:zh-kai,size:14pt,pos:center,above:12pt,below:22pt)
    }
    if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[摘　要：]#s("abstract")],face:zh-fangsong,size:11.5pt,indent:2em,above:10pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],face:zh-fangsong,size:11.5pt,indent:2em)}
    if named{
      let infos = authors.map(a=>[ #a.name#if a.at("affiliation_list",default:()).len()>0{[，#a.affiliation_list.map(u=>u.name).filter(has).join("、")]} ]).join("；")
      if has(infos) or has(m("author_bio")){row([#text(font:zh-strong,weight:"bold")[作者简介：]#infos#if has(m("author_bio")){[；#m("author_bio")]}],face:zh-fangsong,indent:2em)}
      if has(m("contact")){row([#text(font:zh-strong,weight:"bold")[联系方式：]#m("contact")],face:zh-fangsong,indent:2em)}
      if has(m("funding")){row([#text(font:zh-strong,weight:"bold")[基金项目：]#m("funding")],face:zh-fangsong,indent:2em)}
    }
    if has(m("clc")){row([#text(font:zh-strong,weight:"bold")[中图分类号：]#m("clc")],face:zh-fangsong,indent:2em,below:12pt)}
    set heading(numbering:(..v)=>{
      let n=v.pos()
      let patterns=("一、","（一）","1.","（1）","a)")
      numbering(patterns.at(calc.min(n.len()-1,4)),n.last())
    })
    show heading:set text(font:zh-strong,size:12pt,weight:"bold")
    show heading.where(level:1):set text(size:13pt)
    show heading.where(level:1):set align(center)
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading.where(level:2):set block(inset:(left:2em))
    show heading.where(level:3):set block(inset:(left:2em))
    show heading.where(level:4):set block(inset:(left:2em))
    show heading:set block(width:100%,above:10pt,below:10pt,sticky:true)
    set figure(numbering:"1",gap:4pt)
    show figure:set block(above:6pt,below:6pt)
    show figure.where(kind:image):set figure(supplement:[图])
    show figure.where(kind:table):set figure(supplement:[表])
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:h(.5em))
    show figure.caption:c=>block(width:100%,sticky:c.position==top,{
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      align(center,c)
      if c.position==top{v(4pt)}
    })
    set table(align:(x,y)=>if y==0{center+top}else{left+top})
    show table.cell:set text(size:10pt)
    show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    set math.equation(numbering:"(1)",supplement:[式])
    s("body")
    let render-appendix(doc) = context {
      let saved-headings = counter(heading).get()
      let saved-images = counter(figure.where(kind: image)).get().first()
      let saved-tables = counter(figure.where(kind: table)).get().first()
      let saved-equations = counter(math.equation).get().first()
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
      counter(figure.where(kind: image)).update(saved-images)
      counter(figure.where(kind: table)).update(saved-tables)
      counter(math.equation).update(saved-equations)
      counter(heading).update(saved-headings)
    }
    if has(s("appendix")){ render-appendix(s("appendix")) }
    if has(s("figures")){s("figures")}
    if has(s("tables")){s("tables")}
    if has(s("notes")){s("notes")}
    if has(s("bib_manual")){footnote(s("bib_manual"))}
    if named and has(s("acknowledgements")){row(s("acknowledgements"))}
    if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
      pagebreak(weak:true)
      row(m("title_en"),face:latin-serif,size:14pt,weight:"bold",pos:center,below:10pt,sticky:true)
      if named and authors.len()>0{row(authors.map(a=>{let n=a.at("name_en",default:"");if has(n){n}else{a.name}}).join(", "),face:latin-serif,size:12pt,pos:center)}
      if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],face:latin-serif,size:11.5pt)}
      if meta.keywords_en_list.len()>0{row([#strong[Key Words: ]#meta.keywords_en_list.join("; ")],face:latin-serif)}
    }
  }
}
