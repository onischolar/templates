#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let p(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let affiliation=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliation.map(a=>a.name).filter(has).dedup()
  let en-unit(u)={
    let item=affiliation.find(a=>a.name==u and has(a.at("name_en",default:none)))
    if item!=none {item.name_en}else{""}
  }
  let name(a,english:false)={
    let label=if english {a.at("name_en",default:"")}else{a.name}
    let nums=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#label#if nums.len()>0 {super(nums.join(","))}]
  }
  let unit-list(english:false)=units.enumerate().filter(((i,u))=>not english or has(en-unit(u))).map(((i,u))=>[
    #(i+1). #if english {en-unit(u)}else{u}
  ]).join(if english {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:19mm,right:19mm),columns:2,
    header:line(length:100%,stroke:0.5pt),header-ascent:4mm)
  set columns(gutter:7.5mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.1pt,spacing:4.1pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt,indent:0pt,inset:0pt,leading:4.5pt)=block(width:100%,above:above,below:below,inset:(left:inset,right:inset),{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:indent,leading:leading,spacing:leading,justify:where==left)
    align(where,c)
  })
  let front={
    row(meta.title,size:22pt,font:zh-strong,weight:"bold",where:center,below:13pt)
    if authors.len()>0 {row(authors.map(a=>name(a)).join("，"),font:zh-kai,size:12pt,where:center,below:4pt)}
    if units.len()>0 {row([（#unit-list()）],size:7.5pt,where:center,below:12pt)}
    if has(slot("abstract")) {row([#strong[摘 要：]#slot("abstract")],size:9pt,leading:6.5pt,below:3pt)}
    if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")],size:9pt,leading:6.5pt)}
    if has(p("clc")) or has(p("document_code")) or has(p("article_number")) {
      row([#if has(p("clc")) {[#strong[中图分类号：]#p("clc")#h(2em)]}
        #if has(p("document_code")) {[#strong[文献标识码：]#p("document_code")#h(2em)]}
        #if has(p("article_number")) {[#strong[文章编号：]#p("article_number")]}],size:9pt,leading:6.5pt)
    }
    if has(p("doi")) {row([#strong[DOI:] #p("doi")],size:9pt,leading:6.5pt)}
    {
      set text(lang:"en",font:latin-serif)
      if has(p("title_en")) {row(p("title_en"),size:14pt,font:latin-serif,weight:"bold",where:center,above:9pt,below:4pt)}
      let ens=authors.filter(a=>has(a.at("name_en",default:none)))
      if ens.len()>0 {row(ens.map(a=>name(a,english:true)).join(", "),font:latin-serif,size:12pt,where:center,below:3pt)}
      if units.any(u=>has(en-unit(u))) {row([(#unit-list(english:true))],font:latin-serif,size:7.5pt,where:center,below:8pt)}
      if has(slot("abstract-en")) {row([#strong[Abstract:] #slot("abstract-en")],size:9pt,font:latin-serif,leading:6.5pt,below:3pt)}
      if meta.keywords_en_list.len()>0 {row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,leading:6.5pt)}
      if has(p("highlights_en")) {row([#strong[Highlights:] #p("highlights_en")],size:9pt,font:latin-serif,leading:6.5pt,above:3pt)}
    }
    if has(p("highlights_zh")) {row([#strong[Highlights中文译文：]#p("highlights_zh")],size:9pt,leading:6.5pt)}
  }
  let notes-fields=(("received","收稿日期"),("revised","修回日期"),("funding","基金项目"),("author_bio","作者简介"),("correspondence","通信作者"))
  let notes={
    line(length:100%,stroke:0.5pt)
    for (key,title) in notes-fields {
      if has(p(key)) {row([#title：#p(key)],size:7.5pt,leading:3pt)}
    }
  }
  let has-notes=signed and notes-fields.any(((key,title))=>has(p(key)))
  context {
    let width=172mm
    let h=measure(front,width:width).height
    let nh=if has-notes {measure(notes,width:width).height}else{0pt}
    if h+nh>540pt {
      set page(columns:1)
      front
      if has-notes {notes}
    }else{
      place(top,scope:"parent",float:true,clearance:10pt,front)
      if has-notes {place(bottom,scope:"parent",float:true,clearance:8pt,notes)}
    }
  }
  set heading(numbering:(..args)=>{
    let nums=args.pos()
    nums.at(0)-=1
    if nums.len()==1 and nums.first()==0 {[]}else{numbering("1.1.1",..nums)}
  },supplement:[节])
  show heading:set block(sticky:true,above:8.5pt,below:8.5pt)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10.5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(0.35em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show footnote.entry:set text(font:zh-serif,size:8.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  slot("body")
  if signed and has(slot("acknowledgements")) {
    heading(numbering:none)[致谢]
    slot("acknowledgements")
  }
  if has(slot("appendix")) {
    {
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
    }
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    align(center,heading(numbering:none)[参 考 文 献])
    render-bib(slot("bibliography"),size:9pt,leading:6.5pt,hanging-indent:2em)
  }
  if signed and has(p("conflict")) {
    align(center,heading(numbering:none)[利益冲突声明])
    p("conflict")
  }
}
