#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（续）];v(4pt)})},repeat-caption:true)
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let signed=not meta.is_blind
  let authors=if signed{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:29mm,bottom:27mm,left:29mm,right:29mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.7pt,spacing:5.7pt,justify:true)
  set footnote.entry(separator:line(length:42mm,stroke:.5pt),clearance:7pt,gap:3pt)
  show footnote.entry:set text(font:zh-kai,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let row(body,face:zh-serif,size:10.5pt,pos:left,weight:"regular",above:5pt,below:5pt,sticky:false,indent:0pt)=if has(body){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:5.7pt,spacing:5.7pt,justify:pos==left)
      align(pos,body)
    })
  }
  if signed and (authors.len()>0 or has(m("funding")) or has(m("author_bio")) or has(m("contact")) or has(m("contributions")) or has(m("aigc_statement")) or has(s("acknowledgements"))){
    row(meta.title,face:zh-serif,size:24pt,weight:"bold",pos:center,above:12pt,below:12pt,sticky:true)
    if has(m("subtitle")){
      row([——#m("subtitle")],size:16pt,pos:center,sticky:true)
    }
    if authors.len()>0{
      row(authors.map(a=>a.name).join("　"),face:zh-kai,size:14pt,pos:center,below:14pt,sticky:true)
    }
    let notes=()
    if has(m("funding")){notes.push([#text(font:zh-serif)[［基金项目］]#m("funding")])}
    if has(m("author_bio")){notes.push([#text(font:zh-serif)[［作者简介］]#m("author_bio")])}
    if authors.len()>0{
      let info=()
      for a in authors{
        let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has)
        let details=(units.join("；"),a.at("email",default:"")).filter(has)
        if details.len()>0{info.push([#a.name：#details.join("；")])}
      }
      if info.len()>0{notes.push([#text(font:zh-serif)[［作者单位及邮箱］]#info.join("；")])}
    }
    if has(m("contact")){notes.push([［联系方式］#m("contact")])}
    if has(m("contributions")){notes.push([［作者贡献］#m("contributions")])}
    if has(m("aigc_statement")){notes.push([［AIGC使用说明］#m("aigc_statement")])}
    if has(s("acknowledgements")){notes.push([［致谢］#s("acknowledgements")])}
    for note in notes {row(note,face:zh-kai,size:10.5pt)}
    let names=authors.map(a=>a.at("name_en",default:"")).filter(has)
    if names.len()>0{row(names.join(", "),face:latin-serif,pos:center)}
    pagebreak(weak:true)
  }
  row(meta.title,face:zh-serif,size:24pt,weight:"bold",pos:center,above:12pt,below:12pt,sticky:true)
  if has(m("subtitle")){
    row([——#m("subtitle")],size:16pt,pos:center,sticky:true)
  }
  if has(s("abstract")){
    row([#text(font:zh-strong,weight:"bold")[［摘　要］]#s("abstract")],face:zh-kai,size:9pt,indent:18pt,above:12pt,below:0pt)
  }
  if meta.keywords_list.len()>0{
    row([#text(font:zh-strong,weight:"bold")[［关键词］]#meta.keywords_list.join("；")],face:zh-kai,size:9pt,indent:18pt,above:0pt,below:16pt)
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.first())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("(1)",n.last())}
  })
  show heading:set text(font:zh-strong,size:10.5pt)
  show heading.where(level:1):set text(font:zh-kai,size:15pt,weight:"regular")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set pad(left:18pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:8pt,below:8pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:zh-strong,size:9pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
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
  if has(s("notes")){s("notes")}
  if has(s("bib_manual")){footnote(s("bib_manual"))}
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    row(m("title_en"),face:latin-serif,size:14pt,weight:"bold",pos:center,sticky:true)
    if has(s("abstract-en")){row([#text(weight:"bold")[Abstract: ]#s("abstract-en")],face:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#text(weight:"bold")[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif)}
  }
}
