#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    if p.kind == table {p.caption}
    p.body
    if p.kind != table {p.caption}
    if p.note != none {p.note}
    p.footnotes
  })
  let p(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let units=aff.map(a=>a.name).filter(has).dedup()
  let en-unit(u)={
    let f=aff.find(a=>a.name==u and has(a.at("name_en",default:none)))
    if f!=none {f.name_en}else{""}
  }
  let name(a,english:false)={
    let s=if english {a.at("name_en",default:"")}else{a.name}
    let ns=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#s#if ns.len()>0 {super(ns.join(","))}]
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:90pt,right:90pt),numbering:"1",number-align:center,
    header:{align(center,text(font:zh-serif,size:10.5pt)[中国粮油学报]);line(length:100%,stroke:0.5pt)},header-ascent:10pt,footer-descent:22pt)
  set columns(gutter:21.3pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt,leading:5.1pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:where==left)
    align(where,c)
  })
  let front={
    row(meta.title,size:22pt,font:zh-serif,where:center,above:15.6pt,below:15.6pt,leading:9.2pt)
    if authors.len()>0 {row(authors.map(a=>name(a)).join("，"),size:14pt,where:center,below:5.1pt)}
    for (i,u) in units.enumerate() {row([（#u#super(str(i+1))）],where:center)}
    if has(slot("abstract")) {row([#strong[摘 要：]#slot("abstract")],above:15.6pt)}
    if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
    if has(p("clc")) or has(p("document_code")) or has(p("article_number")) {
      row([#if has(p("clc")) {[#strong[中图分类号：]#p("clc")#h(1em)]}
        #if has(p("document_code")) {[#strong[文献标识码：]#p("document_code")#h(1em)]}
        #if has(p("article_number")) {[#strong[文章编号：]#p("article_number")]}])
    }
    {
      set text(lang:"en",font:latin-serif)
      if has(p("title_en")) {row(p("title_en"),font:latin-serif,weight:"bold",where:center,above:15.6pt,below:5.1pt)}
      let ens=authors.filter(a=>has(a.at("name_en",default:none)))
      if ens.len()>0 {row(ens.map(a=>name(a,english:true)).join(", "),font:latin-serif,where:center)}
      for (i,u) in units.enumerate() {
        if has(en-unit(u)) {row([(#en-unit(u)#super(str(i+1)))],font:latin-serif,where:center)}
      }
      if has(slot("abstract-en")) {row([#strong[Abstract:] #slot("abstract-en")],font:latin-serif,above:15.6pt)}
      if meta.keywords_en_list.len()>0 {row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
    }
  }
  front
  let fields=(("funding","基金项目"),("received","收稿日期"),("author_bio","第一作者"),("correspondence","通信作者"))
  if signed and fields.any(((k,t))=>has(p(k))) {
    let info={
      line(length:30%,stroke:0.5pt)
      for (k,t) in fields {if has(p(k)) {row([#t：#p(k)],size:9pt,leading:4.5pt)}}
    }
    context {
      if measure(info,width:415pt).height < 620pt {place(bottom,float:true,clearance:8pt,info)}else{info}
    }
  }
  let body-and-end = {
    set heading(numbering:"1.1.1",supplement:[节])
    show heading.where(level:1):set block(sticky:true,above:5.1pt,below:5.1pt)
    show heading.where(level:2):set block(sticky:true,above:5.1pt,below:5.1pt)
    show heading.where(level:1):set par(first-line-indent:0pt,justify:false)
    show heading.where(level:2):set par(first-line-indent:0pt,justify:false)
    show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
    show heading.where(level:1):set text(size:14pt)
    show heading.where(level:3):item=>context [#if item.numbering!=none {numbering(item.numbering,..counter(heading).get());h(0.5em)}#item.body#h(1em)]
    set math.equation(numbering:"(1)",supplement:[式])
    show figure.where(kind:image):set figure(supplement:[图])
    show figure.where(kind:table):set figure(supplement:[表])
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:h(2em))
    show figure.caption:set text(font:zh-serif,size:10.5pt)
    show figure.caption:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
    show figure.caption:set align(center)
    show figure:set block(above:5.1pt,below:5.1pt)
    set table(align:left+top)
    show table:set text(font:zh-serif,size:7.5pt)
    show table:set par(first-line-indent:0pt,leading:3.75pt,justify:false)
    show footnote.entry:set text(font:zh-serif,size:9pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    {
      show heading.where(level:1,numbering:"1.1.1"):h=>if h.body in ([引言],[Introduction],[绪论],[前言]) {
        counter(heading).update(0)
      }else{h}
      oni-run-in-headings(slot("body"),levels:(3,))
    }
    if signed and has(slot("acknowledgements")) {heading(numbering:none)[致谢];slot("acknowledgements")}
    if has(slot("appendix")) {
    let appendix-content = slot("appendix")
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
    if has(slot("bibliography")) or has(slot("bib_manual")) {
      row([参考文献],size:14pt,font:zh-strong,weight:"bold",where:center,above:15.6pt,below:8pt)
      render-bib(slot("bibliography"),size:10.5pt,leading:5.1pt,hanging-indent:2em)
    }
  }
  if has(slot("abstract")) or has(slot("abstract-en")) or authors.len()>0 or has(p("title_en")) {
    set page(columns:2)
    body-and-end
  }else{body-and-end}
}
