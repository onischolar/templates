#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i > 0{block({[（续）];v(4pt)})},repeat-caption:true)
  set footnote(numbering: page-footnotes("[1]"))
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let signed=not meta.is_blind
  let authors=if signed{meta.authors}else{()}
  let title-note=if signed{(m("funding"),m("title_note")).filter(has).join("；")}else{none}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:26mm,numbering:"–1–",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  set footnote.entry(separator:line(length:55mm,stroke:.5pt),clearance:8pt,gap:4pt)
  show footnote.entry:set text(font:zh-kai,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:true)
  show footnote.entry:it=>{show super:x=>x.body;it}
  let row(c,face:zh-serif,size:10.5pt,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:pos==left)
      align(pos,c)
    })
  }
  row([#meta.title#if has(title-note){footnote(title-note)}],face:zh-serif,size:19pt,weight:"bold",pos:center,above:8pt,below:16pt,sticky:true)
  if authors.len()>0{row(authors.map(a=>a.name).join("　"),face:zh-kai,size:13pt,pos:center,below:15pt,sticky:true)}
  if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[【内容提要】]#s("abstract")],face:zh-kai,size:11pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[【关键词】]#meta.keywords_list.join("　")],face:zh-kai,size:11pt)}
  if signed{
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has)).flatten().dedup()
    if has(m("author_bio")){row([#text(font:zh-strong,weight:"bold")[【作者简介】]#m("author_bio")],face:zh-kai,size:11pt)}
    if units.len()>0{row([#text(font:zh-strong,weight:"bold")[【作者单位】]#units.join("；")],face:zh-kai,size:11pt)}
    if has(m("contact")){row([#text(font:zh-strong,weight:"bold")[【联系方式】]#m("contact")],face:zh-kai,size:11pt)}
    let mails=authors.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if mails.len()>0{row([#text(font:zh-strong,weight:"bold")[【电子邮箱】]#mails.join("；")],face:zh-kai,size:11pt)}
  }
  if has(m("clc")){row([#text(font:zh-strong,weight:"bold")[【中图分类号】]#m("clc")],size:11pt)}
  if has(m("document_code")){row([#text(font:zh-strong,weight:"bold")[【文献标识码】]#m("document_code")],size:11pt)}
  let body=s("body")
  if has(body) and (has(s("abstract")) or meta.keywords_list.len()>0 or authors.len()>0){pagebreak(weak:true)}
  let hs=if body==none{()}else{body.fields().at("children",default:(body,)).filter(c=>c.func()==heading)}
  let first=hs.at(0,default:none)
  let intro=first!=none and first.body in ([引言],[前言])
  set heading(numbering:(..v)=>{
    let ns=v.pos()
    let n=ns.last()
    if intro and ns.len()==1{n -= 1}
    if n==0{return []}
    numbering(("一、","（一）","1.","（1）").at(calc.min(ns.len() - 1,3)),n)
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:11.5pt)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:12pt,sticky:true)
  show heading.where(level:1):h=>if h.numbering != none and h.body in ([结语],[结论]){
    heading(level:h.level,numbering:none,outlined:h.outlined,h.body)
  }else{h}
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:8pt,below:8pt)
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
  body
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
  if signed and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],face:zh-kai,size:10pt)}
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    row(m("title_en"),face:latin-serif,size:15pt,weight:"bold",above:15pt,sticky:true)
    if authors.len()>0{
      let names=authors.map(a=>a.at("name_en",default:"")).filter(has)
      if names.len()>0{row(names.join(", "),face:latin-serif,size:11pt)}
    }
    if has(s("abstract-en")){row(s("abstract-en"),face:latin-serif,size:11pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif,size:11pt)}
    if signed and has(m("author_bio_en")){row([(About the authors: #m("author_bio_en"))],face:latin-serif,size:11pt)}
  }
}
