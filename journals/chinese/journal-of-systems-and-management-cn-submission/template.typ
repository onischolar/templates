#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Fig.],table:[Tab.]))
  let slot(k)=slots.at(k,default:none)
  let value(k)=meta.at(k,default:"")
  let present(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let units=aff.map(u=>u.name).filter(present).dedup()
  let index(u)=str(units.position(v=>v==u)+1)
  let translated-unit(u)=aff.find(v=>v.name==u and present(v.at("name_en",default:"")))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated-unit(u)!=none)).dedup().map(index)
    if present(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(present).join(if en{", "}else{"，"})
  let addresses(en:false)=units.filter(u=>not en or translated-unit(u)!=none).map(u=>[
    #if units.len()>1{[#index(u). ]}
    #if en{translated-unit(u).name_en}else{u}
  ]).join(if en{"; "}else{"；"})
  let email=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(present).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let line(c,size:12pt,font:zh-serif,bold:false,a:left,gap:4pt,sticky:false)=if present(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:a==left)
      align(a,c)
    })
  }
  line(meta.title,size:18pt,font:zh-strong,bold:true,a:center,gap:8pt,sticky:true)
  if present(value("subtitle")){line([——#value("subtitle")],size:14pt,font:zh-strong,a:center,sticky:true)}
  line(names(),size:12pt,a:center,sticky:true)
  if units.len()>0{line([（#addresses()）],size:10.5pt,a:center,sticky:true)}
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if not meta.is_blind and ((value("received"),value("revised"),value("funding"),value("author_bio"),value("correspondence")).any(present) or email.len()>0){
    footnote(numbering:_=>[],{
      set par(first-line-indent:0pt)
      if present(value("received")) or present(value("revised")){
        [#if present(value("received")){[收稿日期：#value("received")]}#if present(value("received")) and present(value("revised")){h(1em)}#if present(value("revised")){[修订日期：#value("revised")]}]
        parbreak()
      }
      if present(value("funding")){[基金项目：#value("funding")];parbreak()}
      if present(value("author_bio")){[作者简介：#value("author_bio")];parbreak()}
      if present(value("correspondence")) or email.len()>0{[通信作者：#value("correspondence")#if email.len()>0{h(.5em);[E-mail: #email.join("; ")]}]}
    })
    counter(footnote).update(0)
  }
  if present(slot("abstract")){line([#strong[【摘要】]#slot("abstract")])}
  if meta.keywords_list.len()>0{line([#strong[关键词：]#meta.keywords_list.join("；")])}
  let fields=(if present(value("clc")){[中图分类号：#value("clc")]},if present(value("document_code")){[文献标志码：#value("document_code")]}).filter(present)
  if fields.len()>0{line(fields.join(h(1.5em)),size:10.5pt)}
  line(value("title_en"),size:15pt,font:latin-serif,bold:true,a:center,gap:6pt,sticky:true)
  line(names(en:true),size:12pt,font:latin-serif,a:center,sticky:true)
  if present(addresses(en:true)){line([(#addresses(en:true))],size:10.5pt,font:latin-serif,a:center,sticky:true)}
  if present(slot("abstract-en")){line([#strong[【Abstract】]#slot("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{line([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:it=>{
    if it.level==1 and it.body in ([引言],[前言]){
      block(width:100%,above:8pt,below:6pt,sticky:true,it.body)
      counter(heading).update(0)
    }else{
      block(width:100%,above:8pt,below:6pt,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}#it.body])
    }
  }
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  if present(slot("body")){slot("body")}
  if not meta.is_blind and present(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  if present(slot("bibliography")) or present(slot("bib_manual")){
    heading(numbering:none)[参考文献：]
    if present(slot("bibliography")){render-bib(slot("bibliography"),size:10.5pt,leading:5pt,hanging-indent:2em)}
    else{render-bib(slot("bib_manual"),size:10.5pt,leading:5pt,hanging-indent:2em)}
  }
  if present(slot("appendix")){{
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
}
