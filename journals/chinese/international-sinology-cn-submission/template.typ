#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i > 0{block({[（续）];v(4pt)})},repeat-caption:true)
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let signed=not meta.is_blind
  let authors=if signed{meta.authors}else{()}
  let kind=meta.at("article_type",default:"research")
  let research=kind=="research"
  let title-note=if signed{(m("title_note"),m("funding")).filter(has).join("；")}else{none}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  set footnote.entry(separator:line(length:100%,stroke:.5pt),clearance:8pt,gap:4pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:it=>{show super:x=>x.body;it}
  let row(c,face:zh-serif,size:10.5pt,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:pos==left)
      align(pos,c)
    })
  }
  row([#meta.title#if has(title-note){footnote(numbering:_=>"*",title-note)}],face:zh-sans,size:18pt,weight:"regular",below:12pt,sticky:true)
  counter(footnote).update(0)
  if authors.len()>0{
    row(authors.map(a=>a.name).join("　"),size:12pt,below:10pt,sticky:true)
  }
  if signed and kind=="translation" and has(m("translator")){row([译者：#m("translator")],size:11pt)}
  if research{
    if has(s("abstract")){row([#strong[摘要：]#s("abstract")])}
    if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  }else if kind=="translation" and has(m("translator_note")){
    row([#strong[译者按：]#m("translator_note")],face:zh-fangsong)
  }else if kind=="interview" and has(m("interview_note")){
    row([#strong[访谈按语：]#m("interview_note")],face:zh-fangsong)
  }
  if has(m("clc")){row([#strong[中图分类号：]#m("clc")],below:10pt)}
  set heading(numbering:(..v)=>{
    let ns=v.pos()
    numbering(("一、","（一）","1.","1）").at(calc.min(ns.len() - 1,3)),ns.last())
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:5.25pt,below:5.25pt,sticky:true)
  show quote.where(block:true):q=>block(width:100%,above:5.25pt,below:5.25pt,{
    set text(font:zh-kai,size:10.5pt)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:true)
    h(4em)
    q.body
  })
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if has(s("appendix")){{
      let ap-content=s("appendix")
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
    }}
  if has(s("notes")){s("notes")}
  if has(s("bib_manual")){footnote(s("bib_manual"))}
  if signed{
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has)).flatten().dedup()
    if units.len()>0{row([（作者单位：#units.join("；")）],pos:right)}
    if has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
    if has(m("author_bio")){row([作者简介：#m("author_bio")])}
    if has(m("contact")){row([联系方式：#m("contact")])}
    let mails=authors.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if mails.len()>0{row([电子邮箱：#mails.join("；")])}
  }
  if has(m("title_en")) or (research and (has(s("abstract-en")) or meta.keywords_en_list.len()>0)){
    row(m("title_en"),face:latin-serif,size:14pt,weight:"bold",above:12pt,sticky:true)
    if authors.len()>0{
      let names=authors.map(a=>a.at("name_en",default:"")).filter(has)
      if names.len()>0{row(names.join(", "),face:latin-serif,size:11pt)}
    }
    if signed and kind=="translation" and has(m("translator_en")){row([Translated by #m("translator_en")],face:latin-serif)}
    if research and has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],face:latin-serif)}
    if research and meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join(", ")],face:latin-serif)}
  }
}
