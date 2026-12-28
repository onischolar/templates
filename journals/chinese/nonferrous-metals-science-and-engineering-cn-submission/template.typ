#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let value(k) = meta.at(k,default:"")
  let s(k) = slots.at(k,default:none)
  let filled(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let aa = if named {meta.authors} else {()}
  let affs = aa.map(a=>a.at("affiliation_list",default:())).flatten()
  let institutes = affs.map(a=>a.name).filter(filled).dedup()
  let correspondents = value("corresponding_author").split(regex("[；;]"))
  let author-name(a,english:false) = {
    let label = if english {a.at("name_en",default:"")} else {a.name}
    let codes = a.at("affiliation_list",default:()).map(x=>x.name).filter(x=>x in institutes).dedup().map(x=>str(institutes.position(y=>y==x)+1))
    let suffix = (if a.name in correspondents {"*"} else {""}) + codes.join(",")
    [#label#if suffix != "" {super(suffix)}]
  }
  let affiliations(english:false) = {
    let lines = ()
    for (i,n) in institutes.enumerate() {
      let a = affs.find(x=>x.name==n and filled(x.at("name_en",default:"")))
      let name = if english {if a!=none {a.name_en} else {none}} else {n}
      if filled(name) {lines.push([#(i+1). #name])}
    }
    lines
  }
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:12.8pt,spacing:12.8pt)
  let line(content,font:zh-serif,size:10.5pt,weight:"regular",where:left,pitch:23.3pt,after:7pt,sticky:false) = {
    block(width:100%,above:0pt,below:after,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
      align(where,content)
    })
  }
  line(meta.title,size:22pt,where:center,pitch:28.6pt,after:20pt,sticky:aa.len()>0)
  if aa.len()>0 {
    line(aa.map(a=>author-name(a)).join("，"),size:14pt,where:center,pitch:21pt,after:4pt,sticky:institutes.len()>0)
  }
  let cn-aff = affiliations()
  if cn-aff.len()>0 {
    line([（#cn-aff.join("；")）],size:7.5pt,where:center,pitch:12pt,after:16pt)
  }
  if named {
    let note = ()
    let dates = ()
    if filled(value("received_date")) {dates.push([收稿日期：#value("received_date")])}
    if filled(value("revised_date")) {dates.push([修回日期：#value("revised_date")])}
    if dates.len()>0 {note.push(dates.join("；"))}
    for (k,tag) in (("funding","基金项目"),("author_bio","作者简介"),("corresponding_info","通信作者")) {
      if filled(value(k)) {note.push([#text(font:zh-strong)[#tag：]#value(k)])}
    }
    show footnote.entry:set text(font:zh-serif,size:7.5pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    if note.len()>0 {footnote(numbering:_=>[],note.join(linebreak()))}
  }
  if filled(s("abstract")) {line([#text(font:zh-strong)[摘　要：]#s("abstract")],font:zh-kai,pitch:21pt)}
  if meta.keywords_list.len()>0 {line([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-kai,pitch:17pt)}
  if filled(value("clc")) or filled(value("document_code")) {
    line([#if filled(value("clc")) [中图分类号：#value("clc")] #h(2em) #if filled(value("document_code")) [文献标志码：#value("document_code")]],pitch:17pt,after:10pt)
  }
  if filled(value("title_en")) {line(value("title_en"),font:latin-serif,size:18pt,weight:"bold",where:center,pitch:28pt,after:8pt,sticky:true)}
  let en-authors = aa.filter(a=>filled(a.at("name_en",default:"")))
  if en-authors.len()>0 {line(en-authors.map(a=>author-name(a,english:true)).join(", "),font:latin-serif,size:12pt,where:center,pitch:18pt,after:4pt)}
  let en-aff = affiliations(english:true)
  if en-aff.len()>0 {line([(#en-aff.join("; "))],font:latin-serif,size:7.5pt,where:center,pitch:12pt,after:10pt)}
  if filled(s("abstract-en")) {line([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:9pt,pitch:18pt)}
  if meta.keywords_en_list.len()>0 {line([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,pitch:18pt,after:7pt)}
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-strong,size:10.5pt)
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
  show heading:set block(above:10pt,below:10pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:9pt,below:9pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show figure.caption:set block(above:3pt,below:3pt)
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  s("body")
  if named and filled(s("acknowledgements")) {
    heading(numbering:none)[致谢]
    s("acknowledgements")
  }
  if filled(s("appendix")) {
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
  if filled(s("bibliography")) {
    heading(numbering:none)[参考文献：]
    render-bib(s("bibliography"),size:7.5pt,leading:8.1pt,entry-spacing:8.1pt)
  }
}
