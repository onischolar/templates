#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let circ(n)=if n<=50 {numbering("①",n)}else{
    box(baseline:20%,circle(radius:.54em,stroke:.4pt,inset:0pt,text(size:.7em,top-edge:"cap-height",bottom-edge:"baseline",str(n))))
  }
  let note-dest(n)=label("modern-literary-history-note-"+str(n))
  let original-bib-targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:l=>if l.dest in original-bib-targets {l.body}else{l}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  // Literary-historical citations and explanatory notes use one continuous sequence.
  set footnote(numbering:circ)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(note-dest(n),circ(n)))
  }
  let row(body,size:12pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:7pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,body)
  })
  row(meta.title,size:20pt,weight:"bold",where:center,sticky:true)
  if has(m("subtitle")) {row([——#m("subtitle")],size:15pt,where:center,sticky:true)}
  if authors.len()>0 {row(authors.map(a=>a.name).join("　"),size:14pt,font:zh-kai,where:center,sticky:true)}
  if has(s("abstract")) {row([#strong[摘要：]#s("abstract")],size:11pt)}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")],size:11pt)}
  if has(s("abstract-en")) {row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:11pt)}
  if meta.keywords_en_list.len()>0 {row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  let hnum(..args)={
    let n=args.pos()
    if n.len()==1 {numbering("一",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  }
  set heading(numbering:hnum,supplement:[节])
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:set block(above:7pt,below:7pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:14pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  show quote.where(block:true):q=>block(width:100%,inset:(left:2em,right:2em),{
    set text(font:zh-kai,size:11pt)
    set par(first-line-indent:0pt)
    q.body
  })
  s("body")
  if has(s("appendix")) {
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if named and has(s("acknowledgements")) {row(s("acknowledgements"))}
  context {
    let notes=query(footnote)
    let manual=s("bib_manual")
    if notes.len()>0 or has(manual) {
      row([注释：],font:zh-strong,weight:"bold",above:7pt,sticky:true)
      for f in notes {
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,above:3pt,below:3pt,{
          set text(size:10.5pt)
          set par(first-line-indent:0pt,hanging-indent:1em,leading:5pt,spacing:5pt)
          [#circ(n)#note-dest(n) #f.body]
        })
      }
      if has(manual) {
        set text(size:10.5pt)
        set par(first-line-indent:0pt,hanging-indent:1em,leading:5pt,spacing:5pt)
        manual
      }
    }
  }
  if named {
    for a in authors {
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      if units.len()>0 {row([#a.name　#units.join("；")],size:10.5pt,where:right)}
    }
    if has(m("author_bio")) {row([作者简介：#m("author_bio")],size:10.5pt)}
    if has(m("funding")) {row([基金项目：#m("funding")],size:10.5pt)}
    if has(m("postal_contact")) {row([通信信息：#m("postal_contact")],size:10.5pt)}
  }
}
