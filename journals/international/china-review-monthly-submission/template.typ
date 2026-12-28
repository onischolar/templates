#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued: (i,last) => if i == 0 { none } else { block({ [（續）]; v(4pt) }) },repeat-caption: true)
  show: oni-caption-en-above
  let has(x) = x not in (none,"",[],[ ])
  let m(k) = meta.at(k,default: "")
  let s(k) = slots.at(k,default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let mark(n, small: false) = if n <= 50 { numbering("①",n) } else {
    let side = if small { 6.5pt } else { 10.5pt }
    let digits = if small { 4pt } else { 6.5pt }
    let shift = if small { -4.5pt } else { 1.5pt }
    box(width:side,height:side,baseline:shift,{
      circle(radius:side/2,stroke:.35pt,inset:0pt,
        align(center+horizon,text(size:digits,top-edge:"cap-height",bottom-edge:"baseline",str(n))))
    })
  }
  let note-target(n) = label("crtt-endnote-"+str(n))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:26mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",region:"TW",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set footnote(numbering:mark)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry: _ => []
  show footnote: f => context {
    let n=counter(footnote).at(f.location()).first()
    if n <= 50 { super(link(note-target(n),mark(n))) } else { link(note-target(n),mark(n,small:true)) }
  }
  let front(c,face:zh-serif,size:12pt,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,c)
    })
  }
  front(meta.title,size:20pt,weight:"bold",pos:center,above:12pt,below:8pt,sticky:true)
  if has(m("subtitle")) { front([——#m("subtitle")],size:14pt,weight:"bold",pos:right,sticky:true) }
  if authors.len()>0 {
    let lines=authors.map(a=>{
      let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has)
      [#a.name#if units.len()>0{[（#units.join("；")）]}#if has(m("corresponding")) and a.name==m("corresponding"){[、通訊作者]}]
    })
    front(lines.join([；]),face:zh-serif,size:12pt,pos:center,below:12pt,sticky:true)
  }
  if has(s("abstract")) { front([#text(font:zh-strong,weight:"bold")[〖摘要〗]#s("abstract")],face:zh-kai,size:11pt) }
  if meta.keywords_list.len()>0 { front([#text(font:zh-strong,weight:"bold")[關鍵詞：]#meta.keywords_list.join("；")],face:zh-kai,size:11pt,below:10pt) }
  set heading(numbering:(..v)=>{
    let ns=v.pos()
    let patterns=("一、", "（一）", "1.", "（1）")
    numbering(patterns.at(calc.min(ns.len()-1,3)),ns.last())
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:13pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:7pt,below:7pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:image):set figure(supplement:[圖])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption: c=>block(width:100%,sticky:c.position==top,{
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top {v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if has(s("appendix")){ context {
    let saved-headings = counter(heading).get()
    let saved-images = counter(figure.where(kind: image)).get().first()
    let saved-tables = counter(figure.where(kind: table)).get().first()
    let saved-equations = counter(math.equation).get().first()
    let app-label = [附錄]
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
    counter(figure.where(kind: image)).update(saved-images)
    counter(figure.where(kind: table)).update(saved-tables)
    counter(math.equation).update(saved-equations)
    counter(heading).update(saved-headings)
  } }
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if authors.len()>0 and has(s("acknowledgements")){s("acknowledgements")}
  if authors.len()>0 and has(m("funding")){front([基金項目：#m("funding")],size:10.5pt)}

  context {
    let notes=query(footnote)
    let manual=s("bib_manual")
    let bibliography=s("bibliography")
    let other-style=meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
    let show-bib=has(bibliography) and (has(manual) or other-style)
    if notes.len()>0 or has(s("notes")) or show-bib {
      front([註釋：],face:zh-strong,size:11pt,weight:"bold",above:10pt,sticky:true)
      set text(font:zh-kai,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:5pt,spacing:5pt,justify:false)
      for f in notes {
        let n=counter(footnote).at(f.location()).first()
        [#mark(n)#note-target(n) #f.body]
        parbreak()
      }
      if has(s("notes")){s("notes")}
      if show-bib {parbreak();render-bib(bibliography,leading:5pt,entry-spacing:5pt)}
    }
  }
  if authors.len()>0 {
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()).flatten().dedup()
    if units.len()>0 {front([（作者單位：#units.join("；")）],face:zh-kai,size:10.5pt,above:8pt)}
    if has(m("author_bio")){front([作者簡介：#m("author_bio")],face:zh-kai,size:10.5pt)}
    if has(m("contact")){front([聯絡方式：#m("contact")],face:zh-kai,size:10.5pt)}
    let emails=authors.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if emails.len()>0{front([電子郵箱：#emails.join("；")],face:zh-kai,size:10.5pt)}
  }
  if has(m("title_en")){front(m("title_en"),face:latin-serif,size:14pt,weight:"bold",above:8pt,sticky:true)}
  if has(s("abstract-en")){front([#strong[Abstract:] #s("abstract-en")],face:latin-serif,size:11pt)}
  if meta.keywords_en_list.len()>0{front([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif,size:11pt)}
}
