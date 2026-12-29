#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:)) = {
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let english=meta.lang_code.starts-with("en")
  let main-font=if english{latin-serif}else{zh-serif}
  let continuation=if english{[(continued)]}else{[（續）]}
  show: oni-academic-defaults.with(quote-inset:(x:2em),continued:(i,last)=>if i>0{block(width:100%,{align(left,continuation);v(4pt)})},repeat-caption:true,table-align:left)
  show: oni-figures
  let people=if meta.at("is_blind",default:false){()}else{meta.at("authors",default:())}
  set document(title:meta.title,author:people.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:31.8mm,right:31.8mm),numbering:"1",number-align:bottom+center)
  set text(font:main-font,lang:if english{"en"}else{"zh"},region:if english{"US"}else{"TW"},size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),clearance:7pt,gap:4pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  let row(body,face:main-font,size:12pt,pos:left,weight:"regular",above:6pt,below:6pt,sticky:false)=if has(body){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face) if face!=none
      set text(size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:pos==left)
      align(pos,body)
    })
  }
  let title-page(title,abstract,keys,en:false,show-people:false)={
    let face=if en{latin-serif}else{if english{none}else{zh-serif}}
    if has(title){row(title,face:face,size:18pt,weight:"bold",pos:center,above:18pt,below:18pt,sticky:true)}
    if show-people and people.len()>0{
      for a in people{
        let orgs=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
        if orgs.len()==0 and has(a.at("affiliation",default:"")){orgs=(a.affiliation,)}
        row(a.at("name",default:""),face:face,pos:center,above:3pt,below:3pt,sticky:true)
        if orgs.len()>0{row(orgs.join([；]),face:face,pos:center,size:11pt,above:0pt,below:6pt)}
      }
    }
    if has(abstract){
      row(if en{[Abstract]}else{[摘要]},face:face,size:12pt,weight:"bold",pos:center,sticky:true)
      row(abstract,face:face)
    }
    if has(keys){
      row([#text(weight:"bold")[#if en{[Keywords: ]}else{[關鍵詞：]}]#keys],face:face,above:12pt)
    }
  }
  let main-keys=meta.keywords_list
  let paired-zh=m("chinese_keywords")
  if english{
    let sorted=main-keys.enumerate().sorted(key:e=>lower(e.last()))
    let parts=paired-zh.split("；")
    if has(paired-zh) and parts.len()==main-keys.len(){
      paired-zh=sorted.map(e=>parts.at(e.first())).join("；")
    }
    main-keys=sorted.map(e=>e.last())
  }
  if english{title-page(meta.title,s("abstract"),main-keys.join(", "),en:true,show-people:true)}
  else{title-page(meta.title,s("abstract"),main-keys.join("、"),show-people:true)}
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){pagebreak(weak:true)}
  let hnum(..ns)={
    let n=ns.pos()
    let pats=("壹、","一、","（一）","1.","(1)")
    numbering(pats.at(calc.min(n.len() - 1,4)),n.last()).replace("贰","貳").replace("叁","參").replace("陆","陸").replace("万","萬").replace("亿","億")
  }
  set heading(numbering:if english{none}else{hnum})
  show heading:set text(font:main-font,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(style:if english{"italic"}else{"normal"})
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:3):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set block(width:100%,above:8pt,below:8pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:8pt,below:8pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:8pt,below:8pt,sticky:true)
  show heading.where(level:4):it=>if english{strong[#it.body. ]}else{block(width:100%,above:8pt,below:8pt,sticky:true,it)}
  show heading.where(level:5):it=>if english{strong(emph([#it.body. ]))}else{strong[#counter(heading).display(hnum)#it.body。 ]}
  show quote.where(block:true):set text(font:if english{latin-serif}else{zh-kai},style:if english{"italic"}else{"normal"},size:12pt)
  show quote.where(block:true):set block(above:12pt,below:12pt)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(position:top)
  show figure:set block(above:12pt,below:12pt)
  show figure:set align(left)
  show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[表]})
  show figure.caption:c=>block(width:100%,sticky:true,{
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    if c.numbering!=none{
      align(left,strong([#c.supplement #c.counter.display(c.numbering)]))
      parbreak()
    }
    align(left,if english{emph(c.body)}else{c.body})
    v(4pt)
  })
  set table(align:center+top)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  set math.equation(numbering:"(1)",supplement:if english{[Equation]}else{[式]})
  if has(s("body")){oni-run-in-headings(s("body"),levels:if english{(4,5)}else{(5,)})}
  if has(s("notes")){s("notes")}
  let manual=s("bib_manual")
  let all=slots.at("bib_entries",default:())
  if has(manual) or all.len()>0{
    heading(numbering:none)[#if english{[References]}else{[參考文獻]}]
    if has(manual){manual}
    if all.len()>0{
      let ordered=all.filter(e=>e.lang=="zh")+all.filter(e=>e.lang!="zh")
      oni-bib-default(mode:"hanging",entries:ordered,hanging-indent:2em,leading:6pt,entry-spacing:6pt)
    }
  }
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    counter(heading).update(0)
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 {
        if cuts.len() <= 1 { lab }
        else if english { lab + " " + numbering("A", ns.first()) }
        else { lab + numbering("一", ns.first()) }
      } else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#lab]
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
    render-appendix(s("appendix"),lab:if english{"Appendix"}else{"附錄"},formula-label:if english{[Equation]}else{[式]},flow:x=>oni-run-in-headings(x,levels:if english{(4,5)}else{(5,)}))
  }
  if english{
    if has(m("chinese_title")) or has(m("chinese_abstract")) or has(paired-zh){
      pagebreak(weak:true)
      oni-passage("zh-TW",title-page(m("chinese_title"),m("chinese_abstract"),paired-zh))
    }
  }else{
    if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
      pagebreak(weak:true)
      title-page(m("title_en"),s("abstract-en"),meta.keywords_en_list.join(", "),en:true)
    }
  }
}
