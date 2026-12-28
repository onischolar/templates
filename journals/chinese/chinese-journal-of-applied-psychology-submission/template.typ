#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（续）];v(4pt)})},repeat-caption:true)
  show: oni-caption-en-above
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let en=meta.lang_code=="en"
  let label(zh,en-text)=if en{en-text}else{zh}
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:if en{latin-serif}else{zh-serif},size:12pt,lang:if en{"en"}else{"zh"},top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:if en{.5in}else{2em},all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,font:zh-serif,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:pos==left)
      align(pos,c)
    })
  }
  let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has)).flatten().dedup()
  let all-units=authors.map(a=>a.at("affiliation_list",default:()).filter(u=>has(u.name))).flatten()
  let unit-number(a)=a.at("affiliation_list",default:()).map(u=>units.position(v=>v==u.name)).filter(x=>x!=none).map(x=>str(x+1)).dedup().join(",")
  let author-line(english:false)=authors.map(a=>{
    let e=a.at("name_en",default:"")
    let name=if english and has(e){e}else if not english or en{a.name}else{""}
    if has(name){
      name
      let nums=unit-number(a)
      if has(nums){super(nums)}
      if has(m("corresponding")) and a.name==m("corresponding"){super([\*])}
    }
  }).filter(has).join(h(1em))
  if has(s("self-check")){row(s("self-check"));pagebreak(weak:true)}
  row(meta.title,font:if en{latin-serif}else{zh-strong},size:18pt,weight:"bold",pos:center,sticky:true)
  if authors.len()>0{
    row(author-line(english:en),font:if en{latin-serif}else{zh-serif},size:12pt,pos:center,sticky:true)
    for (i,u) in units.enumerate(){row([#(i+1). #u],size:10.5pt,pos:center,above:0pt,below:2pt)}
  }
  let primary-ab=if has(s("abstract")){s("abstract")}else{s(if en{"abstract-en"}else{"abstract-zh"})}
  if has(primary-ab){row([#strong(label([摘要：],[Abstract:])) #primary-ab],size:11pt,font:if en{latin-serif}else{zh-serif})}
  if has(s("implications")){row([#strong(label([〖应用启示〗],[Practical implications:])) #s("implications")],size:11pt)}
  if meta.keywords_list.len()>0{row([#strong(label([关键词：],[Keywords:])) #meta.keywords_list.join(if en{"; "}else{"；"})],size:11pt,font:if en{latin-serif}else{zh-serif})}
  if has(m("clc")){row([#label([中图分类号：],[CLC:]) #m("clc")],size:10.5pt)}
  if not meta.is_blind and has(m("funding")){row([#label([基金项目：],[Funding:]) #m("funding")],size:10.5pt)}
  if not en and has(m("title_en")){row(m("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,sticky:true)}
  if not en and authors.len()>0 and has(m("title_en")){
    row(author-line(english:true),font:latin-serif,size:12pt,pos:center,sticky:true)
    for (i,u) in units.enumerate(){
      let ue=all-units.find(v=>v.name==u).at("name_en",default:"")
      if has(ue){row([#(i+1). #ue],font:latin-serif,size:10pt,pos:center,above:1pt,below:2pt)}
    }
  }
  if not en and has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:11pt)}
  if not en and meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  if en and has(m("title_zh")){row(m("title_zh"),font:zh-strong,size:14pt,weight:"bold",pos:center)}
  if en and has(s("abstract-zh")){row([#strong[摘要：] #s("abstract-zh")],font:zh-serif,size:11pt)}
  if en and has(m("keywords_zh")){row([#strong[关键词：] #m("keywords_zh")],size:11pt)}
  set heading(numbering:"1.1")
  show heading:set text(font:if en{latin-serif}else{zh-strong},weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:9pt,below:9pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:label([图],[Figure]))
  show figure.where(kind:table):set figure(supplement:label([表],[Table]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:if en{latin-serif}else{zh-serif},size:11pt,weight:"regular")
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:label([式],[Equation]))
  s("body")
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = context {
    let saved-headings = counter(heading).get()
    let saved-images = counter(figure.where(kind: image)).get().first()
    let saved-tables = counter(figure.where(kind: table)).get().first()
    let saved-equations = counter(math.equation).get().first()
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
    counter(figure.where(kind: image)).update(saved-images)
    counter(figure.where(kind: table)).update(saved-tables)
    counter(math.equation).update(saved-equations)
    counter(heading).update(saved-headings)
  }
  if has(s("appendix")){
    render-appendix(s("appendix"),lab:if en{"Appendix"}else{"附录"},formula-label:if en{[Equation]}else{[式]})
  }
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if not meta.is_blind and has(s("acknowledgements")){heading(numbering:none)[#label([致谢],[Acknowledgments])];s("acknowledgements")}
  let manual=s("bib_manual")
  let entries=slots.at("bib_entries",default:())
  if has(manual) or entries.len()>0{
    heading(numbering:none)[#label([参考文献],[References])]
    if has(manual){set par(first-line-indent:0pt);manual}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:2em,leading:6pt,entry-spacing:6pt)
    }else{
      let sorted=entries.sorted(key:e=>e.order)
      let ordered=sorted.filter(e=>e.lang=="zh")+sorted.filter(e=>e.lang!="zh")
      oni-bib-default(mode:"hanging",entries:ordered,hanging-indent:2em,leading:6pt,entry-spacing:6pt)
    }
  }
  if not meta.is_blind{
    if has(m("author_bio")){row([#label([作者简介：],[Author biography:]) #m("author_bio")],size:10.5pt)}
    if has(m("contact")){row([#label([通讯信息：],[Contact:]) #m("contact")],size:10.5pt)}
    for a in authors{if has(a.at("email",default:"")){row([#a.name: #a.email],size:10.5pt)}}
  }
  if has(s("abstract")) and has(s(if en {"abstract-en"} else {"abstract-zh"})) and s("abstract")!=s(if en {"abstract-en"} else {"abstract-zh"}) {
    block(width:100%,text(style:"italic",if en {"Both English abstract fields contain text. The other version is retained in your manuscript. Clear the main abstract field to use it."}
      else if meta.at("lang",default:"zh-CN")=="zh-TW" {"兩個中文摘要欄都有內容。目前使用主摘要；若要改用中文專用欄，請清空主摘要。"}
      else {"两个中文摘要栏都有内容。当前使用主摘要；如需改用中文专用栏，请清空主摘要。"}))
  }
}
