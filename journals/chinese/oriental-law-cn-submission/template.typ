#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:26mm,y:26mm),numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,bold:false,a:left,above:6pt,below:6pt,sticky:false)=if has(c){
    block(width:100%,sticky:sticky,above:above,below:below,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:a==left)
      align(a,c)
    })
  }
  set footnote(numbering:"[1]")
  show footnote.entry:set text(font:zh-serif,size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  row(meta.title,size:18pt,font:zh-serif,bold:true,a:center,above:8pt,below:12pt,sticky:true)
  if has(p("subtitle")){row([——#p("subtitle")],size:14pt,a:center,sticky:true)}
  if authors.len()>0{
    row(authors.map(a=>a.name).join("　"),size:12pt,a:center,sticky:true)
    let units=authors.map(a=>a.affiliation_list.map(u=>u.name)).flatten().filter(has).dedup()
    if units.len()>0{row([（#units.join("；")）],size:10.5pt,a:center,sticky:true)}
  }
  let identities=authors.map(a=>{
    let unit=a.affiliation_list.map(u=>u.name).filter(has).dedup()
    let email=a.at("email",default:"")
    [#a.name#if unit.len()>0{[，#unit.join("；")]}#if has(email){[，#email]}]
  })
  if not meta.is_blind and (has(p("funding")) or has(p("author_bio")) or identities.len()>0 or has(p("contact"))){
    footnote(numbering:_=>[],{
      if has(p("funding")){[基金项目：#p("funding")];parbreak()}
      if has(p("author_bio")){[作者简介：#p("author_bio")];parbreak()}
      else if identities.len()>0{[作者简介：#identities.join("；")];parbreak()}
      if has(p("contact")){[联系方式：#p("contact")]}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){
    row([#text(font:zh-strong,weight:"bold")[内容摘要：]#s("abstract")],size:11pt,font:zh-serif)
  }
  if meta.keywords_list.len()>0{
    row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:11pt,font:zh-serif,below:10pt)
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.first())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{n.map(str).join(".")}
  })
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:12pt,below:7pt,sticky:true)
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:it=>block(width:100%,sticky:true,[
    #if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}
    #it.body
  ])
  show heading.where(level:1):set align(center)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:8pt,below:8pt)
  show figure.caption:set text(size:10.5pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){s("body")}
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
  let manual=slots.at("bib_manual",default:none)
  let bibliography=slots.at("bibliography",default:none)
  let other-style=meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%B3%95%E5%AD%A6%E5%BC%95%E6%B3%A8%E6%89%8B%E5%86%8C%EF%BC%88%E7%AC%AC%E4%BA%8C%E7%89%88%EF%BC%8C%E5%A4%9A%E8%AF%AD%E8%A8%80%EF%BC%89/%E6%B3%95%E5%AD%A6%E5%BC%95%E6%B3%A8%E6%89%8B%E5%86%8C%EF%BC%88%E7%AC%AC%E4%BA%8C%E7%89%88%EF%BC%8C%E5%A4%9A%E8%AF%AD%E8%A8%80%EF%BC%89.csl")
  let show-bib=bibliography not in (none,[],[ ]) and (manual not in (none,[],[ ]) or other-style)
  if show-bib {parbreak();bibliography}
  if has(p("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    row(p("title_en"),size:15pt,font:latin-serif,bold:true,a:center,above:14pt,sticky:true)
    let ens=authors.map(a=>a.at("name_en",default:"")).filter(has)
    if ens.len()>0{row(ens.join(", "),font:latin-serif,a:center,sticky:true)}
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
}
