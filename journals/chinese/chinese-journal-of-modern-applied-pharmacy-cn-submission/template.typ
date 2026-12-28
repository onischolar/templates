#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]))
  let p(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let affiliation=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliation.map(a=>a.name).filter(has).dedup()
  let en-unit(u)={
    let item=affiliation.find(a=>a.name==u and has(a.at("name_en",default:none)))
    if item!=none {item.name_en}else{""}
  }
  let name(a,english:false)={
    let label=if english {a.at("name_en",default:"")}else{a.name}
    let nums=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#label#if units.len()>1 and nums.len()>0 {super(nums.join(","))}#if a.at("corresponding",default:false) {super("*")}]
  }
  let unit-list(english:false)=units.enumerate().filter(((i,u))=>not english or has(en-unit(u))).map(((i,u))=>[
     #if units.len()>1 {[#(i+1). ]}#if english {en-unit(u)}else{u}
  ]).join(if english {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  let footer=context {
    set text(font:zh-serif,size:8pt)
    set par(first-line-indent:0pt,leading:2pt)
    line(length:100%,stroke:0.5pt)
    let folio=[·#counter(page).display("1")·]
    let journal=[中国现代应用药学]
    let eng=text(font:latin-serif)[Chin JMAP,]
    if calc.odd(counter(page).get().first()) {
      grid(columns:(1fr,1fr,auto),align:(left,center,right),journal,eng,folio)
    }else{
      grid(columns:(auto,1fr,1fr),align:(left,left,right),folio,eng,journal)
    }
  }
  set page(width:201.4mm,height:275.2mm,margin:(top:19mm,bottom:12.3mm,left:16mm,right:16mm),columns:2,
    footer:footer,footer-descent:1mm)
  set columns(gutter:7.5mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:1.89pt,spacing:1.89pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt,indent:0pt,inset:0pt,leading:4.5pt)=block(width:100%,above:above,below:below,inset:(left:inset,right:inset),{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:indent,leading:leading,spacing:leading,justify:where==left)
    align(where,c)
  })
  let front={
    row(meta.title,size:16pt,font:zh-strong,weight:"bold",where:left,below:10.5pt)
    if signed and authors.len()>0 {
      row([#text(font:zh-kai,size:9pt,weight:"bold",authors.map(a=>name(a)).join("，"))#if units.len()>0 {text(font:zh-serif,size:7.5pt)[（#unit-list()）]}],size:9pt,below:10.5pt)
    }
    if has(slot("abstract")) {
      let abs={
        show regex("(目的|方法|结果|结论)[： ]"):set text(font:zh-strong,weight:"bold")
        slot("abstract")
      }
      row([#text(font:zh-strong,weight:"bold")[摘要：]#abs],font:zh-kai,size:9pt,leading:1.62pt)
    }
    if meta.keywords_list.len()>0 {row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:9pt,leading:1.62pt)}
    if has(p("clc")) or has(p("document_code")) or has(p("article_number")) {
      row([#if has(p("clc")) {[#strong[中图分类号：]#p("clc")#h(2em)]}
        #if has(p("document_code")) {[#strong[文献标志码：]#p("document_code")#h(2em)]}
        #if has(p("article_number")) {[#strong[文章编号：]#p("article_number")]}],size:9pt)
    }
    if has(p("doi")) {row([#strong[DOI:] #p("doi")],size:9pt)}
    {
      set text(lang:"en",font:latin-serif)
      if has(p("title_en")) {row(p("title_en"),size:10.5pt,font:latin-serif,weight:"bold",where:left,above:10.5pt,below:10.5pt)}
      let ens=authors.filter(a=>has(a.at("name_en",default:none)))
      if ens.len()>0 {
        row([#text(weight:"bold",ens.map(a=>name(a,english:true)).join(", "))#if units.any(u=>has(en-unit(u))) {text(size:7.5pt,style:"italic")[(#unit-list(english:true))]}],font:latin-serif,size:9pt,where:left,below:10.5pt)
      }
      if has(slot("abstract-en")) {
        let abs={
          show regex("OBJECTIVE|METHODS|RESULTS|CONCLUSION"):set text(weight:"bold")
          slot("abstract-en")
        }
        row([#strong[ABSTRACT:] #abs],size:9pt,font:latin-serif,leading:1.62pt)
      }
      if meta.keywords_en_list.len()>0 {row([#strong[KEY WORDS:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,leading:1.62pt)}
    }
  }
  let notes-fields=(("funding","基金项目"),("author_bio","作者简介"),("correspondence","*通信作者"))
  let notes={
    line(length:27%,stroke:0.5pt)
    for (key,title) in notes-fields {
      if has(p(key)) {row([#text(font:zh-strong)[#title：]#p(key)],size:7.5pt,leading:1.5pt)}
    }
  }
  let has-notes=signed and notes-fields.any(((key,title))=>has(p(key)))
  context {
    let width=169.4mm
    let h=measure(front,width:width).height
    let nh=if has-notes {measure(notes,width:width).height}else{0pt}
    if h+nh>510pt {
      set page(columns:1)
      front
      if has-notes {notes}
    }else{
      place(top,scope:"parent",float:true,clearance:10.5pt,front)
      if has-notes {place(bottom,scope:"parent",float:true,clearance:6pt,notes)}
    }
  }
  set heading(numbering:"1.1.1",supplement:[节])
  show heading:set block(sticky:true,above:5pt,below:5pt)
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(0.35em))
  show figure.caption:set text(font:zh-fangsong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption:set align(left)
  show figure.caption:it => block(width:100%,align(left,it))
  show figure:set block(above:7.5pt,below:7.5pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(font:zh-serif,size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:1.5pt,justify:false)
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  slot("body")
  if signed and has(slot("acknowledgements")) {
    heading(numbering:none)[致谢]
    slot("acknowledgements")
  }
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
  if has(slot("appendix")) { render-appendix(slot("appendix")) }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    heading(numbering:none)[#text(font:latin-serif,size:9pt)[REFERENCES]]
    render-bib(slot("bibliography"),size:8pt,leading:3pt,hanging-indent:2em)
  }
  if signed and has(p("received")) {
    row([收稿日期：#p("received")],size:8pt,where:right)
  }
}
