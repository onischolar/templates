#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:)) = {
  let render-appendix(doc) = context {
    let saved-headings = counter(heading).get()
    let saved-images = counter(figure.where(kind: image)).get().first()
    let saved-tables = counter(figure.where(kind: table)).get().first()
    let saved-equations = counter(math.equation).get().first()
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
    counter(figure.where(kind: image)).update(saved-images)
    counter(figure.where(kind: table)).update(saved-tables)
    counter(math.equation).update(saved-equations)
    counter(heading).update(saved-headings)
  }
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（续）];v(4pt)})},repeat-caption:true)
  set footnote(numbering: page-footnotes("①"))
  show: oni-caption-en-above
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(c)=c not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:28.8mm,y:33mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.7pt,spacing:6.7pt,justify:true)
  set footnote.entry(separator:line(length:45mm,stroke:.5pt),clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-fangsong,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:it=>{show super:x=>x.body;it}
  let row(c,face:zh-serif,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false,indent:0pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:6.7pt,spacing:6.7pt,justify:pos==left)
      align(pos,c)
    })
  }

  row([#meta.title#if named and has(m("funding")){super("*")}],face:zh-serif,size:18pt,weight:"bold",pos:center,above:15pt,below:12pt,sticky:true)
  if has(m("subtitle")){block(inset:(left:2em),row([——#m("subtitle")],size:15pt,pos:center,sticky:true))}
  if authors.len()>0{row(authors.map(a=>[ #a.name#if has(m("corresponding")) and a.name==m("corresponding"){[（通信作者）]} ]).join("　"),face:zh-serif,size:12pt,pos:center,above:10pt,below:18pt)}
  if has(m("title_en")){row(m("title_en"),face:latin-serif,size:14pt,pos:left,below:12pt,sticky:true)}
  block(inset:(left:20pt,right:5pt),{
    if has(s("abstract")){row([#strong[内容提要：]#s("abstract")],face:zh-kai,size:11pt,above:10pt)}
    if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("　")],face:zh-kai,size:11pt,below:14pt)}
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],face:latin-serif,size:11pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif,size:11pt)}
  })
  if named and (authors.len()>0 or has(m("author_bio"))){
    let infos=authors.map(a=>[#a.name#if a.at("affiliation_list",default:()).len()>0{[，#a.affiliation_list.map(u=>u.name).filter(has).join("、")]}]).join("；")
    row([#strong[作者简介：]#infos#if has(m("author_bio")){[；#m("author_bio")]}],face:zh-kai,size:10.5pt)
  }
  if named and has(m("funding")){
    let fund=row([#text("*") 基金项目：#m("funding")],face:zh-kai,size:10pt)
    context{
      if measure(fund,width:160mm).height < 110pt{
        place(bottom,float:true,clearance:8pt,block(width:100%,{line(length:45mm,stroke:.5pt);fund}))
      }else{
        fund
      }
    }
  }
    set heading(numbering:(..v)=>{
      let n=v.pos()
      let patterns=("一、","（一）","1.","（1）","a)")
      numbering(patterns.at(calc.min(n.len()-1,4)),n.last())
    })
    show heading:set text(font:zh-strong,size:12pt,weight:"bold")
    show heading.where(level:1):set text(size:13pt)
    show heading.where(level:1):set align(left)
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading.where(level:2):set block(inset:(left:2em))
    show heading.where(level:3):set block(inset:(left:2em))
    show heading.where(level:4):set block(inset:(left:2em))
    show heading:set block(width:100%,above:10pt,below:10pt,sticky:true)
    set figure(numbering:"1",gap:4pt)
    show figure:set block(above:6pt,below:6pt)
    show figure.where(kind:image):set figure(supplement:[图])
    show figure.where(kind:table):set figure(supplement:[表])
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:h(.5em))
    show figure.caption:c=>block(width:100%,sticky:c.position==top,{
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      align(center,c)
      if c.position==top{v(4pt)}
    })
    set table(align:(x,y)=>if y==0{center+top}else{left+top})
    show table.cell:set text(size:10pt)
    show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    set math.equation(numbering:"(1)",supplement:[式])
    s("body")
    if has(s("appendix")){render-appendix(s("appendix"))}
    if has(s("figures")){s("figures")}
    if has(s("tables")){s("tables")}
    if has(s("notes")){s("notes")}
    if has(s("bib_manual")){footnote(s("bib_manual"))}
    if named {
      for a in authors{if has(a.at("email",default:"")){row([#a.name：#a.email],size:10pt)}}
      if has(m("contact")){row([联系方式：#m("contact")],size:10pt)}
      if has(s("acknowledgements")){row(s("acknowledgements"),face:zh-kai)}
    }
}
