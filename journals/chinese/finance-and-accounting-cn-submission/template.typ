#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:center)
  show: oni-figures.with(layout:p=>{
    let body=if p.kind==image {align(center,p.body)}else{p.body}
    let caption=block(width:100%,sticky:p.above,align(center,p.captions))
    let note=if p.note!=none {block(width:100%,above:4pt,align(left,text(size:10.5pt,p.note)))}else{[] }
    if p.above {p.words;caption;body;note}else{body;note;caption}
    p.footnotes
  })
  let p(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let units=authors.map(a=>a.affiliation_list).flatten().map(a=>a.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt)
  let row(c,size:12pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:size/2,spacing:size/2,justify:where==left)
    align(where,c)
  })
  row(meta.title,size:22pt,font:zh-strong,weight:"bold",where:center,below:12pt)
  if authors.len()>0 {row(authors.map(a=>a.name).join("　"),size:14pt,where:center,below:6pt)}
  if named and has(p("author_bio")) {row([#strong[作者简介：]#p("author_bio")],size:10.5pt,below:6pt)}
  if has(s("abstract")) {row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(p("clc")) or has(p("document_code")) {row([#if has(p("clc")){[#strong[中图分类号：]#p("clc")]} #h(1em) #if has(p("document_code")){[#strong[文献标志码：]#p("document_code")]}])}
  if named and has(p("funding")) {row([#strong[基金项目：]#p("funding")],size:10.5pt)}
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1．",n.last())}
    else {numbering("（1）",n.last())}
  },supplement:[节])
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:4):set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set block(sticky:true,above:9pt,below:6pt)
  show heading.where(level:2):set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"bold")
  show heading.where(level:3):item=>context [#if item.numbering!=none {numbering(item.numbering,..counter(heading).get());h(0.5em)}#item.body。#h(0.5em)]
  show heading.where(level:4):set block(sticky:true,above:6pt,below:6pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt)
  show figure:set block(above:6pt,below:6pt)
  set table(align:center+horizon)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.25pt,justify:false)
  oni-run-in-headings(s("body"),levels:(3,))
  if named and has(s("acknowledgements")){row([致谢],weight:"bold",above:12pt,sticky:true);s("acknowledgements")}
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
  if has(s("bibliography")) or has(s("bib_manual")) {
    row([主要参考文献],font:zh-strong,weight:"bold",above:12pt,below:6pt,sticky:true)
    {
      set text(size:10.5pt)
      let manual=slots.at("bib_manual",default:none)
      if manual!=none {manual}
      if slots.at("bib_entries",default:()).any(e=>e.label!=none){
        oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:5.25pt,hanging-indent:2em)
      }else{
        let entries=slots.bib_entries.sorted(key:e=>(if e.at("lang",default:"")=="zh" {0}else{1},e.at("order",default:e.index)))
        oni-bib-default(mode:"hanging",entries:entries.enumerate().map(((i,e))=>e+(label:[\[#(i+1)\]])),leading:5.25pt,hanging-indent:2em)
      }
    }
  }
  if has(p("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    {
      set text(lang:"en",font:latin-serif)
      if has(p("title_en")){row(p("title_en"),size:14pt,font:latin-serif,weight:"bold",where:center,above:12pt,below:6pt)}
      let en=authors.map(a=>a.at("name_en",default:none)).filter(has)
      if en.len()>0 {row(en.join("  "),font:latin-serif,where:center)}
      if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
      if meta.keywords_en_list.len()>0 {row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
    }
  }
  if named and (authors.len()>0 or has(p("correspondence")) or has(p("author_bio"))) {
    pagebreak(weak:true)
    row([作者信息表],font:zh-strong,weight:"bold",size:16pt,where:center,below:12pt)
    row([文章题目：#meta.title],above:6pt,below:6pt)
    row([建议刊登栏目：#p("column")],below:6pt)
    set text(size:12pt)
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    // This is a separate editable submission information form, not a paper table.
    show table:set text(size:12pt)
    show table:set par(first-line-indent:0pt,leading:6pt,justify:false)
    table(columns:(6em,1.5fr,4em,4em,8.5em,1fr),inset:5pt,stroke:0.5pt,align:left+top,
      [作者姓名],authors.map(a=>a.name).join("；"),[性别],p("gender"),[最高学历/学位],p("degree"),
      [工作单位],table.cell(colspan:3,units.join("；")),[职务/职称],p("position"),
      [联系方式],table.cell(colspan:2,str(p("correspondence"))),[E-mail],table.cell(colspan:2,p("email")),
      [通讯地址],table.cell(colspan:3,p("address")),[邮编],str(p("postcode")),
      [个人简介],table.cell(colspan:5,p("author_bio")),
      [备注],table.cell(colspan:5,p("remarks")),
    )
  }
}
