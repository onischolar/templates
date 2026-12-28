#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  show: oni-caption-en-above
  let param(k)=meta.at(k,default:"")
  let get(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let units=authors.map(a=>a.affiliation_list).flatten().map(x=>x.name).filter(has).dedup()
  let person(a)={
    let ix=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    [#a.name#if units.len()>1 and ix.len()>0 {super(ix.join(","))}]
  }
  let unit-list=units.enumerate().map(((i,u))=>[#if units.len()>1 {[(#(i+1)) ]}#u]).join("；")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  // Continuous endnotes, shared by source citations and explanatory notes.
  let note-label(n)=label("pt-endnote-"+str(n))
  let reference-marker(n)=numbering("①",n)
  let bibliography-targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:it=>if it.dest in bibliography-targets {it.body}else{it}
  set footnote(numbering:reference-marker)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),reference-marker(n)))
  }
  let row(content,size:11pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,content)
  })
  row(meta.title,size:18pt,weight:"bold",where:center,below:10pt)
  if authors.len()>0{row(authors.map(a=>a.name).join("　"),size:12pt,where:center,below:6pt)}
  if has(get("abstract")) {
    row([#h(2em)#text(font:zh-strong,weight:"bold")[〖摘要〗]#h(1em)#get("abstract")],size:10.5pt,font:zh-kai,below:4pt)
  }
  if meta.keywords_list.len()>0 {
    row([#h(2em)#text(font:zh-strong,weight:"bold")[〖关键词〗]#h(1em)#meta.keywords_list.join("　")],size:10.5pt,font:zh-kai,below:6pt)
  }
  if has(get("abstract-en")) or meta.keywords_en_list.len()>0 {
    let lang = str(meta.at("lang",default:"zh-CN"))
    let note = if lang in ("zh-TW","zh-HK","zh-Hant") { [本刊投稿須知只列中文摘要和關鍵詞。已填的英文摘要或關鍵詞仍保存在原稿件中。] }
    else if lang.starts-with("zh") { [本刊投稿须知只列中文摘要和关键词。已填的英文摘要或关键词仍保存在原稿件中。] }
    else { [The submission guidelines list only a Chinese abstract and keywords. Your English abstract or keywords remain in the manuscript.] }
    row(note,size:10.5pt,below:6pt)
  }
  if has(param("classification")){row([〖中图分类号〗#param("classification")],below:4pt)}
  if has(param("doc_type")){row([〖文献标识码〗#param("doc_type")],below:4pt)}
  if named {
    if has(param("funding")){row([基金项目：#param("funding")],below:3pt)}
    if units.len()>0{row([作者单位：#unit-list],below:3pt)}
    if has(param("author_bio")){row([作者简介：#param("author_bio")],below:5pt)}
  }
  show quote.where(block:true): it=>block(width:100%,above:19pt,below:19pt,inset:(left:21pt),{
    set text(font:zh-fangsong,size:10.5pt)
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
    it.body
  })
  let number-title(..args)={
    let n=args.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1",n.last())}
    else{numbering("（1）",n.last())}
  }
  set heading(numbering:number-title,supplement:[节])
  show heading:set block(sticky:true,above:7pt,below:7pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set align(left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  get("body")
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
  if has(get("appendix")) { render-appendix(get("appendix")) }
  if named and has(get("acknowledgements")){row([致谢：#get("acknowledgements")])}
  context {
    let notes=query(footnote)
    if notes.len()>0 {
      v(7pt)
      row([〖注释〗],size:12pt,weight:"bold",below:6pt)
      for f in notes {
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,{
          set text(size:10.5pt)
          set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt)
          [#reference-marker(n)#note-label(n) #f.body]
        })
      }
    }
    let manual=slots.at("bib_manual",default:none)
    if manual!=none {
      set text(size:10.5pt)
      set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt)
      manual
    }
  }
  if named {
    if has(param("correspondence")){row([通信作者：#param("correspondence")],below:4pt)}
    if has(param("contact")){row([联系方式：#param("contact")],below:4pt)}
  }
}
