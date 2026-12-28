#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(continued:(none,"续表","续表"))
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:parts=>{
    let captions=block(width:100%,above:if parts.above{0pt}else{4pt},below:if parts.above{4pt}else{0pt},sticky:parts.above,{
      set text(font:zh-serif,size:if parts.above{10.5pt}else{9pt},weight:if parts.above{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      align(center,parts.captions)
    })
    let note=if parts.note!=none{block(width:100%,above:2pt,below:2pt,align(left,text(font:zh-serif,size:7.5pt,parts.note)))}
    if parts.above{captions;parts.body;note}
    else{parts.body;captions;note}
    parts.footnotes
  })
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  let id(u)=str(units.position(v=>v==u)+1)
  let english(u)=all.find(v=>v.name==u and has(v.at("name_en",default:"")))
  let names(trans:false)=authors.map(a=>{
    let n=a.at(if trans{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(v=>v in units and (not trans or english(v)!=none)).dedup().map(id)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(has).join(if trans{", "}else{"　"})
  let addr(trans:false)=units.filter(u=>not trans or english(u)!=none).map(u=>[#if units.len()>1{[#id(u). ]}#if trans{english(u).name_en}else{u}])
  let mails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,y:25.4mm),numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.5pt,spacing:3.5pt,justify:true)
  let row(c,size:9pt,font:zh-serif,bold:false,a:left,sticky:false,space:6pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(3pt,18pt - size),spacing:6pt,justify:a==left and not bold)
      if a==left{c}else{align(a,c)}
    })
  }
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  row(meta.title,size:22pt,font:zh-sans,bold:true,a:center,sticky:true)
  if has(p("subtitle")){row([——#p("subtitle")],size:18pt,font:zh-sans,a:center,sticky:true)}
  row(names(),font:zh-sans,size:10.5pt,a:center,sticky:units.len()>0)
  let u=addr()
  if u.len()>0{row([(#u.join("；"))],size:9pt,font:zh-kai,a:center,sticky:true)}
  if not meta.is_blind and (has(p("received")) or has(p("revised")) or has(p("funding")) or has(p("author_bio")) or has(p("correspondence")) or mails.len()>0){
    footnote(numbering:_=>[],{
      if has(p("received")) or has(p("revised")){
        [#if has(p("received")){[收稿日期：#p("received")]}#if has(p("revised")){if has(p("received")){[；]};[修订日期：#p("revised")]}]
        parbreak()
      }
      if has(p("funding")){[基金项目：#p("funding")];parbreak()}
      if has(p("author_bio")){[第一作者：#p("author_bio")];parbreak()}
      if has(p("correspondence")) or mails.len()>0{[通讯作者：#p("correspondence")#if mails.len()>0{[ E-mail: #mails.join("; ")]}]}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")],size:9pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],size:9pt)}
  if has(p("clc")) or has(p("document_code")) or has(p("doi")){
    row([#if has(p("clc")){[中图分类号：#p("clc")]}#if has(p("document_code")){h(2em);[文献标志码：#p("document_code")]}#if has(p("doi")){h(2em);[doi: #p("doi")]}],size:9pt)
  }
  row(p("title_en"),size:14pt,font:latin-serif,bold:true,a:center,sticky:true)
  if has(p("subtitle_en")){row([— #p("subtitle_en")],size:10pt,font:latin-serif,a:center,sticky:true)}
  row(names(trans:true),font:latin-serif,size:7.5pt,a:center,sticky:true)
  let eu=addr(trans:true)
  if eu.len()>0{row([(#eu.join("; "))],size:7.5pt,font:latin-serif,a:center,sticky:true)}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:7.5pt,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:7.5pt)}
  set heading(numbering:(..n)=>if n.pos().len()==4{numbering("1)",n.pos().last())}else{numbering("1.1",..n.pos())})
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-sans,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:4):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show heading:it=>{
    let intro=it.level==1 and counter(heading).get().first()==1 and it.body in ([引言],[前言],[绪论])
    if intro{counter(heading).update(0)}
    else{block(width:100%,above:3.5pt,below:3.5pt,sticky:true,align(left,[
      #if it.numbering!=none{counter(heading).display(it.numbering);h(1em)}
      #it.body
    ]))}
  }
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:(x,y)=>if x==0 or y==0{center+top}else{left+top},inset:(x:4pt,y:3pt))
  show table.cell:set text(size:7.5pt,font:zh-serif)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献：],font:zh-sans,size:10.5pt,bold:true,sticky:true)
    render-bib(s("bibliography"),size:7.5pt,leading:4pt,hanging-indent:2em)
  }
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
  if not meta.is_blind{
    if has(p("author_contribution")){row([#strong[作者贡献：]#p("author_contribution")],size:10.5pt)}
    if has(p("contact")){row([#strong[联系方式：]#p("contact")],size:10.5pt)}
  }
}
