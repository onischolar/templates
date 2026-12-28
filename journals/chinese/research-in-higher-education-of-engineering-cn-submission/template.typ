#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let row(c,size:8.25pt,pitch:14.2pt,font:zh-fangsong,weight:"regular",
    where:left,above:0pt,below:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      let ld=calc.max(2pt,pitch - size)
      set par(first-line-indent:0pt,leading:ld,spacing:ld,justify:where==left)
      align(where,c)
    })
  }
  let first=if g("first_page").match(regex("^[0-9]+$"))!=none{int(g("first_page"))}else{1}
  let short=if has(g("short_title")){g("short_title")}else{meta.title}
  let bios=au.map(a=>{
    let u=a.affiliation_list.map(x=>x.name).filter(has).dedup()
    let v=(u.join("、"),a.at("biography",default:"")).filter(has)
    if v.len()>0{[#a.name，#v.join("，")]}
  }).filter(has)
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(width:210mm,height:285mm,margin:(x:56.7pt,top:65pt,bottom:46pt),columns:2,
    header-ascent:28pt,footer-descent:10pt,
    header:context{
      set text(font:zh-strong,size:9.7pt)
      let n=first + counter(page).get().first() - 1
      if counter(page).get().first()!=1{
        if calc.even(n){align(right,[高等工程教育研究　#if has(g("year")){[#g("year") 年]}#if has(g("issue")){[第 #g("issue") 期]}])}
        else{align(left,short)}
      }
      v(3pt)
      line(length:100%,stroke:.4pt)
    },
    footer:context{
      set text(font:latin-serif,size:9.7pt)
      align(center,[— #(first + counter(page).get().first() - 1) —])
    })
  set columns(gutter:22pt)
  set text(font:zh-serif,size:9pt,lang:"zh",top-edge:9pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:20pt,all:true),leading:5.3pt,spacing:5.3pt,justify:true)
  let front={
    row(meta.title,size:20pt,pitch:28pt,font:zh-strong,where:center,above:19pt,
      below:if has(g("subtitle")){9pt}else{33pt},sticky:true)
    if has(g("subtitle")){
      row([——#g("subtitle")],size:13pt,pitch:19pt,font:zh-kai,where:center,below:33pt,sticky:true)
    }
    row(au.map(a=>a.name).join("　"),size:11.3pt,pitch:17pt,where:center,
      below:13pt,sticky:true)
    if has(s("abstract")){row([#text(font:zh-strong)[【摘　要】]#s("abstract")])}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[【关键词】]#meta.keywords_list.join("　")])}
    if has(g("clc")){row([中图分类号：#g("clc")])}
  }
  let notes={
    if has(g("received")){row([#text(font:zh-strong)[收稿日期：]#g("received")],size:7.3pt,pitch:13.2pt,font:zh-kai)}
    if named and has(g("funding")){row([#text(font:zh-strong)[基金项目：]#g("funding")],size:7.3pt,pitch:13.2pt,font:zh-kai)}
    if named and (has(g("bio")) or bios.len()>0){
      row([#text(font:zh-strong)[作者简介：]#if has(g("bio")){g("bio")}else{bios.join("；")}],
        size:7.3pt,pitch:13.2pt,font:zh-kai)
    }
  }
  context{
    if measure(front,width:481pt).height + measure(notes,width:481pt).height < 610pt{
      place(top,scope:"parent",float:true,clearance:14.3pt,front)
      if has(notes){
        place(bottom,scope:"parent",float:true,clearance:14.3pt,notes)
      }
    }else{
      set page(columns:1)
      front
      notes
      pagebreak(weak:true)
    }
  }
  set heading(numbering:(..ns)=>{
    let v=ns.pos()
    if v.len()==1{numbering("一、",v.last())}
    else if v.len()==2{numbering("（一）",v.last())}
    else if v.len()==3{numbering("1.",v.last())}
    else{numbering("（1）",v.last())}
  })
  show heading:set text(font:zh-strong,size:9pt)
  show heading.where(level:2):set text(font:zh-serif,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:5.3pt,spacing:5.3pt,justify:false)
  show heading:set block(sticky:true,above:5.3pt,below:5.3pt)
  show heading:h=>block(sticky:true,width:100%,inset:(left:20pt),h)
  set footnote(numbering:"1")
  set footnote.entry(clearance:12pt,gap:4pt)
  show footnote.entry:set text(font:zh-kai,size:7.3pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.9pt,spacing:5.9pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:14.3pt,below:14.3pt)
  set figure(gap:5pt)
  show figure.caption:set text(font:zh-strong,size:7.3pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.9pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,stroke:.4pt,inset:(x:2.5pt,y:2.5pt))
  show table.cell:set text(font:zh-serif,size:7.3pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)")
  s("body")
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
  if has(s("appendix")){ render-appendix(s("appendix")) }
  if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],size:9pt)}
  if has(s("notes")){
    row([注　释],font:zh-strong,where:center,above:14.3pt,sticky:true)
    row(s("notes"),size:7.3pt,font:zh-kai,pitch:13.2pt)
  }
  if has(s("bibliography")){
    row([参 考 文 献],font:zh-strong,where:center,above:14.3pt,sticky:true)
    {set text(font:zh-kai);render-bib(s("bibliography"),size:7.3pt,leading:5.9pt)}
  }
  let en={
    row(g("title_en"),font:latin-serif,size:11.2pt,pitch:17pt,weight:"bold",where:center,below:10pt,sticky:true)
    row(au.map(a=>a.at("name_en",default:"")).filter(has).join(", "),font:latin-serif,size:9.7pt,pitch:15.7pt,where:center,below:8pt,sticky:true)
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:9.7pt,pitch:15.7pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],
      font:latin-serif,size:9.7pt,pitch:15.7pt)}
    if has(g("editor")){row([（责任编辑 #g("editor")）],font:zh-serif,size:7.3pt,where:right)}
  }
  if has(en){
    context{
      if measure(en,width:481pt).height < 580pt{
        place(bottom,scope:"parent",float:true,clearance:14.3pt,en)
      }else{
        set page(columns:1)
        pagebreak(weak:true)
        en
      }
    }
  }
}
