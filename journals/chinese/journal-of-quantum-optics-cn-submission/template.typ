#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],[ ])
  let v(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let review=v("layout")!="guide"
  let authors=if meta.is_blind{()}else{meta.authors}
  let units=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let names=units.map(u=>u.name).filter(has).dedup()
  let body-size=if review{12pt}else{10.5pt}
  let review-pitch=23.4pt
  let lead=if review{review-pitch - body-size}else{2.1pt}
  let page-margins=if review{(x:31.75mm,y:25.4mm)}else{(left:18mm,right:18mm,top:35mm,bottom:18mm)}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:page-margins,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:body-size,lang:"zh",top-edge:if review{1em}else{.85em},bottom-edge:if review{0pt}else{.15em})
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let member(a,en:false)={
    let tr=a.at("name_en",default:"")
    if en and has(tr){tr}else{a.name}
    let aff=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in names).dedup()
    if aff.len()>0{super(aff.map(n=>str(names.position(u=>u==n)+1)).join(","))}
    if a.at("corresponding",default:false){super([†])}
  }
  let affiliations(en:false)={
    let content=()
    for (i,n) in names.enumerate(){
      let u=units.find(x=>x.name==n and has(x.at("name_en",default:"")))
      let s=if en{if u!=none{u.name_en}else{none}}else{n}
      if has(s){content.push([#(i+1). #s])}
    }
    content.join(linebreak())
  }
  let headline(body,font:zh-serif,size:12pt,weight:"regular",after:lead,sticky:true)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    let gap=if review{review-pitch - size}else{lead}
    set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
    align(center,body)
  })
  let summary(label,body,en:false)=block(width:100%,above:0pt,below:lead,{
    set text(font:if en{latin-serif}else{zh-serif},size:if review{12pt}else{9pt})
    let gap=if review{review-pitch - 12pt}else{lead}
    set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:true)
    text(font:if en{latin-serif}else{zh-strong},weight:"bold",label)
    body
  })
  let notes=()
  if not meta.is_blind{
    for (k,label) in (("received_date","收稿日期："),("funding","基金项目："),("author_bio","作者简介："),("equal_contribution","* 共同一作："),("corresponding_info","† 通信作者："),("contact_address","通讯地址：")){
      if has(v(k)){notes.push([#label#v(k)])}
    }
  }
  set footnote(numbering:n=>str(calc.max(1,n - (if notes.len()>0{1}else{0}))))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  let english()={
    if has(v("title_en")){
      headline(v("title_en"),font:latin-serif,size:16pt,weight:"bold",after:8pt)
      if authors.len()>0{
        headline(authors.map(a=>member(a,en:true)).join(", "),font:latin-serif,size:if review{12pt}else{9pt})
        let e=affiliations(en:true)
        if has(e){headline([( #e )],font:latin-serif,size:if review{12pt}else{9pt},sticky:false)}
      }
    }
    if has(part("abstract-en")){summary("Abstract: ",part("abstract-en"),en:true)}
    if meta.keywords_en_list.len()>0{summary("Keywords: ",meta.keywords_en_list.join("; "),en:true)}
  }
  if has(v("doi")){summary("DOI: ",v("doi"),en:true)}
  headline(meta.title,font:zh-strong,size:16pt,weight:"bold",after:9pt)
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}
  if authors.len()>0{
    headline(authors.map(a=>member(a)).join("，"),size:if review{12pt}else{9pt})
    if names.len()>0{headline([( #affiliations() )],size:if review{12pt}else{9pt},sticky:false)}
  }
  if has(part("abstract")){summary("摘要：",part("abstract"))}
  if meta.keywords_list.len()>0{summary("关键词：",meta.keywords_list.join("；"))}
  if has(v("clc")){summary("中图分类号：",v("clc"))}
  if not review{english()}
  let manuscript=part("body")
  let first=if has(manuscript){manuscript.at("children",default:(manuscript,)).find(h=>h.func()==heading and h.at("depth",default:1)==1)}else{none}
  let off=if not review and first!=none and first.body in ([引言],[绪论],[前言]){1}else{0}
  let numbering-main(..args)={
    let a=args.pos()
    if a.len()>0{
      let digits=(a.first() - off,..a.slice(1)).map(str).join(".")
      if review and a.len()==1{digits+"."}else{digits}
    }
  }
  set heading(numbering:numbering-main)
  show heading:set text(font:if review{zh-strong}else{zh-serif},size:body-size,weight:"bold")
  show heading.where(level:1):set text(size:if review{14pt}else{14pt})
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:if review{8pt}else{5pt},below:if review{6pt}else{4pt},sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:if review{[. ]}else{h(.5em)})
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]),layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,above:0pt,below:4pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      if not review and p.translated!=none{
        block(width:100%,above:4pt,below:2pt,align(center,text(font:latin-serif,size:9pt)[Fig. #counter(figure.where(kind:image)).display() #p.translated]))
        block(width:100%,align(center,p.caption))
      }else{
        block(width:100%,above:4pt,align(center,p.captions))
      }
    }
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:8.5pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if has(manuscript){manuscript}
  if not meta.is_blind and has(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  if has(part("bibliography")){
    heading(numbering:none)[参考文献]
    set par(justify:false)
    let bib-gap=if review{review-pitch - 9pt}else{4.5pt}
    render-bib(part("bibliography"),size:9pt,leading:bib-gap,entry-spacing:bib-gap)
  }
  if review{english()}
  if has(part("appendix")){
    counter(heading).update(0)
    let appendix-letter()=numbering("A",calc.max(1,counter(heading).get().first()))
    set heading(numbering:(..numbers)=>{
      let a=numbers.pos()
      if a.len()==1{[附录 #numbering("A",a.first())]}else{numbering("A.1",..a)}
    })
    set figure(numbering:n=>[#appendix-letter()#n])
    set math.equation(numbering:n=>[(#appendix-letter()#n)])
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    let a=part("appendix")
    let first=a.at("children",default:(a,)).find(h=>h.func()==heading and h.at("depth",default:1)==1)
    if first==none{heading(level:1)[]}
    a
  }
}
