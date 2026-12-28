#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  show: oni-caption-en-above
  show: oni-academic-defaults.with(continued: (i,last) => if i == 0 { none } else { block({ [（续）]; v(4pt) }) },repeat-caption: true)
  let has(x) = x not in (none,"",[])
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
  let note-target(n) = label("mzl-endnote-"+str(n))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:22mm,top:25mm,bottom:22mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  set footnote(numbering:mark)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry: _ => []
  show footnote: f => context {
    let n=counter(footnote).at(f.location()).first()
    if n <= 50 { super(link(note-target(n),mark(n))) } else { link(note-target(n),mark(n,small:true)) }
  }
  let front(c,face:zh-serif,size:10.5pt,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:pos==left)
      align(pos,c)
    })
  }
  let units=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let names=units.map(u=>u.name).filter(has).dedup()
  let en-units=units.map(u=>u.at("name_en",default:"")).filter(has).dedup()
  let en-names=authors.map(a=>{
    let n=a.at("name_en",default:"")
    if has(n){n}else if a.name.match(regex("^\\p{Latin}[\\p{Latin} .’-]+$"))!=none{a.name}
  }).filter(has)
  if has(m("section")){front([［#m("section")］],face:zh-strong,size:10.5pt,below:8pt)}
  front(meta.title,size:21pt,weight:"bold",pos:center,above:20pt,below:18pt,sticky:true)
  if has(m("subtitle")){front([——#m("subtitle")],size:14pt,pos:center,sticky:true)}
  if authors.len()>0{front(authors.map(a=>a.name).join("　"),face:zh-kai,size:14pt,pos:center,above:8pt,below:4pt,sticky:true)}
  if names.len()>0{front([（#names.join("；")）],face:zh-fangsong,size:9pt,pos:center,below:18pt)}
  if has(s("abstract")){front([#text(font:zh-strong,weight:"bold")[摘　要：]#s("abstract")],face:zh-kai,size:9pt)}
  if meta.keywords_list.len()>0{front([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],face:zh-kai,size:9pt)}
  if has(m("clc")) or has(m("document_code")){front([#if has(m("clc")){[中图分类号：#m("clc")]} #h(1em) #if has(m("document_code")){[文献标志码：#m("document_code")]}],size:9pt)}
  let notices=if authors.len()>0{(
    if has(m("funding")){[基金项目：#m("funding")]},
    if has(m("author_bio")){[作者简介：#m("author_bio")]},
    if has(m("contact")){[通信信息：#m("contact")]},
    ..authors.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
  ).filter(has)}else{()}
  let note-block=block(width:100%,{
    line(length:35%,stroke:.4pt)
    for n in notices{front(n,face:zh-kai,size:9pt,above:2pt,below:2pt)}
  })
  if notices.len()>0{context{if measure(note-block,width:166mm).height < 100pt{place(bottom, float:true,clearance:8pt,note-block)}}}
  set heading(numbering:(..v)=>{
    let ns=v.pos()
    let patterns=("一、", "（一）", "1.", "（1）")
    numbering(patterns.at(calc.min(ns.len()-1,3)),ns.last())
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"regular")
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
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
  if has(s("appendix")){
    let app-label = [附录]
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
  }
  if authors.len()>0 and has(s("acknowledgements")){s("acknowledgements")}
  context {
    let notes=query(footnote)
    if notes.len()>0 or has(s("notes")){
      front([注释：],face:zh-strong,size:9pt,weight:"bold",above:10pt,sticky:true)
      set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:6pt,spacing:6pt,justify:false)
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        [#mark(n)#note-target(n) #f.body]
        parbreak()
      }
      if has(s("notes")){s("notes")}
    }
  }
  let refs=if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
  if has(refs){
    front([参考文献：],face:zh-strong,size:9pt,weight:"bold",above:8pt,sticky:true)
    set par(first-line-indent:0pt,justify:false)
    render-bib(refs,size:9pt,leading:6pt,entry-spacing:6pt)
  }
  if notices.len()>0{context{if measure(note-block,width:166mm).height>=100pt{note-block}}}
  let has-english-content = (has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0
    or meta.authors.any(a => has(a.at("name_en", default: "")) or a.affiliation_list.any(u => has(u.at("name_en", default: "")))))
  if has-english-content {
    if has(m("title_en")){front(m("title_en"),face:latin-serif,size:14pt,weight:"bold",pos:center,above:18pt,below:4pt,sticky:true)}
    if en-names.len()>0{front(en-names.join("　"),face:latin-serif,size:12pt,pos:center,sticky:true)}
    if en-units.len()>0{front([(#en-units.join("; "))],face:latin-serif,size:9pt,pos:center)}
    if has(s("abstract-en")){front([#strong[Abstract:] #s("abstract-en")],face:latin-serif,size:9pt)}
    if meta.keywords_en_list.len()>0{front([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif,size:9pt)}
  }
}
