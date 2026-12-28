#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6.csl")
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let two=meta.at("manuscript_kind",default:"research")=="commentary"
  let face=(..latin-serif,..zh-serif)
  let head=(..latin-serif,..zh-sans)
  let size=if two{10.5pt}else{12pt}
  let gap=if two{6.5pt}else{7pt}
  let gutter=15pt
  let width=if two{38*10.5pt+gutter}else{36*12pt}
  let side=(210mm-width)/2
  set columns(gutter:gutter)
  set document(title:meta.title,author:if meta.is_blind{()}else{meta.authors.map(a=>a.name)})
  set page(paper:"a4",margin:(x:side,y:30mm),header:none,footer:none,numbering:none,columns:if two{2}else{1})
  set text(font:face,size:size,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(leading:gap,spacing:gap,justify:true,first-line-indent:(amount:2em,all:true))
  let title(t,s,f)=align(center,block({
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    text(t,font:f,size:s,weight:"bold")
  }))
  let front(key,name,kw)=if key in slots{
    block(width:100%,above:9pt,below:5pt,{
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
      par([#strong(name) #slots.at(key)])
      if kw.len()>0{par([#strong(if key=="abstract"{[关键词：]}else{[Keywords: ]})#kw.join(if key=="abstract"{"；"}else{"; "})])}
    })
  }
  let frontmatter()={
    title(meta.title,18pt,head)
    if not meta.is_blind and meta.authors.len()>0{
      v(5pt);align(center,text(meta.authors.map(a=>a.name).join("　"),size:11pt))
    }
    front("abstract",[摘要：],meta.keywords_list)
    if "abstract-en" in slots{
      let e=meta.at("title_en",default:"")
      if e!=""{v(6pt);title(e,12pt,latin-serif)}
      set text(font:latin-serif,lang:"en",size:10.5pt)
      front("abstract-en",[Abstract: ],meta.keywords_en_list)
    }
  }
  if two{place(top,scope:"parent",float:true,clearance:7pt,block(width:100%,frontmatter()))}else{frontmatter()}
  let num(..v)={
    let ns=v.pos();let n=ns.last()
    if ns.len()==1{numbering("一",n)+"、"}
    else if ns.len()==2{"（"+numbering("一",n)+"）"}
    else if ns.len()==3{str(n)+"."}
    else{"（"+str(n)+"）"}
  }
  set heading(numbering:num)
  show heading:heading-item=>block(width:100%,above:9pt,below:6pt,sticky:true,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    let n=if heading-item.numbering==none{[]}else{context [#counter(heading).display(heading-item.numbering)#h(.35em)]}
    align(if heading-item.level==1{center}else{left},text([#n#heading-item.body],font:if heading-item.level<=2{head}else{face},size:if heading-item.level==1{size+2pt}else{size},weight:if heading-item.level<=2{"bold"}else{"regular"}))
  })
  let foot=counter(footnote)
  let native=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show footnote.entry:e=>context{
    let loc=e.note.location()
    set text(font:(..latin-serif,..zh-fangsong),size:10.5pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    show link:l=>if not other-style and (l.dest in native) {l.body}else{l}
    block([#link(loc,numbering(e.note.numbering,..counter(footnote).at(e.note.location())))#h(.55em)#e.note.body])
  }
  let flatten(b)={
    if b.func()==footnote{flatten(b.body)}
    else if not other-style and (b.func()==link and b.dest in native) {flatten(b.body)}
    else if b.func()==[].func(){b.children.map(flatten).join()}
    else if b.func()==par{par(flatten(b.body))}
    else{b}
  }
  let notes(b)={
    if b.func()==footnote{footnote(flatten(b.body))}
    else if b.func()==[].func(){b.children.map(notes).join()}
    else if b.func()==par{par(notes(b.body))}
    else{b}
  }
  set figure(gap:5pt)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  let core()={
    show link:l=>if not other-style and (l.dest in native) {l.body}else{l}
    notes(slots.body)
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
    if "appendix" in slots{
      render-appendix(slots.appendix,flow:notes)
    }
  }
  v(7pt)
  core()
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.bibliography
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    block(width:100%,above:5pt,below:5pt,text(style:"italic",
      if meta.at("lang",default:"zh-CN") in ("zh-TW","zh-HK","zh-Hant") { [本刊採用隨文註釋，不列文末參考文獻表。手錄書目仍保留在原稿，請將相關條目移入相應註釋。] }
      else if meta.at("lang_code",default:"zh")=="zh" { [本刊采用随文注释，不列文末参考文献表。手录书目仍保留在原稿，请将相关条目移入相应注释。] }
      else { [This journal uses notes rather than an end-of-text reference list. Your manually entered references remain in the manuscript; move the relevant entries into the corresponding notes before submission.] }
    ))
  }
}
