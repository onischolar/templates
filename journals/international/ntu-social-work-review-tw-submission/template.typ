#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
  let en=meta.lang_code=="en"
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({if en{[(Continued)]}else{[（續）]};v(4pt)})},repeat-caption:true,table-align:left)
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let both-zh=meta.lang_code!="en" and slots.at("abstract",default:none) not in (none,[],[ ],"") and slots.at("abstract-zh",default:none) not in (none,[],[ ],"")
  let s(k)=if k=="abstract" and meta.lang_code!="en" and slots.at(k,default:none) in (none,[],[ ],""){slots.at("abstract-zh",default:none)}else{slots.at(k,default:none)}
  let has(x)=x not in (none,"",[])
  let named = not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let face=if en{latin-serif}else{zh-serif}
  let type-names=(
    research:([研究論文或論述],[Research Article]),
    review:([研究議題討論],[Research Issues or Review Article]),
    note:([研究紀要],[Research Note]),
    "book-review":([書評],[Book Review]),
  )
  let cat=type-names.at(m("article_type"),default:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:face,size:12pt,lang:if en{"en"}else{"zh"},region:if en{none}else{"TW"},top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:if en{.5in}else{2em},all:true),leading:6pt,spacing:6pt,justify:not en)
  set footnote.entry(separator:line(length:45mm,stroke:.5pt),clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:face,size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let row(c,font:face,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false,indent:0pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:6pt,spacing:6pt,justify:not en and pos==left)
      align(pos,c)
    })
  }
  let star=has(m("title_note"))
  set footnote(numbering:n=>str(calc.max(1,n - if star{1}else{0})))
  row([#meta.title#if has(m("subtitle")){[#if en{[: ]}else{[：]}#m("subtitle")]}#if star{footnote(numbering:"*",m("title_note"))}],weight:"bold",pos:center,above:14pt,below:14pt,sticky:true)
  let full=has(s("abstract")) or has(s("body")) or has(s("abstract-en")) or has(m("word_count")) or named
  if cat!=none{row([#if en{[Article category: ]}else{[論文性質：]}#cat.at(if en{1}else{0})],pos:center)}
  if has(m("word_count")){row([#if en{[Word count (including references): ]}else{[字數統計（含參考書目）：]}#m("word_count")],pos:center)}
  if named{
    for a in authors{
      row(a.name,weight:"bold",pos:center,sticky:true)
      for u in a.at("affiliation_list",default:()){if has(u.name){row(u.name,pos:center)}}
      if has(a.at("email",default:"")){row(a.email,font:latin-serif,pos:center)}
    }
    if has(m("author_bio")){row(m("author_bio"))}
    if has(m("funding")){row(m("funding"))}
    if has(s("acknowledgements")){row(s("acknowledgements"))}
  }
  if has(s("abstract")) or meta.keywords_list.len()>0{
    pagebreak(weak:true)
    row(if en{[Abstract]}else{[摘要]},weight:"bold",pos:center,sticky:true)
    if has(s("abstract")){row(s("abstract"),indent:if en{0pt}else{2em})}
    if both-zh{row([另填的中文摘要仍保留於原稿，請合併至主摘要後提交。])}
    if meta.keywords_list.len()>0{row([#strong(if en{[Keywords: ]}else{[關鍵詞：]})#meta.keywords_list.join(if en{", "}else{"、"})])}
  }
  let fmt(..v)={
    let n=v.pos()
    let pat=("壹、","一、","（一）","1.","（1）")
    str(numbering(pat.at(calc.min(n.len() - 1,4)),n.last())).replace("贰","貳").replace("叁","參").replace("陆","陸").replace("万","萬").replace("亿","億")
  }
  set heading(numbering:if en{none}else{fmt})
  show heading:set text(font:face,size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set par(first-line-indent:0pt,justify:false) if en
  show heading:set par(first-line-indent:0pt,justify:false) if not en
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(width:100%,above:6pt,below:6pt,sticky:true) if en
  show heading:set block(width:100%,above:6pt,below:6pt,sticky:true) if not en
  show heading.where(level:1):set align(center)
  show heading.where(level:3):it=>if en{emph(it)}else{it}
  show heading.where(level:4):it=>if en{strong[#it.body. ]}else{it}
  show heading.where(level:5):it=>if en{strong(emph([#it.body. ]))}else{it}
  show quote.where(block:true):it=>block(width:100%,inset:(left:2em),above:6pt,below:6pt,{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    it.body
  })
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:linebreak())
  show figure.caption:c=>block(width:100%,sticky:true,{
    set text(size:12pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    align(left,c)
    v(4pt)
  })
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  set math.equation(numbering:"(1)",supplement:if en{[Equation]}else{[式]})
  if has(s("body")){
    if has(s("abstract")) or meta.keywords_list.len()>0 or full{pagebreak(weak:true)}
    if en{oni-run-in-headings(s("body"),levels:(4,5))}else{s("body")}
  }
  if has(s("research-ethics")){
    row(if en{[Research Ethics]}else{[研究倫理處理情形]},weight:"bold",sticky:true)
    s("research-ethics")
  }
  if has(s("notes")){s("notes")}
  let entries=s("bib_entries")
  let all=if entries==none{()}else{entries}
  let manual=s("bib_manual")
  let east=all.filter(e=>e.lang in ("zh","ja"))
  let west=all.filter(e=>e.lang not in ("zh","ja"))
  let wanted=if has(m("order_keys")){str(m("order_keys")).split().filter(has)}else{()}
  let sorted-es(es)=if wanted.len()==0{es}else{es.sorted(key:e=>{
    let idx=wanted.position(x=>x==e.key)
    if idx==none{(1,e.order)}else{(0,idx)}
  })}
  if all.len()>0 or has(manual){
    pagebreak(weak:true)
    row(if en{[References]}else{[參考文獻]},weight:"bold",pos:center,sticky:true)
    if has(manual){row(manual)}
    if east.len()>0{oni-bib-default(mode:"hanging",entries:sorted-es(east),hanging-indent:2em,leading:6pt,entry-spacing:6pt)}
    if west.len()>0{oni-bib-default(mode:"hanging",entries:west,hanging-indent:2em,leading:6pt,entry-spacing:6pt)}
  }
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
    pagebreak(weak:true)
    render-appendix(s("appendix"),lab:if en{"Appendix"}else{"附錄"},formula-label:if en{[Equation]}else{[式]},flow:x=>if en{oni-run-in-headings(x,levels:(4,5))}else{x})
  }
  let secondary-title=if en{m("title_zh")}else{m("title_en")}
  let second=if en{s("abstract-zh")}else{s("abstract-en")}
  let kw=if en{m("keywords_zh")}else{meta.keywords_en_list.join(", ")}
  if has(secondary-title) or has(second) or has(kw){
    pagebreak(weak:true)
    let trans-face=if en{zh-serif}else{latin-serif}
    row(if en{oni-passage("zh-TW",secondary-title)}else{secondary-title},font:trans-face,weight:"bold",pos:center,sticky:true)
    if has(second){
      row(if en{oni-passage("zh-TW",[摘要])}else{[Abstract]},font:trans-face,weight:"bold",pos:center,sticky:true)
      row(if en{oni-passage("zh-TW",second)}else{second},font:trans-face,indent:if en{2em}else{0pt})
    }
    if has(kw){row(if en{oni-passage("zh-TW",[#strong[關鍵詞：]#kw])}else{[#strong[Keywords: ]#kw]},font:trans-face)}
  }
}
