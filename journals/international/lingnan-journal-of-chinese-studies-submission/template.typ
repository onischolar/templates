#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（續）];v(4pt)})},repeat-caption:true)
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:28mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",region:"TW",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote.entry(separator:line(length:45mm,stroke:.5pt),gap:4pt,clearance:8pt)
  show footnote.entry:set text(font:zh-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:it=>{show super:x=>x.body;it}
  let row(c,face:zh-serif,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false,indent:0pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:size/2,spacing:size/2,justify:pos==left)
      align(pos,c)
    })
  }
  let frontnotes=()
  if not meta.is_blind{
    if has(m("funding")){frontnotes.push(m("funding"))}
    if has(s("acknowledgements")){frontnotes.push(s("acknowledgements"))}
  }
  row([#meta.title#if frontnotes.len()>0{footnote(frontnotes.join(parbreak()),numbering:"*")}],size:20pt,weight:"bold",pos:center,above:14pt,below:10pt,sticky:true)
  if frontnotes.len()>0{counter(footnote).update(0)}
  if has(m("subtitle")){row([——#m("subtitle")],size:15pt,weight:"bold",pos:center,sticky:true)}
  if authors.len()>0{row(authors.map(a=>a.name).join("　"),size:13pt,pos:center,below:12pt,sticky:true)}
  if has(s("abstract")){
    row([#text(font:zh-strong,weight:"bold")[【摘　要】]#s("abstract")],size:11pt,indent:2em)
  }
  if meta.keywords_list.len()>0{
    row([#text(font:zh-strong,weight:"bold")[【關鍵詞】]#meta.keywords_list.join("　")],size:11pt,below:12pt)
  }
  set heading(numbering:(..v)=>{
    let n=v.pos()
    let patterns=("一、","（一）","1.","（1）","a)")
    numbering(patterns.at(calc.min(n.len()-1,4)),n.last())
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set pad(left:2em)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:9pt,below:9pt,sticky:true)
  show quote.where(block:true):q=>block(width:100%,above:18pt,below:18pt,{
    set text(font:zh-fangsong,size:12pt,weight:"regular")
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    pad(left:2em,q.body)
  })
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[圖])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    counter(heading).update(0)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#lab A]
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
  if has(s("appendix")){
    render-appendix(s("appendix"),lab:"附錄")
  }
  if has(s("notes")){s("notes")}
  if authors.len()>0{
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has)).flatten().dedup()
    if units.len()>0{row([（作者單位：#units.join("；")）],size:11pt,pos:right)}
    if has(m("author_bio")){row([作者簡介：#m("author_bio")],size:10pt)}
    if has(m("contact")){row([聯絡資料：#m("contact")],size:10pt)}
    let emails=authors.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if emails.len()>0{row(emails.join("；"),size:10pt)}
  }
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    pagebreak(weak:true)
    row(m("title_en"),face:latin-serif,size:15pt,weight:"bold",pos:center,sticky:true)
    let names=authors.map(a=>a.at("name_en",default:"")).filter(has)
    if names.len()>0{row(names.join(", "),face:latin-serif,size:12pt,pos:center,sticky:true)}
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.at("name_en",default:"")).filter(has)).flatten().dedup()
    if units.len()>0{row(units.join("; "),face:latin-serif,size:11pt,pos:center,sticky:true)}
    if has(s("abstract-en")){row(s("abstract-en"),face:latin-serif,size:11pt,indent:2em)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join(", ")],face:latin-serif,size:11pt)}
  }
  let entries=slots.at("bib_entries",default:())
  let manual=s("bib_manual")
  if has(manual) or entries.len()>0{
    row([徵引書目],face:zh-strong,size:12pt,weight:"bold",above:12pt,sticky:true)
    if has(manual){manual}
    if slots.bib_entries.any(e=>e.label!=none){
      {set text(font:zh-serif,size:11pt,top-edge:11pt,bottom-edge:0pt);oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:2em,leading:5.5pt,entry-spacing:5.5pt)}
    }else{
      let wanted=if has(m("bib_order")){str(m("bib_order")).split().filter(has)}else{()}
      let chinese=entries.filter(e=>e.lang=="zh").sorted(key:e=>{
        let n=wanted.position(k=>k==e.key or k==e.id)
        if n==none{wanted.len()+e.index}else{n}
      })
      let foreign=entries.filter(e=>e.lang!="zh").sorted(key:e=>e.order)
      let listed(es)=es.enumerate().map(((i,e))=>{let copy=e;copy.insert("label",text(str(i+1)+"."));copy})
      set text(font:zh-serif,size:11pt,top-edge:11pt,bottom-edge:0pt)
      if chinese.len()>0{
        if foreign.len()>0{row([中文書目],size:11pt,weight:"bold",sticky:true)}
        oni-bib-default(mode:"hanging",entries:listed(chinese),hanging-indent:2em,leading:5.5pt,entry-spacing:5.5pt)
      }
      if foreign.len()>0{
        if chinese.len()>0{row(if foreign.any(e=>e.lang!="en"){[外文書目]}else{[英文書目]},size:11pt,weight:"bold",sticky:true)}
        oni-bib-default(mode:"hanging",entries:listed(foreign),hanging-indent:2em,leading:5.5pt,entry-spacing:5.5pt)
      }
    }
  }
}
