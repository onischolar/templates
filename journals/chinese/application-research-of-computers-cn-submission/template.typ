#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let slot(k)=slots.at(k,default:none)
  let param(k)=meta.at(k,default:"")
  let exists(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(exists).dedup()
  let no(u)=str(units.position(v=>v==u)+1)
  let eng(u)=all.find(v=>v.name==u and exists(v.at("name_en",default:"")))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or eng(u)!=none)).dedup().map(no)
    let mark=if a.at("corresponding",default:false){"*"}else{""}
    if exists(n){[#n#if units.len()>1 and ids.len()>0 or mark!=""{super(ids.join(",")+mark)}]}
  }).filter(exists).join(if en{", "}else{"，"})
  let addresses(en:false)=units.filter(u=>not en or eng(u)!=none).map(u=>[
    #if units.len()>1{[#no(u). ]}
    #if en{eng(u).name_en}else{u}
  ]).join(if en{"; "}else{"；"})
  let emails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(exists).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,bold:false,a:left,gap:4pt,sticky:false)=if exists(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:a==left)
      align(a,c)
    })
  }
  row(meta.title,size:18pt,font:zh-strong,bold:true,a:center,gap:8pt,sticky:true)
  row(names(),size:12pt,a:center,sticky:true)
  if units.len()>0{row([（#addresses()）],size:10.5pt,a:center,sticky:true)}
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if not meta.is_blind and ((param("received"),param("revised"),param("funding"),param("correspondence"),param("author_bio")).any(exists) or emails.len()>0){
    footnote(numbering:_=>[],{
      set par(first-line-indent:0pt)
      if exists(param("received")){[收稿日期：#param("received")];parbreak()}
      if exists(param("revised")){[修回日期：#param("revised")];parbreak()}
      if exists(param("funding")){[基金项目：#param("funding")];parbreak()}
      if exists(param("author_bio")){[作者简介：#param("author_bio")];parbreak()}
      if exists(param("correspondence")) or emails.len()>0{[通信作者：#param("correspondence")#if emails.len()>0{h(.5em);[E-mail: #emails.join("; ")]}]}
    })
    counter(footnote).update(0)
  }
  if exists(slot("abstract")){row([#strong[摘 要：]#slot("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  let info=(if exists(param("clc")){[中图分类号：#param("clc")]},if exists(param("document_code")){[文献标志码：#param("document_code")]}).filter(exists)
  if info.len()>0{row(info.join(h(1.5em)),size:10.5pt)}
  row(param("title_en"),size:15pt,font:latin-serif,bold:true,a:center,gap:6pt,sticky:true)
  row(names(en:true),size:12pt,font:latin-serif,a:center,sticky:true)
  if exists(addresses(en:true)){row([(#addresses(en:true))],size:10.5pt,font:latin-serif,a:center,sticky:true)}
  if exists(slot("abstract-en")){row([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set text(font:zh-strong,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt)
  show heading:it=>{
    if it.level==1 and it.body in ([引言],[前言]){
      block(width:100%,sticky:true,above:8pt,below:6pt,[0 #it.body])
      counter(heading).update(0)
    }else{
      block(width:100%,sticky:true,above:8pt,below:6pt,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}#it.body])
    }
  }
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  if exists(slot("body")){slot("body")}
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if exists(slot("appendix")){render-appendix(slot("appendix"))}
  if not meta.is_blind and exists(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  if exists(slot("bibliography")) or exists(slot("bib_manual")){
    heading(numbering:none)[参考文献：]
    if exists(slot("bibliography")){render-bib(slot("bibliography"),size:10.5pt,leading:5pt,hanging-indent:2em)}
    else{render-bib(slot("bib_manual"),size:10.5pt,leading:5pt,hanging-indent:2em)}
  }
}
