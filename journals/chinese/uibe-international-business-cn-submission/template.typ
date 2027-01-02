#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let part=g("document_part",d:"main")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:if named and part!="main"{authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(x,where:left,font:zh-serif,size:10.5pt,bold:false)=if has(x){
    block(width:100%,above:5pt,below:5pt,sticky:where==center,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
      align(where,x)
    })
  }
  set footnote(numbering:page-footnotes("①"))
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let author-info()=if named{
    row(meta.title,where:center,font:zh-strong,size:16pt,bold:true)
    heading(numbering:none,outlined:false)[作者信息]
    for a in authors{
      row(a.name,font:zh-strong,bold:true)
      for (k,l) in (("name_en","英文姓名"),("affiliation","工作单位"),("position","职务"),("title","职称"),("address","通讯地址"),("email","电子信箱"),("phone","联系电话"),("orcid","ORCID")){
        if has(a.at(k,default:"")){row([#strong(l)：#a.at(k)])}
      }
    }
    s("author-information")
    if has(g("received_date")){row([收稿日期：#g("received_date")])}
    if has(g("author_biography")){row([作者简介：#g("author_biography")])}
    if has(g("funding")){row([基金项目：#g("funding")])}
    if has(s("funding")){row([基金项目：#s("funding")])}
    s("author-note")
    if has(s("acknowledgements")){heading(numbering:none,outlined:false)[致谢];s("acknowledgements")}
  }
  if part=="author-info"{author-info();return}
  if part=="complete" and named and (authors.len()>0 or has(s("author-information")) or has(g("funding")) or has(s("funding")) or has(s("author-note")) or has(s("acknowledgements")) or has(g("received_date")) or has(g("author_biography"))){author-info();pagebreak(weak:true)}
  if has(meta.title){row(meta.title,where:center,font:zh-strong,size:18pt,bold:true)}
  if has(g("subtitle")){row([——#g("subtitle")],where:center,font:zh-strong,size:14pt)}
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(g("clc")) or has(g("article_number")){row((if has(g("clc")){[中图分类号：#g("clc")]}else{[]},if has(g("article_number")){[文章编号：#g("article_number")]}else{[]}).filter(has).join(h(1.5em)),size:9pt)}
  if has(g("title_en")){row(g("title_en"),where:center,font:latin-serif,size:16pt,bold:true)}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(supplement:[节],numbering:(..n)=>{
    let v=n.pos()
    if v.len()==1{numbering("一、",v.last())}
    else if v.len()==2{numbering("（一）",v.last())}
    else if v.len()==3{numbering("1.",v.last())}
    else{numbering("（1）",v.last())}
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:5pt,sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none and h.body in ([引言],[前言]){
      counter(heading).update(0)
      block(sticky:true,h.body)
    }else{h}
  }
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set math.equation(numbering:"（1）",supplement:[式],number-align:right)
  s("body")
  s("tables")
  s("figures")
  if has(s("appendix")){
    let a=s("appendix")
    let nodes=a.at("children",default:(a,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      counter(heading).update(0)
      {
        set heading(supplement:[附录],numbering:(..n)=>if n.pos().len()==1{str(i+1)}else{str(i+1)+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([附录（表）#(i+1)#if h.body!=[附录]{[　#h.body]}]))
        if cuts.len()==0{heading(level:1)[附录]}
        nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
      }
    }
  }
  if has(s("endnotes")){heading(numbering:none,outlined:false)[尾注];s("endnotes")}
  if has(s("supplement")){heading(numbering:none,outlined:false)[补充材料];s("supplement")}
  let entries=slots.at("bib_entries",default:())
  if entries.len()>0 or has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[参考文献]
    let manual=s("bib_manual")
    if has(manual){render-bib(manual,size:10.5pt,leading:6pt,entry-spacing:6pt,hanging-indent:3em)}
    if entries.len()>0{
      for e in entries{
        set text(font:if e.lang=="zh"{zh-serif}else{latin-serif},size:10.5pt)
        context{
          let indent=if e.lang=="zh"{3em}else{measure(text("00000")).width}
          oni-bib-default(mode:"hanging",entries:(e,),hanging-indent:indent,leading:6pt,entry-spacing:6pt)
        }
      }
    }else if not has(manual) and has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:6pt,entry-spacing:6pt,hanging-indent:3em)}
  }
}
