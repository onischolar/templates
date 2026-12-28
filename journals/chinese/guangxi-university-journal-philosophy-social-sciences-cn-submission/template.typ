#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（续）];v(4pt)})},repeat-caption:true)
  set footnote(numbering: page-footnotes("(1)"))
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let signed=not meta.is_blind
  let authors=if signed{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote.entry(separator:line(length:45mm,stroke:.5pt),clearance:8pt,gap:4pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:it=>{show super:x=>x.body;it}
  let front(c,face:zh-serif,size:11pt,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,c)
    })
  }
  front(meta.title,size:20pt,weight:"bold",pos:center,below:12pt,sticky:true)
  if authors.len()>0{
    front(authors.map(a=>a.name).join("　"),size:12pt,pos:center,sticky:true)
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has)).flatten().dedup()
    if units.len()>0{front([（#units.join("；")）],size:10.5pt,pos:center)}
  }
  if has(s("abstract")){front([#strong[摘　要：]#s("abstract")],face:zh-kai,size:10.5pt)}
  if meta.keywords_list.len()>0{front([#strong[关键词：]#meta.keywords_list.join("；")],face:zh-kai,size:10.5pt)}
  if has(m("clc")){front([#strong[中图分类号：]#m("clc")],size:10pt,below:10pt)}
  set heading(numbering:(..v)=>{
    let ns=v.pos()
    numbering(("一、","（一）","1.","（1）").at(calc.min(ns.len() - 1,3)),ns.last())
  })
  show heading:set text(font:zh-strong,size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:13pt)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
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
  let manual=s("bib_manual")
  if has(manual){footnote(manual)}
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    front(m("title_en"),face:latin-serif,size:14pt,weight:"bold",pos:center,above:12pt,sticky:true)
    if authors.len()>0{
      let names=authors.map(a=>a.at("name_en",default:"")).filter(has)
      if names.len()>0{front(names.join(", "),face:latin-serif,size:11pt,pos:center)}
      let en=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.at("name_en",default:"")).filter(has)).flatten().dedup()
      if en.len()>0{front(en.join("; "),face:latin-serif,size:10pt,pos:center)}
    }
    if has(s("abstract-en")){front([#strong[Abstract:] #s("abstract-en")],face:latin-serif,size:10.5pt)}
    if meta.keywords_en_list.len()>0{front([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif,size:10.5pt)}
  }
  if signed{
    if has(m("funding")){front([基金项目：#m("funding")],size:10pt)}
    if has(m("author_bio")){front([作者简介：#m("author_bio")],size:10pt)}
    if has(m("contact")){front([联系地址：#m("contact")],size:10pt)}
    if has(s("acknowledgements")){front([致谢：#s("acknowledgements")],size:10pt)}
  }
}
