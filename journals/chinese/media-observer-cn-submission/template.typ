#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let ok(v)=v not in (none,"",[],[ ])
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let people=if meta.is_blind{()}else{meta.authors}
  let units=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let distinct=units.map(a=>a.name).filter(ok).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:23mm,y:25.4mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  // Explanatory notes remain distinct from the prescribed numeric reference list.
  set footnote(numbering:"①")
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:f=>none
  let note-label(n)=label("media-note-"+str(n))
  show footnote:f=>context{
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),numbering("①",n)))
  }
  let row(c,font:zh-serif,size:11pt,weight:"regular",pos:left,gap:6pt,sticky:false)=block(width:100%,below:gap,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,font:zh-serif,size:23pt,weight:"bold",pos:center,gap:14pt,sticky:ok(get("subtitle")) or people.len()>0)
  if ok(get("subtitle")){row([——#get("subtitle")],size:15pt,weight:"bold",pos:center,sticky:people.len()>0)}
  if people.len()>0{
    row(people.map(a=>a.name).join("　"),font:zh-kai,size:14pt,pos:center,gap:10pt)
    if distinct.len()>0{row([（#distinct.join("；")）],size:10.5pt,pos:center,gap:10pt)}
  }
  if ok(slot("abstract")){row([#text(font:zh-strong)[【摘　要】]#slot("abstract")],font:zh-fangsong,size:11pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[【关键词】]#meta.keywords_list.join("；")],font:zh-fangsong,size:11pt)}
  let codes=()
  for (k,l) in (("clc","【中图分类号】"),("document_code","【文献标识码】")){
    if ok(get(k)){codes.push([#text(font:zh-strong,l)#get(k)])}
  }
  if codes.len()>0{row(codes.join(h(1em)),font:zh-fangsong,size:10pt)}
  if not meta.is_blind{
    let details=(("author_bio","【作者简介】"),("funding","【基金项目】"),("contact_address","【联系方式】"),("corresponding_info","【通信作者】")).filter(x=>ok(get(x.first())))
    if details.len()>0{
      let note=block(width:100%,{
        line(length:35%,stroke:.5pt)
        for (k,l) in details{row([#strong[#l]#get(k)],size:9.5pt,gap:3pt)}
      })
      context{if measure(note,width:164mm).height < 55mm{place(bottom,float:true,clearance:8pt,note)}else{note}}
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
  show heading:set text(font:zh-kai,size:11pt)
  show heading.where(level:1):set text(font:zh-strong,size:13pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set block(inset:(left:2em))
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  // The 2026 printed sample uses a complete fine grid rather than only three rules.
  set table(stroke:.5pt)
  show table.cell:set text(size:9.5pt)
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
    if p.note!=none{block(width:100%,above:4pt,align(left,text(size:9pt,p.note)))}
  })
  set math.equation(numbering:"(1)",number-align:end)
  if ok(slot("body")){slot("body")}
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
  if ok(slot("appendix")){ render-appendix(slot("appendix")) }
  if not meta.is_blind and ok(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  context{
    let notes=query(footnote)
    if notes.len()>0{
      row([注释：],font:zh-strong,sticky:true)
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,{
          set text(size:9.5pt)
          set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
          [#numbering("①",n)#note-label(n) #f.body]
        })
      }
    }
  }
  if ok(slot("bibliography")){
    block(width:100%,above:7pt,sticky:true,{line(length:35%,stroke:.6pt);row([参考文献：],font:zh-strong,size:10pt,sticky:true)})
    {set par(justify:false);render-bib(slot("bibliography"),size:9.5pt,leading:4.5pt,entry-spacing:4.5pt)}
  }
  if ok(get("title_en")) or ok(slot("abstract-en")) or meta.keywords_en_list.len()>0 or people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){
    if ok(get("title_en")){row(get("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,gap:11pt,sticky:people.len()>0)}
    if people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){row(emph(people.map(oni-a => oni-a.at("name_en", default: "")).filter(oni-name => oni-name not in (none, "")).join(", ")),font:latin-serif,size:11pt,pos:center)}
    if ok(slot("abstract-en")){row([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join(", ")],font:latin-serif)}
  }
}
