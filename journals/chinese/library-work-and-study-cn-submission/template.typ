#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(page,last)=>if page==0{none}else{
    block(width:100%,align(center,[表 #counter(figure.where(kind:table)).display() （续）]))
  })
  let present(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let sect(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let units=authors.map(a=>a.at("affiliation_list",default:())).flatten().map(u=>u.name).filter(present).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:90pt,right:90pt,top:72pt,bottom:72pt),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(body,face:zh-serif,fs:10.5pt,weight:"regular",sticky:false)=block(width:100%,above:0pt,below:5.25pt,sticky:sticky,{
    set text(font:face,size:fs,weight:weight)
    set par(first-line-indent:0pt,leading:fs*.5,spacing:fs*.5,justify:false)
    align(left,body)
  })
  let funded=not meta.is_blind and present(val("funding"))
  row([#meta.title#if funded{super("*")}],face:zh-strong,fs:12pt,weight:"bold",sticky:true)
  if authors.len()>0{
    row(authors.map(a=>a.name).join("　"),fs:12pt,weight:"bold")
  }
  if funded{
    place(bottom,float:true,clearance:6pt,block(width:100%,{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
      line(length:100%,stroke:.5pt)
      [#text("*")#val("funding")]
    }))
  }
  if present(sect("abstract")){row([#strong[摘　要：]#sect("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if present(val("clc")){row([#strong[分类号：]#val("clc")])}

  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading:set block(above:5.25pt,below:5.25pt,sticky:true)
  show heading:set align(left)
  set footnote(numbering:"1")
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure(gap:4pt)
  set table(stroke:(x,y)=>(top:.5pt,bottom:.5pt,left:.5pt,right:.5pt),inset:(x:3pt,y:3pt),align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)

  if present(sect("body")){sect("body")}
  if present(sect("appendix")){
    let app-label = [附录]
    let app = sect("appendix")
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
  if not meta.is_blind and present(sect("acknowledgements")){heading(numbering:none)[致谢];sect("acknowledgements")}
  if present(sect("bibliography")){
    row([参考文献：],weight:"bold",sticky:true)
    set par(justify:false)
    render-bib(sect("bibliography"),size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)
  }
  if present(val("title_en")){
    row(val("title_en"),face:latin-serif,weight:"bold",sticky:true)
    if authors.len()>0{
      row(authors.map(a=>{
        let n=a.at("name_en",default:"")
        if present(n){n}else{a.name}
      }).join(", "),face:latin-serif)
    }
  }
  if present(sect("abstract-en")){row([#strong[Abstract: ]#sect("abstract-en")],face:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif)}
  if present(val("clc")) and (present(val("title_en")) or present(sect("abstract-en"))){row([#strong[Class Number: ]#val("clc")],face:latin-serif)}
  if not meta.is_blind{
    if present(val("author_bio")) or units.len()>0{
      row([#strong[作者简介：]])
      if present(val("author_bio")){row(val("author_bio"))}
      if units.len()>0{row(units.join("；"))}
    }
    if present(val("corresponding_info")){row([#strong[通信作者：]#val("corresponding_info")])}
    if present(val("contact_address")){row([#strong[联络方式：]#val("contact_address")])}
  }
}
