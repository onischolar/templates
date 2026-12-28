#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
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
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(has).join(if trans{", "}else{"，"})
  let addresses(trans:false)=units.filter(u=>not trans or english(u)!=none).map(u=>{
    [#if units.len()>1{[#id(u). ]}#if trans{english(u).name_en}else{u}]
  })
  let mails=authors.map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,bold:false,a:left,sticky:false,space:5.25pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(3pt,15.75pt - size),spacing:5.25pt,justify:a==left)
      align(a,c)
    })
  }
  row(meta.title,size:16pt,font:zh-strong,bold:true,a:center,sticky:true)
  row(names(),size:12pt,a:center,sticky:units.len()>0)
  let addr=addresses()
  if addr.len()>0{row([（#addr.join("；")）],size:9pt,a:center,sticky:true)}
  if has(s("abstract")){row([#strong[摘　要：]#s("abstract")],size:10.5pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],size:10.5pt)}
  if has(p("clc")){row([中图分类号：#p("clc")#h(2em)文献标志码：A],size:9pt)}
  else if has(s("abstract")){row([文献标志码：A],size:9pt)}
  row(p("title_en"),font:latin-serif,size:14pt,bold:true,a:center,sticky:true)
  row(names(trans:true),font:latin-serif,size:11pt,a:center,sticky:true)
  let eaddr=addresses(trans:true)
  if eaddr.len()>0{row([(#eaddr.join("; "))],font:latin-serif,size:9pt,a:center,sticky:true)}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading:set align(left)
  show heading:it=>{
    if it.level==1 and it.body in ([引言],[前言]){counter(heading).update(0)}
    else{block(width:100%,above:5.25pt,below:5.25pt,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(1em)}#it.body])}
  }
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:9pt,font:zh-serif)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  if has(s("body")){s("body")}
  if has(p("innovation")){row([#strong[创新点：]#p("innovation")])}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献],font:zh-strong,bold:true,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:4.5pt,hanging-indent:2em)
  }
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
  if has(s("appendix")){render-appendix(s("appendix"))}
  if not meta.is_blind{
    if has(p("author_bio")){row([#strong[第一作者简介：]#p("author_bio")])}
    if has(p("correspondence")){row([#strong[通信联系人：]#p("correspondence")])}
    let e=(mails+if has(p("email")){(p("email"),)}else{()}).dedup()
    if e.len()>0{row([E-mail: #e.join("；")])}
    if has(p("funding")){row([#strong[基金项目：]#p("funding")])}
    let contacts=(if has(p("recipient")){[收件人：#p("recipient")]},if has(p("postal_code")){[邮政编码：#p("postal_code")]},if has(p("mailing_address")){[通信地址：#p("mailing_address")]},if has(p("phone")){[联系电话：#p("phone")]}).filter(has)
    if contacts.len()>0{
      row([收件信息],font:zh-strong,bold:true,sticky:true)
      for c in contacts{row(c)}
    }
    if has(p("invoice_info")){row([#strong[开票信息：]#p("invoice_info")])}
  }
}
