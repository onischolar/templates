#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k) = meta.at(k,default:"")
  let s(k) = slots.at(k,default:none)
  let exists(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let au = if named {meta.authors} else {()}
  let raw = au.map(a=>a.at("affiliation_list",default:())).flatten()
  let units = raw.map(u=>u.name).filter(exists).dedup()
  let corresponding = m("corresponding_author").split("；")
  let author(a,english:false) = {
    let name = if english {a.at("name_en",default:"")} else {
      if a.name.match(regex("^[一-龥]{2}$"))!=none {a.name.clusters().join("　")} else {a.name}
    }
    let indexes = a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(i=>i==u)+1))
    if a.name in corresponding {indexes.push("+")}
    [#name#if indexes.len()>0 {super(indexes.join(","))}]
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(left:55.3pt,right:55.3pt,top:62.35pt,bottom:65.15pt),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let paragraph(c,font:zh-serif,size:10.5pt,weight:"regular",where:left,pitch:15.6pt,after:6pt,sticky:false) = {
    block(width:100%,above:0pt,below:after,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
      align(where,c)
    })
  }
  paragraph(meta.title,font:zh-strong,size:28pt,weight:"bold",where:center,pitch:42pt,after:18pt,sticky:au.len()>0)
  if au.len()>0 {
    paragraph(au.map(a=>author(a)).join(h(1em)),font:zh-fangsong,size:14pt,where:center,pitch:21pt,after:12pt,sticky:units.len()>0)
  }
  for (i,u) in units.enumerate() {
    paragraph([#super(str(i+1)) #u],font:zh-kai,size:10pt,where:center,pitch:15.6pt,after:4pt)
  }
  let info = ()
  if named {
    let dates = ()
    for (key,tag) in (("received_date","收稿日期"),("accepted_date","录用日期"),("online_date","在线出版日期")) {
      if exists(m(key)) {dates.push([#tag：#m(key)])}
    }
    if dates.len()>0 {info.push(dates.join("；"))}
    if exists(m("corresponding_email")) {info.push([+ E-mail: #m("corresponding_email")])}
    if exists(m("citation_info")) {info.push([引用方式：#m("citation_info")])}
  }
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  if info.len()>0 {footnote(numbering:_=>[],info.join(linebreak()))}
  block(inset:(left:2em,right:2em),{
    if exists(s("abstract")) {paragraph([#text(font:zh-strong)[摘　要] #s("abstract")],after:8pt)}
    if meta.keywords_list.len()>0 {paragraph([#text(font:zh-strong)[关键词] #meta.keywords_list.join("，")],after:8pt)}
    let codes = ()
    if exists(m("clc")) {codes.push([#strong[中图分类号：]#m("clc")])}
    if exists(m("document_code")) {codes.push([#strong[文献标识码：]#m("document_code")])}
    if exists(m("publication_doi")) {codes.push([DOI: #m("publication_doi")])}
    if codes.len()>0 {paragraph(codes.join(h(1em)))}
  })
  set heading(numbering:(..seq)=>{
    let nums=seq.pos()
    if nums.len()<=4 {numbering("1.1.1.1",..nums)}
    else if nums.len()==5 {numbering("(1)",nums.last())}
    else {numbering("①",nums.last())}
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading:set block(above:7.8pt,below:7.8pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,block(width:auto,align(left,c))))
  set figure.caption(separator:h(.5em))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show ref: r=>{
    if r.element!=none and r.element.func()==figure {strong(r)}
    else {r}
  }
  set math.equation(numbering:"(1)",number-align:end)
  show: oni-caption-en-above
  s("body")
  if named and (exists(s("acknowledgements")) or exists(m("funding"))) {
    block({
      set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
      text(font:zh-strong)[致　谢]
      h(.5em)
      if exists(s("acknowledgements")) {s("acknowledgements")}
      if exists(m("funding")) {[ #m("funding")]}
    })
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
  if exists(s("appendix")) {render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
  let manual=s("bib_manual")
  let entries=slots.at("bib_entries",default:())
  if exists(manual) or entries.len()>0 {
    heading(numbering:none)[参考文献]
    if exists(manual) {render-bib(manual,size:9pt,leading:4.5pt,entry-spacing:4.5pt)}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      render-bib(oni-bib-default(mode:"hanging",entries:slots.bib_entries),size:9pt,leading:4.5pt,entry-spacing:4.5pt)
    }else{
      let lang-order(e)=("zh","ja","en","ru").position(x=>x==e.at("lang",default:"en"))
      let sorted=entries.sorted(key:e=>{
        let rank=lang-order(e)
        (if rank==none{4}else{rank},e.at("order",default:e.index))
      })
      render-bib(oni-bib-default(mode:"hanging",entries:sorted),size:9pt,leading:4.5pt,entry-spacing:4.5pt)
    }
  }
  let ens = au.filter(a=>exists(a.at("name_en",default:"")))
  if exists(m("title_en")) or exists(s("abstract-en")) or ens.len()>0 or meta.keywords_en_list.len()>0 {
    pagebreak(weak:true)
    if exists(m("title_en")) {paragraph(m("title_en"),font:latin-serif,size:18pt,weight:"bold",where:center,pitch:27pt,after:18pt,sticky:true)}
    if ens.len()>0 {paragraph(ens.map(a=>author(a,english:true)).join(h(1em)),font:latin-serif,size:12pt,where:center,pitch:18pt,after:12pt)}
    for (i,u) in units.enumerate(){
      let en=raw.find(x=>x.name==u and exists(x.at("name_en",default:"")))
      if en!=none {paragraph([#super(str(i+1)) #en.name_en],font:latin-serif,size:10pt,where:center,pitch:15.6pt,after:5pt)}
    }
    if exists(s("abstract-en")) {paragraph([#strong[Abstract] #s("abstract-en")],font:latin-serif,size:12pt,pitch:18pt,after:8pt)}
    if meta.keywords_en_list.len()>0 {paragraph([#strong[Key words] #meta.keywords_en_list.join(", ")],font:latin-serif,size:12pt,pitch:18pt)}
    if named and exists(m("funding_en")) {paragraph([#strong[Funding: ]#m("funding_en")],font:latin-serif,pitch:16pt)}
  }
  if named {
    if exists(m("author_bio")) {paragraph([#strong[作者简介：]#m("author_bio")])}
    if exists(m("author_bio_en")) {paragraph([#strong[Biography: ]#m("author_bio_en")],font:latin-serif)}
    if exists(m("contact")) {paragraph([#strong[联系方式：]#m("contact")])}
  }
}
