#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let p(k)=meta.at(k,default:"")
  let get(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let entries=authors.map(a=>a.affiliation_list).flatten()
  let units=entries.map(e=>e.name).filter(has).dedup()
  let en-unit(unit)={
    let x=entries.find(e=>e.name==unit and has(e.at("name_en",default:none)))
    if x!=none {x.name_en}else{""}
  }
  let author(a,english:false)={
    let n=if english {a.name_en}else{a.name}
    let ids=a.affiliation_list.map(e=>e.name).filter(x=>x in units).dedup().map(x=>str(units.position(u=>u==x)+1))
    [#n#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }
  let unit-line(english:false)=units.enumerate().filter(((i,u))=>not english or has(en-unit(u))).map(((i,u))=>[
    #if units.len()>1 {[(#(i+1)) ]}#if english {en-unit(u)}else{u}
  ]).join(if english {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  
  set footnote.entry(separator:line(length:32%,stroke:0.5pt),gap:4pt,clearance:9pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:it=>{show super:s=>s.body;it}
  let row(content,size:11pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,content)
  })
  let title()=block(sticky:true,row(meta.title,size:18pt,weight:"bold",where:center,below:10pt))
  let chinese-summary()={
    if has(get("abstract")) {row([#strong[摘 要：]#get("abstract")])}
    if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
  }
  let english-summary(author-information:false)={
    set text(font:latin-serif,lang:"en")
    if has(p("title_en")) {block(sticky:true,row(p("title_en"),font:latin-serif,size:14pt,weight:"bold",where:center,above:10pt,below:6pt))}
    if author-information {
      let ea=authors.filter(a=>has(a.at("name_en",default:none)))
      if ea.len()>0 {row(ea.map(a=>author(a,english:true)).join(", "),font:latin-serif,where:center)}
      if units.any(u=>has(en-unit(u))) {row([#unit-line(english:true)],font:latin-serif,size:10pt,where:center)}
    }
    if has(get("abstract-en")) {row([#strong[Abstract:] #get("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
    if has(p("jel")) {row([#strong[JEL Classification:] #p("jel")],font:latin-serif)}
  }
  // The author information sheet is separate from the review manuscript.
  let has-sheet=named and (authors.len()>0 or has(p("author_bio")) or has(p("funding")) or has(p("correspondence")) or has(get("acknowledgements")))
  if has-sheet {
    set page(numbering:none)
    row([作者信息],size:14pt,weight:"bold",where:center,below:12pt)
    title()
    if authors.len()>0 {row(authors.map(a=>author(a)).join("　"),size:12pt,where:center)}
    if units.len()>0 {row([#unit-line()],where:center,below:6pt)}
    if has(p("author_bio")) {row([#strong[作者简介：]#p("author_bio")])}
    if has(p("correspondence")) {row([#strong[联系方式：]#p("correspondence")])}
    if has(p("funding")) {row([#strong[基金项目：]#p("funding")])}
    chinese-summary()
    english-summary(author-information:true)
    if has(get("acknowledgements")) {row([#strong[致谢：]#get("acknowledgements")])}
  }
  if has-sheet {counter(page).update(1)}
  title()
  chinese-summary()
  set heading(numbering:(..nums)=>{
    let n=nums.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  },supplement:[节])
  show heading:set block(sticky:true,above:8pt,below:7pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  get("body")
  if has(get("bibliography")) or has(get("bib_manual")) {
    heading(numbering:none)[参考文献]
    render-bib(get("bibliography"),size:10.5pt,leading:5pt,hanging-indent:2em)
  }
  english-summary()
  // Appendices start on a separate page for export as a separate submission attachment.
  if has(get("appendix")) {
    let appendix-content = get("appendix")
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
        pagebreak(weak:true)
    appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
}
