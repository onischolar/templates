#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:), slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E7%BB%BC%E5%90%88%E6%80%A7%E6%9C%9F%E5%88%8A%E6%96%87%E7%8C%AE%E5%BC%95%E8%AF%81%E6%8A%80%E6%9C%AF%E8%A7%84%E8%8C%83%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%89/%E7%BB%BC%E5%90%88%E6%80%A7%E6%9C%9F%E5%88%8A%E6%96%87%E7%8C%AE%E5%BC%95%E8%AF%81%E6%8A%80%E6%9C%AF%E8%A7%84%E8%8C%83%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%89.csl")
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let p(v)=v not in (none,"",[],[ ],())
  let circle(n)=if n>=1 and n<=20{str.from-unicode(9311+n)}else if n<=35 and n>=21{str.from-unicode(12860+n)}else if n<=50 and n>=36{str.from-unicode(12941+n)}else{numbering("(1)",n)}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom,footer-descent:12pt)
  set text(font:zh-serif,size:11pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:2em,justify:true,leading:5.5pt,spacing:5.5pt)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1 {numbering("一、",a.last())}
    else if a.len()==2 {numbering("（一）",a.last())}
    else if a.len()==3{numbering("1.",a.last())}
    else{numbering("（1）",a.last())}
  })
  show heading:set text(font:zh-sans,size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:6.5pt,below:6.5pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:1):set text(size:12pt)
  show quote.where(block:true):q=>block(width:100%,above:5.5pt,below:5.5pt,pad(left:2em,{set text(font:zh-kai);set par(first-line-indent:(amount:2em,all:true),justify:true);par(q.body)}))
  // Native footnotes are the source-accurate citation input; the CSL fallback is not a replacement for manually formatted source-specific citations.
  // True page-based numbering applies both to manual notes and generated notes.
  let targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:it=>if not other-style and (it.dest in targets) {it.body}else{it}
  set footnote.entry(separator:line(length:100%,stroke:.5pt),gap:3pt,clearance:11pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show footnote.entry:it=>{show super:s=>s.body;it}
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.55em))
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show figure.where(kind:table):f=>{
    if f.caption!=none{block(width:100%,sticky:true,below:f.gap,align(center,f.caption))}
    set align(center)
    show block:set block(breakable:true)
    f.body
  }
  set table(align:left+top,stroke:none,inset:(x:3pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>{
    let head=t.children.at(0,default:none)
    if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..head.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  let plain(c)={set par(first-line-indent:0pt,justify:false);c}
  let front(c)={
    set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:true,leading:5.8pt,spacing:5.8pt)
    c
  }
  block(width:100%,sticky:true,above:0pt,below:12pt,align(center,plain(text(font:zh-sans,weight:"bold",size:18pt,meta.title))))
  if named and authors.len()>0{
    let units=authors.map(a=>a.affiliation_list).flatten().map(x=>x.name).filter(p).dedup()
    block(width:100%,sticky:true,below:5pt,align(center,plain(text(size:12pt,authors.map(a=>{let ids=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1));[#a.name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}).join("　")))))
    if units.len()>0{block(width:100%,below:6pt,align(center,plain(text(size:10.5pt,units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join("；")))))}
  }
  front({
    if p(slot("abstract")){[#strong[摘 要：]#slot("abstract")];parbreak()}
    if meta.keywords_list.len()>0{[#strong[关键词：]#meta.keywords_list.join("；")];parbreak()}
    let codes=(("clc","中图分类号："),("document_code","文献标识码："),("article_number","文章编号："),("doi","DOI：")).filter(((k,s))=>p(get(k)))
    if codes.len()>0{codes.map(((k,s))=>[#s#get(k)]).join("　");parbreak()}
    if p(get("title_en")){block(width:100%,above:8pt,below:6pt,align(center,plain(text(font:latin-serif,weight:"bold",size:13pt,get("title_en")))))}
    let ena=authors.filter(a=>p(a.at("name_en",default:"")))
    if ena.len()>0{align(center,plain(text(font:latin-serif,size:10.5pt,ena.map(a=>a.name_en).join(", "))));parbreak()}
    let units-en=authors.map(a=>a.affiliation_list).flatten().map(x=>x.at("name_en",default:"")).filter(p).dedup()
    if units-en.len()>0{align(center,plain(text(font:latin-serif,size:9pt,units-en.join("; "))));parbreak()}
    if p(slot("abstract-en")){text(font:latin-serif,size:9pt,[#strong[Abstract:] #slot("abstract-en")]);parbreak()}
    if meta.keywords_en_list.len()>0{text(font:latin-serif,size:9pt,[#strong[Keywords:] #meta.keywords_en_list.join("; ")]);parbreak()}
    if p(get("innovation")){[#strong[前沿性及创新点：]#get("innovation")];parbreak()}
    if named and p(get("funding")){[#strong[基金项目：]#get("funding")];parbreak()}
    if named and p(get("contact")){[#strong[联系方式：]#get("contact")];parbreak()}
    if named and p(get("author_bio")){[#strong[作者简介：]#get("author_bio")];parbreak()}
  })
  v(8pt)
  slot("body")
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
  if p(slot("appendix")){ render-appendix(slot("appendix")) }
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.at("bibliography", default: none)
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
  if named{
    if p(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
    if not p(get("author_bio")) and authors.len()>0{
      for a in authors{
        let units=a.affiliation_list.map(u=>u.name).filter(p).dedup()
        let bio=a.at("biography",default:"")
        if units.len()>0 or p(bio){plain(text(size:9pt,[#strong[作者简介：]#a.name#if units.len()>0{[：#units.join("；")]}#if p(bio){[，#bio]}]));parbreak()}
      }
    }
  }
}
