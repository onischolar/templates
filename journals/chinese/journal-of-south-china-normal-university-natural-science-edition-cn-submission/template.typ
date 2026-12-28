#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let authors=if meta.is_blind { () } else { meta.authors }
  let affiliations=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let names=affiliations.map(a=>a.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  // The accessible manuscript instructions prescribe all elements but not a two-column submission layout.
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,w:"regular",alignment:left,after:6pt,sticky:false)=block(width:100%,below:after,sticky:sticky,{
    set text(size:size,font:font,weight:w)
    set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:alignment == left)
    align(alignment,c)
  })
  let print-author(a,en:false)={
    let tr=a.at("name_en",default:"")
    if en and has(tr) { tr } else { a.name }
    let id=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in names).dedup()
    if names.len() > 1 and id.len() > 0 {
      super(id.map(n=>str(names.position(v=>v == n)+1)).join(","))
    }
    if a.at("corresponding",default:false) { super("*") }
  }
  let print-units(en:false)={
    let out=()
    for (i,n) in names.enumerate() {
      let tr=affiliations.find(u=>u.name == n and has(u.at("name_en",default:"")))
      let val=if en { if tr!=none {tr.name_en} } else { n }
      if has(val) { out.push(if names.len()>1 { [#(i+1). #val] } else {val}) }
    }
    out.join(if en { "; " } else { "；" })
  }
  let metadata=()
  if not meta.is_blind {
    for (k,label) in (("funding","基金项目："),("corresponding_info","通信作者："),("author_bio","作者简介："),("contact_address","联系信息：")) {
      if has(field(k)) { metadata.push([#strong[#label]#field(k)]) }
    }
  }
  let first-note()=block(width:100%,{
    line(length:38%,stroke:.5pt)
    for v in metadata { row(v,size:9pt,after:3pt) }
  })
  context {
    if metadata.len()>0 and measure(first-note(),width:160mm).height < 55mm {
      place(bottom,float:true,clearance:8pt,first-note())
    }
  }
  row(meta.title,size:19pt,font:zh-strong,w:"bold",alignment:center,after:11pt,sticky:true)
  if authors.len()>0 {
    row(authors.map(a=>print-author(a)).join("，"),size:12pt,font:zh-kai,alignment:center,sticky:true)
    if names.len()>0 { row([（#print-units()）],alignment:center,after:9pt) }
  }
  if has(slot("abstract")) { row([#strong[摘要：]#slot("abstract")]) }
  if meta.keywords_list.len()>0 { row([#strong[关键词：]#meta.keywords_list.join("；")]) }
  if has(field("clc")) or has(field("document_code")) {
    row({
      if has(field("clc")) { [#strong[中图分类号：]#field("clc")] }
      if has(field("document_code")) { h(2em);[#strong[文献标志码：]#field("document_code")] }
    },after:10pt)
  }
  if has(field("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0 {
    if has(field("title_en")) { row(field("title_en"),size:14pt,font:latin-serif,w:"bold",alignment:center,after:10pt,sticky:true) }
    if authors.len()>0 {
      row(authors.map(a=>print-author(a,en:true)).join(", "),font:latin-serif,size:11pt,alignment:center,sticky:true)
      let en=print-units(en:true)
      if has(en) { row([(#en)],font:latin-serif,alignment:center,after:9pt) }
    }
    if has(slot("abstract-en")) { row([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif) }
    if meta.keywords_en_list.len()>0 { row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,after:11pt) }
  }
  context {
    if metadata.len()>0 and measure(first-note(),width:160mm).height>=55mm { first-note() }
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show heading:set align(left)
  set figure(numbering:"1")
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show: oni-figures.with(translated:(image:[Figure],table:[Table]),layout:p=>{
    p.words
    if p.kind==table {
      block(width:100%,sticky:true,below:5pt,align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none { block(width:100%,above:3pt,align(left,text(size:.85em,p.note))) }
    p.footnotes
  })
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  if has(slot("body")) { slot("body") }
  if has(slot("appendix")) { {
      let ap-content=slot("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    } }
  if not meta.is_blind and has(slot("acknowledgements")) { heading(numbering:none)[致谢];slot("acknowledgements") }
  if has(slot("bibliography")) {
    heading(numbering:none)[参考文献]
    render-bib(slot("bibliography"),size:10.5pt,leading:4pt,entry-spacing:4pt)
  }
}
