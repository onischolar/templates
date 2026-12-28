#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（续）];v(4pt)})},repeat-caption:true)
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let p=(left:18mm,right:17mm,top:23mm,bottom:23mm)
  set page(paper:"a4",margin:p,numbering:"1",number-align:bottom+right,columns:2)
  set columns(gutter:18pt)
  set text(font:zh-serif,size:9pt,lang:"zh",top-edge:9pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  let row(c,font:zh-serif,size:9pt,weight:"regular",pos:left,above:4pt,below:4pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
      align(pos,c)
    })
  }
  let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has)).flatten().dedup()
  let ens=authors.map(a=>a.at("affiliation_list",default:()).filter(u=>has(u.name))).flatten()
  let unit-number(a)=a.at("affiliation_list",default:()).map(u=>units.position(v=>v==u.name)).filter(x=>x!=none).map(x=>str(x+1)).dedup().join(",")
  let author-line(en:false)=authors.map(a=>{
    let name=if en{a.at("name_en",default:"")}else{a.name}
    if has(name){
      name
      let nums=unit-number(a)
      if has(nums){super(nums)}
      if has(m("corresponding")) and a.name==m("corresponding"){super(if en{[［Corresponding Author］]}else{[［通讯作者］]})}
    }
  }).filter(has).join(if en{h(1em)}else{h(1em)})
  let front={
    row([#meta.title#if authors.len()>0 and has(m("funding")){super("*")}],size:22pt,weight:"bold",below:12pt,sticky:true)
    if authors.len()>0{
      row(author-line(),size:12pt,weight:"bold",below:8pt,sticky:true)
      if units.len()>0{
        for (i,u) in units.enumerate(){row([#(i+1)．#u],size:10pt,above:1pt,below:2pt)}
      }
    }
    if has(s("abstract")){row([#strong[摘要：]#s("abstract")],font:zh-fangsong,size:10pt)}
    if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],font:zh-fangsong,size:10pt)}
    if has(m("clc")) or has(m("document_code")){
      row([#if has(m("clc")){[【中图分类号】#m("clc")]} #h(1em)#if has(m("document_code")){[【文献标识码】#m("document_code")]}],size:9pt,weight:"bold")
    }
  }
  let body-present=has(s("body")) or has(s("appendix")) or has(s("figures")) or has(s("tables")) or has(s("bibliography"))
  if body-present{
    context{
      if measure(front,width:175mm).height < 400pt{
        place(top,scope:"parent",float:true,clearance:12pt,front)
      }else{
        set page(columns:1)
        front
        pagebreak(weak:true)
      }
    }
  }else{
    set page(columns:1)
    front
  }
  set heading(numbering:(..v)=>{
    let n=v.pos()
    numbering(("一","1","（1）","①","a)").at(calc.min(n.len()-1,4)),n.last())
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-serif,size:9pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set block(inset:(left:2em))
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(inset:(left:2em))
  show heading:set block(width:100%,above:7pt,below:7pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:zh-kai,size:10pt,weight:"bold")
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top},stroke:.5pt,fill:(x,y)=>if y==0{luma(92%)}else{none})
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if has(s("appendix")){ context {
    let saved-headings = counter(heading).get()
    let saved-images = counter(figure.where(kind: image)).get().first()
    let saved-tables = counter(figure.where(kind: table)).get().first()
    let saved-equations = counter(math.equation).get().first()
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
    counter(figure.where(kind: image)).update(saved-images)
    counter(figure.where(kind: table)).update(saved-tables)
    counter(math.equation).update(saved-equations)
    counter(heading).update(saved-headings)
  } }
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if not meta.is_blind and has(s("acknowledgements")){s("acknowledgements")}
  if has(s("bibliography")){
    heading(numbering:none)[参考文献]
    set text(size:9pt)
    s("bibliography")
  }
  let endmatter={
    if has(m("title_en")){row(m("title_en"),font:latin-serif,size:12pt,weight:"bold",pos:center,sticky:true)}
    if authors.len()>0 and has(m("title_en")){
      row(author-line(en:true),font:latin-serif,size:11pt,weight:"bold",pos:center,sticky:true)
      for (i,u) in units.enumerate(){
        let en=ens.find(v=>v.name==u).at("name_en",default:"")
        if has(en){row([#(i+1). #en],font:latin-serif,size:10pt,pos:center,above:1pt,below:2pt)}
      }
    }
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:10pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt)}
    if not meta.is_blind and (has(m("funding")) or has(m("author_bio")) or has(m("contact"))){
      line(length:30mm,stroke:.5pt)
      if has(m("funding")){row([#text("*")基金项目：#m("funding")],font:zh-kai,size:9pt)}
      if has(m("author_bio")){row([作者简介：#m("author_bio")],font:zh-kai,size:9pt)}
      if has(m("contact")){row([通讯信息：#m("contact")],font:zh-kai,size:9pt)}
      for a in authors{if has(a.at("email",default:"")){row([#a.name：#a.email],size:9pt)}}
    }
  }
  if has(endmatter){
    set page(columns:1)
    endmatter
  }
}
