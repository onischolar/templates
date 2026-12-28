#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none,"",[],[ ])
  let param(k) = meta.at(k, default:"")
  let content(k) = slots.at(k, default:none)
  let people = if meta.is_blind { () } else { meta.authors }
  let affiliations = people.map(p=>p.at("affiliation_list",default:())).flatten()
  let units = affiliations.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:people.map(p=>p.name))
  // The accessible current submission instructions specify manuscript elements, not physical dimensions.
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(body,size:10.5pt,font:zh-serif,weight:"regular",alignment:left,after:6pt,sticky:false)=block(width:100%,below:after,sticky:sticky,{
    set text(size:size,font:font,weight:weight)
    set par(first-line-indent:0pt,leading:size/2,spacing:size/2,justify:alignment == left)
    align(alignment,body)
  })
  let names(en:false) = people.map(p=>{
    let translated = p.at("name_en",default:"")
    if en and has(translated) { translated } else { p.name }
    let ids = p.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u in units).dedup()
    if units.len() > 1 and ids.len() > 0 {
      super(ids.map(u=>str(units.position(v=>v == u)+1)).join(","))
    }
    if p.at("corresponding",default:false) { super("*") }
  }).join(if en { ", " } else { "，" })
  let unitlines(en:false) = {
    let result=()
    for (i,name) in units.enumerate() {
      let trans=affiliations.find(u=>u.name == name and has(u.at("name_en",default:"")))
      let v=if en { if trans != none { trans.name_en } } else { name }
      if has(v) {
        result.push(if units.len() > 1 { [#(i+1). #v] } else { v })
      }
    }
    result.join(if en { "; " } else { "；" })
  }
  let notes=()
  if not meta.is_blind {
    for (k,label) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系信息：")) {
      if has(param(k)) { notes.push([#strong[#label]#param(k)]) }
    }
  }
  let noteblock()=block(width:100%,{
    set text(size:9pt,font:zh-serif)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    line(length:40%,stroke:.5pt)
    for n in notes { n;parbreak() }
  })
  let front() = {
    row(meta.title,size:18pt,font:zh-strong,weight:"bold",alignment:center,after:12pt,sticky:true)
    if people.len() > 0 {
      row(names(),size:12pt,font:zh-kai,alignment:center,sticky:true)
      if units.len() > 0 { row([（#unitlines()）],alignment:center,after:10pt) }
    }
    if has(content("abstract")) { row([#strong[摘　要：]#content("abstract")]) }
    if meta.keywords_list.len() > 0 { row([#strong[关键词：]#meta.keywords_list.join("；")]) }
    if has(param("clc")) or has(param("document_code")) {
      row({
        if has(param("clc")) { [中图分类号：#param("clc")] }
        if has(param("document_code")) { h(2em);[文献标识码：#param("document_code")] }
      },after:10pt)
    }
    if has(param("title_en")) or has(content("abstract-en")) or meta.keywords_en_list.len() > 0 {
      if has(param("title_en")) { row(param("title_en"),font:latin-serif,size:14pt,weight:"bold",alignment:center,after:10pt,sticky:true) }
      if people.len() > 0 {
        row(names(en:true),font:latin-serif,size:11pt,alignment:center,sticky:true)
        let us=unitlines(en:true)
        if has(us) { row([(#us)],font:latin-serif,alignment:center,after:9pt) }
      }
      if has(content("abstract-en")) { row([#strong[Abstract: ]#content("abstract-en")],font:latin-serif) }
      if meta.keywords_en_list.len() > 0 { row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,after:12pt) }
    }
  }
  context {
    if notes.len() > 0 {
      if measure(noteblock(),width:160mm).height < 55mm {
        place(bottom,float:true,clearance:8pt,noteblock())
        front()
      } else { front();noteblock() }
    } else { front() }
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(font:zh-kai,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:9pt,below:8pt,sticky:true)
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
  show: oni-figures.with(layout:p=>{
    p.words
    if p.kind == table {
      block(width:100%,below:5pt,sticky:true,align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note != none { block(width:100%,above:3pt,align(left,text(size:.85em,p.note))) }
    p.footnotes
  })
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  if has(content("body")) { content("body") }
  if has(content("appendix")) { {
      let ap-content=content("appendix")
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
  if not meta.is_blind and has(content("acknowledgements")) { heading(numbering:none)[致谢];content("acknowledgements") }
  if has(content("bibliography")) {
    heading(numbering:none)[参考文献]
    render-bib(content("bibliography"),size:10.5pt,leading:4pt,entry-spacing:4pt)
  }
}
