#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  let no(u)=str(units.position(x=>x==u)+1)
  let trans(u)=all.find(a=>a.name==u and has(a.at("name_en",default:none)))
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(no)
    if has(name){[#name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let entries=units.filter(u=>not en or trans(u)!=none).map(u=>[#if units.len()>1{[#no(u). ]}#if en{trans(u).name_en}else{u}])
    if entries.len()>0{[(#entries.join(if en{[; ]}else{[；]}))]}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:2.1pt,spacing:2.1pt,justify:true)
  let row(c,at:left,size:10.5pt,font:zh-serif,weight:"regular",gap:3pt,sticky:false)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(2.1pt,12.6pt - size),spacing:2.1pt,justify:at==left)
      align(at,c)
    })
  }
  row(meta.title,at:center,size:10.5pt,font:zh-serif,weight:"bold",gap:5pt,sticky:true)
  if authors.len()>0{
    row(names(),at:center,size:10.5pt,sticky:true)
    row(addresses(),at:center,sticky:true)
  }
  show footnote.entry:set text(font:zh-serif,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt)
  if not meta.is_blind and ((p("received"),p("funding"),p("author_bio"),p("correspondence"),p("contact")).any(has) or authors.any(a=>has(a.at("email",default:"")))){
    footnote(numbering:_=>[],{
      if has(p("received")){[#strong[收稿日期：]#p("received")];parbreak()}
      if has(p("funding")){[#strong[基金项目：]#p("funding")];parbreak()}
      if has(p("author_bio")){[#strong[作者简介：]#p("author_bio")];parbreak()}
      let mail=authors.map(a=>a.at("email",default:"")).filter(has).dedup()
      if has(p("correspondence")) or mail.len()>0{
        [#strong[通信作者：]#p("correspondence") #mail.join("；")]
        parbreak()
      }
      if has(p("contact")){[#strong[联系方式：]#p("contact")]}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")],gap:5pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(p("clc")) or has(p("document_code")){
    row([#if has(p("clc")){[#strong[中图分类号：]#p("clc")]} #h(2em) #if has(p("document_code")){[#strong[文献标识码：]#p("document_code")]}])
  }
  let n(..ns)={
    let a=ns.pos()
    let x=a.last()
    if a.len()==1{[#numbering("一",x)、]}
    else if a.len()==2{[（#numbering("一",x)）]}
    else if a.len()==3{[#x. ]}
    else{[(#x) ]}
  }
  set heading(numbering:n)
  show heading:set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt,justify:false)
  show heading:set block(above:4pt,below:4pt,sticky:true)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure:set block(width:100%,above:8pt,below:8pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  set footnote(numbering:"①")
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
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
  if has(s("appendix")){render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
  let manual=s("bib_manual")
  if has(manual) or has(s("bibliography")){
    block(sticky:true,above:4pt,below:4pt,strong[参考文献：])
    render-bib(s("bibliography"),size:10.5pt,leading:2.1pt,hanging-indent:2em)
  }
  if has(p("title_en")){row(p("title_en"),at:center,size:10.5pt,font:latin-serif,weight:"bold",gap:10pt,sticky:true)}
  if authors.len()>0{
    row(names(en:true),at:center,font:latin-serif,sticky:true)
    row(addresses(en:true),at:center,font:latin-serif,sticky:true)
  }
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
}
