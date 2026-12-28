#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i==0 {none}else{block({[（续）];v(4pt)})},repeat-caption:true)
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let authors=if meta.is_blind {()}else{meta.authors}
  let mark(n)=if n<=50 {numbering("①",n)}else{[(#n)]}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:28mm,right:28mm,top:25mm,bottom:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  set footnote(numbering:mark)
  set footnote.entry(separator:line(length:45mm,stroke:.5pt),clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let front(c,face:zh-serif,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,c)
    })
  }
  front(meta.title,face:zh-strong,size:20pt,weight:"bold",pos:center,below:14pt,sticky:true)
  if has(s("abstract")){front([#strong[摘要：]#s("abstract")],face:zh-kai,size:11pt)}
  if meta.keywords_list.len()>0{front([#strong[关键词：]#meta.keywords_list.join("；")],face:zh-kai,size:11pt)}
  if has(m("title_en")){front(m("title_en"),face:latin-serif,size:14pt,weight:"bold",pos:center,sticky:true)}
  if has(s("abstract-en")){front([#strong[Abstract:] #s("abstract-en")],face:latin-serif,size:11pt)}
  if meta.keywords_en_list.len()>0{front([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif,size:11pt,below:10pt)}
  set heading(numbering:(..v)=>{
    let ns=v.pos()
    numbering(("一、","（一）","1、","（1）").at(calc.min(ns.len()-1,3)),ns.last())
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:8pt,below:8pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:zh-strong,size:10.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(size:10.5pt)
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
  let bibliography=s("bibliography")
  let other-style=meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  if has(bibliography) and (has(manual) or other-style){
    front([参考文献],weight:"bold",sticky:true)
    render-bib(bibliography,leading:5pt,entry-spacing:5pt)
  }
  if authors.len()>0{
    pagebreak(weak:true)
    front([作者信息],face:zh-strong,size:16pt,weight:"bold",pos:center,below:12pt,sticky:true)
    front(meta.title,size:14pt,weight:"bold",pos:center,sticky:true)
    for a in authors {
      let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has)
      let enunits=a.at("affiliation_list",default:()).map(u=>u.at("name_en",default:"")).filter(has)
      front([#strong[#a.name]#if has(a.at("name_en",default:"")){[（#a.name_en）]}#if units.len()>0{[　#units.join("；")]}#if enunits.len()>0{linebreak();enunits.join("; ")}#if has(a.at("email",default:"")){linebreak();[电子邮箱：#a.email]}],size:11pt)
    }
    if has(m("author_bio")){front([作者简介：#m("author_bio")],size:11pt)}
    if has(m("author_bio_en")){front([Author biography: #m("author_bio_en")],face:latin-serif,size:11pt)}
    if has(m("contact")){front([通信信息：#m("contact")],size:11pt)}
    if has(m("funding")){front([课题项目：#m("funding")],size:11pt)}
    if has(s("acknowledgements")){front([致谢：#s("acknowledgements")],size:11pt)}
  }
}
