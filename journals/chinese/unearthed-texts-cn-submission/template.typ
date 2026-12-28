#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let filled(x)=x not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let content-slot(k)=slots.at(k,default:none)
  let people=if meta.is_blind{()}else{meta.authors}
  let endnotes=field("note_place")!="foot"
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote(numbering:"[1]")
  let anchor(n)=label("unearthed-note-"+str(n))
  set footnote.entry(separator:if endnotes{[]}else{line(length:32%,stroke:.5pt)},indent:0pt,clearance:if endnotes{0pt}else{8pt},gap:if endnotes{0pt}else{3pt})
  show footnote.entry:f=>if endnotes{none}else{f}
  show footnote:f=>if endnotes{context{
    let n=counter(footnote).at(f.location()).first()
    super(link(anchor(n),numbering("[1]",n)))
  }}else{f}
  show footnote.entry:set text(size:9.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let line-item(c,font:zh-serif,size:12pt,w:"regular",where:left,after:6pt,keep:false)=block(width:100%,below:after,sticky:keep,{
    set text(font:font,size:size,weight:w)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  line-item(meta.title,font:zh-strong,size:20pt,w:"bold",where:center,after:12pt,keep:filled(field("subtitle")) or people.len()>0)
  if filled(field("subtitle")){line-item([——#field("subtitle")],font:zh-strong,size:15pt,where:center,keep:people.len()>0)}
  for a in people{
    let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(filled)
    line-item([#text(font:zh-kai,size:13pt,a.name)#if units.len()>0{[　#units.join("；")]}],size:11pt,where:center)
  }
  if filled(content-slot("abstract")){line-item([#strong[摘要：]#content-slot("abstract")],font:zh-serif,size:11pt)}
  if meta.keywords_list.len()>0{line-item([#strong[关键词：]#meta.keywords_list.join("　")],size:11pt,after:12pt)}
  if not meta.is_blind{
    let fields=(("funding","基金项目："),("author_bio","作者简介："),("contact_address","联系方式："),("corresponding_info","通信作者："))
    let details=fields.filter(x=>filled(field(x.first())))
    if details.len()>0{
      let info=block(width:100%,{
        line(length:36%,stroke:.5pt)
        for (k,l) in details{line-item([#strong[#l]#field(k)],size:9.5pt,after:3pt)}
      })
      context{if measure(info,width:159mm).height < 55mm{place(bottom,float:true,clearance:8pt,info)}else{info}}
    }
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()>0{
      let a=n.last()
      if n.len()==1{numbering("一、",a)}
      else if n.len()==2{[（#numbering("一",a)）]}
      else if n.len()==3{numbering("1.",a)}
      else{[(#a)]}
    }
  })
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show figure:set block(above:6pt,below:6pt)
  set figure(numbering:"1")
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:4pt,align(left,text(size:9.5pt,p.note)))}
    if not endnotes{p.footnotes}
  })
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set math.equation(numbering:"(1)",number-align:end)
  if filled(content-slot("body")){content-slot("body")}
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
  if filled(content-slot("appendix")){ render-appendix(content-slot("appendix")) }
  if not meta.is_blind and filled(content-slot("acknowledgements")){line-item([#strong[附记：]#content-slot("acknowledgements")])}
  if endnotes{
    context{
      let notes=query(footnote)
      if notes.len()>0{
        line-item([注释],font:zh-strong,keep:true)
        for f in notes{
          let n=counter(footnote).at(f.location()).first()
          block(width:100%,{
            set text(size:10pt)
            set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
            [#numbering("[1]",n)#anchor(n) #f.body]
          })
        }
      }
    }
  }
  if filled(content-slot("bib_manual")){
    line-item([补充文献],font:zh-strong,keep:true)
    content-slot("bib_manual")
  }
  if filled(field("title_en")) or filled(content-slot("abstract-en")) or meta.keywords_en_list.len()>0{
    if filled(field("title_en")){line-item(field("title_en"),font:latin-serif,size:15pt,w:"bold",where:center,keep:people.len()>0)}
    for a in people{
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name_en",default:"")).filter(filled)
      let name=a.at("name_en",default:"")
      if filled(name){line-item([#name#if units.len()>0{[　#units.join("; ")]}],font:latin-serif,size:11pt,where:center)}
    }
    if filled(content-slot("abstract-en")){line-item([#strong[Abstract: ]#content-slot("abstract-en")],font:latin-serif,size:11pt)}
    if meta.keywords_en_list.len()>0{line-item([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  }
}
