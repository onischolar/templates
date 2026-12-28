#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let has(x)=x not in (none,"",[],[ ])
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  // The official Word sample specifies 5 cm on both sides and 1 in vertically.
  set page(paper:"a4",margin:(left:50mm,right:50mm,top:25.4mm,bottom:25.4mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)

  let author(a,en:false)={
    let trans=a.at("name_en",default:"")
    if en and has(trans){trans}else{a.name}
    let group=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in units).dedup()
    if group.len()>0{
      super(group.map(n=>str(units.position(x=>x==n)+1)).join(","))
    }
  }
  let orgs(en:false)={
    let result=()
    for (i,n) in units.enumerate(){
      let u=all.find(a=>a.name==n and has(a.at("name_en",default:"")))
      let name=if en{if u!=none{u.name_en}}else{n}
      if has(name){result.push([#(i+1). #name])}
    }
    result.join(if en{"; "}else{"；"})
  }
  let row(body,face:zh-serif,size:10.5pt,weight:"regular",where:left,after:5.1pt,sticky:false,indent:0pt)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:face,size:size,weight:weight)
    set par(first-line-indent:indent,leading:calc.max(3pt,15.6pt-size),spacing:5.1pt,justify:where==left)
    align(where,body)
  })
  let title(centered:true)=row(meta.title,face:zh-strong,size:14pt,weight:"bold",where:if centered{center}else{left},indent:if centered{0pt}else{2em},after:12pt,sticky:true)
  let subtitle(centered:true)=if has(get("subtitle")){
    row([——#get("subtitle")],face:zh-strong,size:12pt,where:if centered{center}else{left},indent:if centered{0pt}else{2em},after:8pt,sticky:true)
  }
  let identity=authors.len()>0 or ("received_date","funding","author_bio","corresponding_info","contact_address","word_count").any(k=>has(get(k)))
  if not meta.is_blind and identity{
    v(10mm)
    title()
    subtitle()
    if authors.len()>0{
      row(authors.map(a=>author(a)).join("，"),face:zh-fangsong,size:12pt,where:center,after:8pt,sticky:true)
      if units.len()>0{row([( #orgs() )],size:9pt,where:center,after:14pt)}
    }
    if ("received_date","funding","author_bio","word_count").any(k=>has(get(k))){
      line(length:35%,stroke:.5pt)
      for (k,label) in (("received_date","收稿日期："),("funding","基金项目："),("author_bio","作者简介："),("word_count","全文字数：")){
        if has(get(k)){
          block(width:100%,above:3pt,below:3pt,{
            set text(font:zh-serif,size:7.5pt)
            set par(first-line-indent:0pt,hanging-indent:5em,leading:7.5pt,spacing:5.1pt,justify:true)
            text(font:zh-strong,weight:"bold",label)
            get(k)
          })
        }
      }
    }
    if has(get("contact_address")){row([#text(font:zh-strong,weight:"bold")[联系方式：]#get("contact_address")],after:7pt)}
    if has(get("corresponding_info")){row([#text(font:zh-strong,weight:"bold")[通信作者：]#get("corresponding_info")],after:7pt)}
    pagebreak()
  }
  title(centered:false)
  subtitle(centered:false)
  if has(slot("abstract")){row([#text(font:zh-strong,weight:"bold")[摘　要：]#slot("abstract")],after:10pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],after:8pt)}
  let marks=()
  for (k,label) in (("clc","中图分类号："),("document_code","文献标识码："),("article_number","文章编号：")){
    if has(get(k)){marks.push([#label#get(k)])}
  }
  if marks.len()>0{row(marks.join(h(1em)),size:9pt)}
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()>0{
      let last=n.last()
      if n.len()==1{numbering("一、",last)}
      else if n.len()==2{[(#numbering("一",last))]}
      else if n.len()==3{[#last.]}
      else if n.len()==4{[(#last)]}
      else{numbering("①",last)}
    }
  })
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-strong,size:12pt)
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading:set block(above:7pt,below:5.1pt,sticky:true)
  show heading.where(level:1):set align(center)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show figure.caption:set align(center)
  set table(stroke:(x,y)=>(top:if y==0{.9pt}else{.45pt},bottom:.45pt,left:if x>0{.45pt}else{none},right:none),inset:(x:3pt,y:3pt),align:left+top)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show: oni-figures
  set math.equation(numbering:"(1)",number-align:end)
  if has(slot("body")){slot("body")}
  if has(slot("appendix")){{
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
    }}
  if not meta.is_blind and has(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  if has(slot("bibliography")){
    block(width:100%,above:7pt,below:5pt,sticky:true,text(font:zh-strong,size:7.5pt,weight:"bold")[参考文献：])
    set par(justify:false)
    render-bib(slot("bibliography"),size:7.5pt,leading:5pt,entry-spacing:5pt)
  }
  // The original sample places the English block on a separate final page.
  if has(get("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0{
    pagebreak()
    if has(get("title_en")){row(get("title_en"),face:latin-serif,size:14pt,weight:"bold",where:center,after:12pt,sticky:true)}
    if authors.len()>0{
      row(authors.map(a=>author(a,en:true)).join(", "),face:latin-serif,size:14pt,where:center,after:10pt,sticky:true)
      let english=orgs(en:true)
      if has(english){row([( #english )],face:latin-serif,size:10.5pt,where:center,after:10pt)}
    }
    if has(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],face:latin-serif,size:9pt,after:5pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif,size:9pt)}
  }
}
