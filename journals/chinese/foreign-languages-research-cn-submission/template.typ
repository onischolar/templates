#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let val(k) = meta.at(k,default:"")
  let slot(k) = slots.at(k,default:none)
  let authors = if meta.is_blind {()} else {meta.authors}
  let affiliations = authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units = affiliations.map(u=>u.name).filter(has).dedup()

  // No verified editorial trim requirement for submission. A4 single-column working manuscript,
  // rather than copying the two-column final publication.
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:27mm,y:24mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let line(c,font:zh-serif,size:12pt,bold:false,where:left,after:6pt,sticky:false) = block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:if bold {"bold"} else {"regular"})
    set par(first-line-indent:0pt,justify:where==left,leading:6pt,spacing:6pt)
    align(where,c)
  })
  show footnote.entry:set text(font:zh-serif,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
  let starred = not meta.is_blind and has(val("funding"))
  set footnote(numbering:n=>numbering("①",calc.max(1,n - if starred {1} else {0})))
  line([#meta.title#if starred {footnote(numbering:_=>[\*],val("funding"))}],font:zh-strong,size:20pt,bold:true,where:center,after:16pt,sticky:true)
  if authors.len()>0 {
    let names=authors.map(a=>{
      let ids=a.at("affiliation_list",default:()).map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(u=>u==x)+1))
      [#a.name#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
    })
    line(names.join("　"),size:13pt,where:center,after:7pt,sticky:units.len()>0)
  }
  if units.len()>0 {
    let places=units.enumerate().map(((i,u))=>if units.len()>1 {[#(i+1). #u]} else {u})
    line([（#places.join("；")）],size:11pt,where:center,after:16pt)
  }
  if has(slot("abstract")) {line([#strong[摘 要：]#slot("abstract")],size:11pt,after:3pt)}
  if meta.keywords_list.len()>0 {line([#strong[关键词：]#meta.keywords_list.join("；")],size:11pt,after:3pt)}
  let codes=()
  if has(val("clc")) {codes.push([#strong[中图分类号：]#val("clc")])}
  if has(val("document_code")) {codes.push([#strong[文献标识码：]#val("document_code")])}
  if codes.len()>0 {line(codes.join(h(1em)),size:10.5pt,after:9pt)}

  // Actual journal starts the introduction at zero and uses decimal subdivisions.
  set heading(numbering:(..n)=>{
    let s=n.pos()
    s.at(0)=s.first()-1
    if s.len()==1 {numbering("1.",s.first())}
    else {numbering("1.1.1",..s)}
  })
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular")
  show heading.where(level:3):set text(weight:"regular")
  set figure(numbering:"1")
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.65em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show: oni-caption-en-above
  set math.equation(numbering:"(1)",number-align:end)

  slot("body")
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
  if not meta.is_blind and has(slot("acknowledgements")) {heading(numbering:none)[致谢];slot("acknowledgements")}
  let handwritten=slot("bib_manual")
  let entries=slots.at("bib_entries",default:())
  if has(handwritten) or entries.len()>0 {
    heading(numbering:none)[参考文献]
    if has(handwritten) {render-bib(handwritten,size:10.5pt,leading:5pt,entry-spacing:5pt)}
    // Actual bibliography gives Chinese sources first and foreign sources after, retaining engine order within each group.
    let arranged=entries.filter(e=>e.at("lang",default:"")=="zh")+entries.filter(e=>e.at("lang",default:"")!="zh")
    render-bib(oni-bib-default(mode:"hanging",entries:arranged),size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
  if not meta.is_blind {
    if has(val("author_bio")) {line([#strong[作者简介：]#val("author_bio")],size:10.5pt)}
    if has(slot("biography")) {slot("biography")}
    if has(val("contact")) {line([#strong[联系方式：]#val("contact")],size:10.5pt)}
  }
  // In the official issue English abstracts are collected after the Chinese papers.
  if has(val("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0 {
    pagebreak(weak:true)
    if has(val("title_en")) {
      line([#val("title_en")#if authors.len()>0 {h(.8em);text(size:11pt,weight:"regular")[by #authors.map(a=>{let name=a.at("name_en",default:"");if has(name){name}else{a.name}}).join(" & ")]}],font:latin-serif,size:13pt,bold:true,after:8pt,sticky:true)
    }
    if has(slot("abstract-en")) {
      block(width:100%,{
        set text(font:latin-serif,size:11pt)
        set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
        slot("abstract-en")
      })
    }
    if meta.keywords_en_list.len()>0 {line([Key words: #meta.keywords_en_list.join(", ")],font:latin-serif,size:11pt)}
  }
}
